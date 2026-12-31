<?php

declare(strict_types=1);

namespace App\Services\Gateway;

use App\Models\Config;
use App\Models\Invoice;
use App\Models\Paylist;
use App\Services\Auth;
use App\Services\Exchange;
use App\Services\I18n;
use App\Services\View;
use Exception;
use GuzzleHttp\Exception\GuzzleException;
use Psr\Http\Message\ResponseInterface;
use RedisException;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use Stripe\Exception\ApiErrorException;
use Stripe\Exception\SignatureVerificationException;
use Stripe\StripeClient;
use Stripe\Webhook;
use Throwable;
use UnexpectedValueException;
use voku\helper\AntiXSS;
use function hash;
use function in_array;
use function is_numeric;
use function is_string;
use function round;
use function strtoupper;
use function substr;
use function trim;

final class Stripe extends Base
{
    /**
     * https://docs.stripe.com/currencies?presentment-currency=US#zero-decimal
     * UGX 属 zero-decimal，但 charge 仍要求两位表示（5 UGX 传 500），故从下表移除；ISK 有同样要求，本就不在表内
     */
    private const ZERO_DECIMAL_CURRENCIES = [
        'BIF', 'CLP', 'DJF', 'GNF', 'JPY', 'KMF', 'KRW',
        'MGA', 'PYG', 'RWF', 'VND', 'VUV', 'XAF', 'XOF', 'XPF',
    ];
    public function __construct()
    {
        $this->antiXss = new AntiXSS();
    }

    public static function _name(): string
    {
        return 'stripe';
    }

    public static function _enable(): bool
    {
        return self::getActiveGateway('stripe');
    }

    public static function _readableName(): string
    {
        return 'Stripe';
    }

    public function purchase(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $user = Auth::getUser();
        $locale = I18n::getCurrentLocale($user);
        if ($user === null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.gateway_login_first', $locale),
            ]);
        }

        $invoice_id = $this->antiXss->xss_clean($request->getParam('invoice_id'));
        $invoice = (new Invoice())->find($invoice_id);

        if ($invoice === null || $invoice->user_id !== $user->id) {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.invoice_not_found', $locale),
            ]);
        }

        if ($invoice->status !== 'unpaid' && $invoice->status !== 'partially_paid') {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.gateway_invoice_not_payable', $locale),
            ]);
        }

        $price = $invoice->price;

        if ($price < Config::obtain('stripe_min_recharge') ||
            $price > Config::obtain('stripe_max_recharge')
        ) {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.gateway_price_out_of_range', $locale),
            ]);
        }

        $gatewayName = self::_readableName();
        $pl = (new Paylist())
            ->where('invoice_id', $invoice_id)
            ->where('gateway', $gatewayName)
            ->where('status', 0)
            ->first();

        if ($pl === null) {
            $pl = new Paylist();
            $pl->userid = $user->id;
            $pl->invoice_id = $invoice_id;
            $pl->tradeno = self::generateGuid();
            $pl->gateway = $gatewayName;
        }

        $pl->total = $price;
        $pl->save();

        $stripe_currency = trim((string) Config::obtain('stripe_currency'));

        try {
            $exchange_amount = (new Exchange())->exchange((float) $price, 'CNY', $stripe_currency);
        } catch (Throwable) {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.gateway_exchange_rate_failed', $locale),
            ]);
        }

        $isZeroDecimal = in_array(strtoupper($stripe_currency), self::ZERO_DECIMAL_CURRENCIES, true);
        if (! $isZeroDecimal) {
            $exchange_amount *= 100;
            $unitAmount = (int) round($exchange_amount * 1.0325 + 20);
        } else {
            $unitAmount = (int) round($exchange_amount * 1.0325);
        }

        try {
            $stripe = new StripeClient(trim((string) Config::obtain('stripe_api_key')));
            $session = $stripe->checkout->sessions->create([
                'customer_email' => $user->email,
                'metadata' => [
                    'trade_no' => $pl->tradeno,
                ],
                'line_items' => [
                    [
                        'price_data' => [
                            'currency' => $stripe_currency,
                            'product_data' => [
                                'name' => 'Invoice #' . $invoice_id,
                            ],
                            'unit_amount' => $unitAmount,
                        ],
                        'quantity' => 1,
                    ],
                ],
                'mode' => 'payment',
                'payment_intent_data' => [
                    'metadata' => [
                        'trade_no' => $pl->tradeno,
                    ],
                ],
                'success_url' => $_ENV['baseUrl'] . '/user/invoice/' . $invoice_id . '/view?session_id={CHECKOUT_SESSION_ID}&paid=1',
                'cancel_url' => $_ENV['baseUrl'] . '/user/invoice/' . $invoice_id . '/view?canceled=1',
            ], [
                'idempotency_key' => 'checkout_' . $pl->tradeno . '_' . substr(
                    hash('sha256', $user->email . '|' . $stripe_currency . '|' . $unitAmount . '|' . $_ENV['baseUrl']),
                    0,
                    16
                ),
            ]);
        } catch (ApiErrorException|Throwable) {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.gateway_stripe_api_error', $locale),
            ]);
        }

        return $response->withHeader('HX-Redirect', $session->url);
    }

    public function notify(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $endpointSecret = trim((string) Config::obtain('stripe_endpoint_secret'));
        if ($endpointSecret === '') {
            return $response->withStatus(400)->withJson([
                'ret' => 0,
                'msg' => 'Webhook secret not configured',
            ]);
        }

        $raw_body = (string) $request->getBody();
        $sig_header = $request->getHeaderLine('Stripe-Signature');

        try {
            $event = Webhook::constructEvent(
                $raw_body,
                $sig_header,
                $endpointSecret
            );
        } catch (UnexpectedValueException) {
            return $response->withStatus(400)->withJson([
                'ret' => 0,
                'msg' => 'Unexpected Value error',
            ]);
        } catch (SignatureVerificationException) {
            return $response->withStatus(400)->withJson([
                'ret' => 0,
                'msg' => 'Signature Verification error',
            ]);
        } catch (Throwable) {
            return $response->withStatus(400)->withJson([
                'ret' => 0,
                'msg' => 'Webhook processing error',
            ]);
        }

        $trade_no = null;
        $paidCurrency = null;
        $paidAmountMinor = null;

        if ($event->type === 'payment_intent.succeeded') {
            $payment_intent = $event->data->object;
            if ($payment_intent->status === 'succeeded') {
                $trade_no = $payment_intent->metadata->trade_no ?? null;
                $paidCurrency = isset($payment_intent->currency) && is_string($payment_intent->currency)
                    ? strtoupper(trim($payment_intent->currency))
                    : null;
                $paidAmountMinor = isset($payment_intent->amount_received) && is_numeric($payment_intent->amount_received)
                    ? (int) $payment_intent->amount_received
                    : null;
            }
        } elseif ($event->type === 'checkout.session.completed') {
            $session = $event->data->object;
            if ($session->payment_status === 'paid') {
                $trade_no = $session->metadata->trade_no ?? null;
                $paidCurrency = isset($session->currency) && is_string($session->currency)
                    ? strtoupper(trim($session->currency))
                    : null;
                $paidAmountMinor = isset($session->amount_total) && is_numeric($session->amount_total)
                    ? (int) $session->amount_total
                    : null;
            }
        } elseif ($event->type === 'checkout.session.async_payment_succeeded') {
            $session = $event->data->object;
            $trade_no = $session->metadata->trade_no ?? null;
            $paidCurrency = isset($session->currency) && is_string($session->currency)
                ? strtoupper(trim($session->currency))
                : null;
            $paidAmountMinor = isset($session->amount_total) && is_numeric($session->amount_total)
                ? (int) $session->amount_total
                : null;
        }

        if (is_string($trade_no) && $trade_no !== '') {
            $expectedCurrency = strtoupper(trim((string) Config::obtain('stripe_currency')));
            if ($expectedCurrency !== '' && ($paidCurrency === null || $paidCurrency === '' || $paidCurrency !== $expectedCurrency)) {
                return $response->withStatus(400)->withJson([
                    'ret' => 0,
                    'msg' => 'Currency mismatch',
                ]);
            }

            if ($paidAmountMinor !== null && $expectedCurrency !== '') {
                if ($paidAmountMinor <= 0) {
                    return $response->withStatus(400)->withJson([
                        'ret' => 0,
                        'msg' => 'Invalid payment amount',
                    ]);
                }

                $pl = (new Paylist())->where('tradeno', $trade_no)->first();
                if ($pl !== null) {
                    try {
                        $expectedMajor = (new Exchange())->exchange((float) $pl->total, 'CNY', $expectedCurrency);
                        $isZeroDecimal = in_array($expectedCurrency, self::ZERO_DECIMAL_CURRENCIES, true);
                        $expectedMinor = $isZeroDecimal
                            ? (int) round($expectedMajor)
                            : (int) round($expectedMajor * 100);
                        if ($expectedMinor > 0 && $paidAmountMinor < (int) round($expectedMinor * 0.95)) {
                            return $response->withStatus(400)->withJson([
                                'ret' => 0,
                                'msg' => 'Amount mismatch',
                            ]);
                        }
                    } catch (Throwable) {
                        // Skip FX re-check if rate API/Redis is temporarily unavailable
                    }
                }
            }

            $this->postPayment($trade_no);
        }

        return $response->withStatus(204);
    }

    /**
     * @throws Exception
     */
    public static function getPurchaseHTML(): string
    {
        return View::getSmarty()->fetch('gateway/stripe.tpl');
    }
}
