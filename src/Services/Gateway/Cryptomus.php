<?php

declare(strict_types=1);

namespace App\Services\Gateway;

use App\Models\Config;
use App\Models\Invoice;
use App\Models\Paylist;
use App\Services\Auth;
use App\Services\Gateway\Cryptomus\Payment as CryptomusPayment;
use App\Services\I18n;
use App\Services\View;
use Exception;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use voku\helper\AntiXSS;
use function base64_encode;
use function hash_equals;
use function is_array;
use function is_numeric;
use function is_string;
use function json_decode;
use function json_encode;
use function md5;
use function strtoupper;
use function time;
use function trim;
use const JSON_UNESCAPED_UNICODE;

final class Cryptomus extends Base
{
    /**
     * @var array
     */
    protected array $cryptomus = [];

    public function __construct()
    {
        $this->antiXss = new AntiXSS();

        $this->cryptomus['cryptomus_api_key'] = Config::obtain('cryptomus_api_key');
        $this->cryptomus['cryptomus_uuid'] = Config::obtain('cryptomus_uuid');
        $this->cryptomus['cryptomus_subtract'] = Config::obtain('cryptomus_subtract');
        $this->cryptomus['cryptomus_lifetime'] = Config::obtain('cryptomus_lifetime');
        $this->cryptomus['cryptomus_currency'] = Config::obtain('cryptomus_currency');
    }

    public static function _name(): string
    {
        return 'cryptomus';
    }

    public static function _enable(): bool
    {
        return self::getActiveGateway('cryptomus');
    }

    public static function _readableName(): string
    {
        return 'Cryptomus';
    }

    /**
     * @param ServerRequest $request
     * @param Response $response
     * @param array $args
     *
     * @return ResponseInterface
     *
     * @throws Exception
     */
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

        $invoiceId = $this->antiXss->xss_clean($request->getParam('invoice_id'));
        $invoice = (new Invoice())->find($invoiceId);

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

        if ($price <= 0) {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.gateway_invalid_amount', $locale),
            ]);
        }

        $redir = self::sanitizeReturnUrl($this->antiXss->xss_clean($request->getParam('redir')));

        $gatewayName = self::_readableName();
        $pl = (new Paylist())
            ->where('invoice_id', $invoiceId)
            ->where('gateway', $gatewayName)
            ->where('status', 0)
            ->first();

        if ($pl === null) {
            $pl = new Paylist();
            $pl->userid = $user->id;
            $pl->invoice_id = $invoiceId;
            $pl->tradeno = self::generateGuid();
            $pl->gateway = $gatewayName;
        }

        $pl->total = $price;
        $pl->save();

        $paymentData = [
            'amount' => (string) $price,
            'currency' => $this->cryptomus['cryptomus_currency'] ?? 'CNY',
            'order_id' => 'sspanel_' . $invoiceId . '_' . time(),
            'url_return' => $redir,
            'url_callback' => self::getCallbackUrl(),
            'lifetime' => $this->cryptomus['cryptomus_lifetime'] ?? '3600',
            'subtract' => $this->cryptomus['cryptomus_subtract'] ?? '0',
            'plugin_name' => 'sspanel:2024.1',
            'additional_data' => json_encode(['tradeno' => $pl->tradeno]),
        ];

        $paymentInstance = $this->getPayment();

        try {
            $payment = $paymentInstance->create($paymentData);
        } catch (\Exception $exception) {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.gateway_payment_request_failed', $locale, ['error' => $exception->getMessage()]),
            ]);
        }

        $payUrl = $payment['url'] ?? null;
        if (! self::isValidExternalRedirectUrl($payUrl)) {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.gateway_invalid_return_url', $locale),
            ]);
        }

        return $response->withHeader('HX-Redirect', $payUrl)->withJson([
            'ret' => 1,
            'msg' => I18n::trans('user.gateway_order_created_redirect', $locale),
        ]);
    }

    /**
     * @param $request
     * @param $response
     * @param $args
     *
     * @return ResponseInterface
     */
    public function notify($request, $response, $args): ResponseInterface
    {
        $payload = trim((string) $request->getBody());
        $data = json_decode($payload, true);

        if (! is_array($data) || ! $this->hashEqual($data)) {
            return $response->withJson(['state' => 'fail', 'msg' => 'Sign is not valid']);
        }

        $additionalData = (isset($data['additional_data']) && is_string($data['additional_data']))
            ? json_decode($data['additional_data'], true)
            : [];
        $tradeno = is_array($additionalData) ? ($additionalData['tradeno'] ?? null) : null;

        if (! is_string($tradeno) || $tradeno === '') {
            return $response->withJson(['state' => 'fail', 'msg' => 'Trade number not found']);
        }

        // Only accept final paid/paid_over (and strictly verified wrong_amount) in the invoice fiat currency.
        // Do NOT pass raw crypto merchant_amount as fiat $actual_amount into Base::postPayment().
        $status = is_string($data['status'] ?? null) ? $data['status'] : '';
        $isFinal = ! empty($data['is_final']);

        $expectedCurrency = strtoupper(trim((string) ($this->cryptomus['cryptomus_currency'] ?? 'CNY')));
        if ($expectedCurrency === '') {
            $expectedCurrency = 'CNY';
        }
        $webhookCurrency = is_string($data['currency'] ?? null) ? strtoupper(trim($data['currency'])) : '';
        if ($webhookCurrency === '' || $webhookCurrency !== $expectedCurrency) {
            return $response->withJson(['state' => 'fail', 'msg' => 'Currency mismatch']);
        }

        $pl = (new Paylist())->where('tradeno', $tradeno)->first();
        if ($pl === null) {
            return $response->withJson(['state' => 'fail', 'msg' => 'Paylist not found']);
        }

        $invoiceAmount = isset($data['amount']) && is_numeric($data['amount']) ? (float) $data['amount'] : null;
        if ($invoiceAmount === null || $invoiceAmount < (float) $pl->total - 0.01) {
            return $response->withJson(['state' => 'fail', 'msg' => 'Amount mismatch']);
        }

        $isValidPayment = false;
        if ($isFinal && ($status === 'paid' || $status === 'paid_over')) {
            $isValidPayment = true;
        } elseif ($isFinal && $status === 'wrong_amount') {
            $paymentAmount = isset($data['payment_amount']) && is_numeric($data['payment_amount']) ? (float) $data['payment_amount'] : null;
            $payerAmount = isset($data['payer_amount']) && is_numeric($data['payer_amount']) ? (float) $data['payer_amount'] : null;
            $payerCurrency = is_string($data['payer_currency'] ?? null) ? strtoupper(trim($data['payer_currency'])) : '';

            if ($payerAmount !== null && $payerAmount > 0 && $paymentAmount !== null && $paymentAmount >= $payerAmount) {
                $isValidPayment = true;
            } elseif ($payerCurrency !== '' && $payerCurrency === $expectedCurrency && $paymentAmount !== null && $paymentAmount >= (float) $pl->total - 0.01) {
                $isValidPayment = true;
            }
        }

        if ($isValidPayment) {
            $this->postPayment($tradeno);

            return $response->withJson([
                'ret' => 1,
                'msg' => 'ok',
            ]);
        }

        return $response->withJson(['state' => 'fail', 'msg' => 'Payment failed or underpaid']);
    }

    /**
     * @throws Exception
     */
    public static function getPurchaseHTML(): string
    {
        return View::getSmarty()->fetch('gateway/cryptomus.tpl');
    }

    /**
     * @return CryptomusPayment
     *
     * @throws \Exception
     */
    private function getPayment(): CryptomusPayment
    {
        $merchantUuid = trim($this->cryptomus['cryptomus_uuid']);
        $paymentKey = trim($this->cryptomus['cryptomus_api_key']);

        if (! $merchantUuid || ! $paymentKey) {
            throw new Exception('Please fill UUID and API key');
        }

        return new CryptomusPayment($paymentKey, $merchantUuid);
    }

    /**
     * @param $data
     *
     * @return bool
     */
    private function hashEqual($data): bool
    {
        if (! is_array($data)) {
            return false;
        }

        $paymentKey = trim((string) ($this->cryptomus['cryptomus_api_key'] ?? ''));

        if ($paymentKey === '') {
            return false;
        }

        $signature = $data['sign'] ?? null;
        if (! is_string($signature) || $signature === '') {
            return false;
        }

        unset($data['sign']);

        $encoded = json_encode($data, JSON_UNESCAPED_UNICODE);
        if (! is_string($encoded)) {
            return false;
        }

        $hash = md5(base64_encode($encoded) . $paymentKey);
        if (! hash_equals($hash, $signature)) {
            return false;
        }

        return true;
    }
}
