<?php

declare(strict_types=1);

/**
 * Copyright (c) 2019.
 * Author:Alone88
 * Github:https://github.com/anhao
 */

namespace App\Services\Gateway;

use App\Models\Config;
use App\Models\Invoice;
use App\Models\Paylist;
use App\Services\Auth;
use App\Services\Gateway\Epay\EpayNotify;
use App\Services\Gateway\Epay\EpaySubmit;
use App\Services\Gateway\Epay\EpayTool;
use App\Services\I18n;
use App\Services\View;
use Exception;
use GuzzleHttp\Client;
use GuzzleHttp\Exception\GuzzleException;
use GuzzleHttp\Exception\RequestException;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use voku\helper\AntiXSS;
use function filter_var;
use function in_array;
use function is_array;
use function is_numeric;
use function is_string;
use function json_decode;
use function str_starts_with;
use function number_format;
use function parse_url;
use function round;
use function rtrim;
use function strtolower;
use function strtoupper;
use function trim;
use const FILTER_VALIDATE_IP;
use const PHP_URL_SCHEME;

final class Epay extends Base
{
    protected array $epay = [];

    public function __construct()
    {
        $this->antiXss = new AntiXSS();
        $apiurl = trim((string) Config::obtain('epay_url'));
        $this->epay['apiurl'] = $apiurl !== '' ? rtrim($apiurl, '/') . '/' : ''; //易支付API地址
        $this->epay['partner'] = trim((string) Config::obtain('epay_pid')); //易支付商户pid
        $this->epay['key'] = trim((string) Config::obtain('epay_key')); //易支付商户Key
        $this->epay['sign_type'] = strtoupper(trim((string) Config::obtain('epay_sign_type'))); //签名方式
        $this->epay['input_charset'] = strtolower('utf-8'); //字符编码
        $this->epay['transport'] = 'https'; //协议 http 或者https
    }

    public static function _name(): string
    {
        return 'epay';
    }

    public static function _enable(): bool
    {
        return self::getActiveGateway('epay');
    }

    public static function _readableName(): string
    {
        return 'EPay';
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
        // EPay 特定参数
        $type = trim((string) $this->antiXss->xss_clean($request->getParam('type')));
        $redir = self::sanitizeReturnUrl($this->antiXss->xss_clean($request->getParam('redir')));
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

        if ($this->epay['apiurl'] === '' || $this->epay['partner'] === '' || $this->epay['key'] === '') {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.gateway_epay_error', $locale),
            ]);
        }

        $price = $invoice->price;

        if ($price <= 0) {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.gateway_invalid_amount', $locale),
            ]);
        }

        $type_text = match ($type) {
            'qqpay' => 'QQ',
            'wxpay' => 'WeChat',
            'epusdt', 'usdt' => 'USDT',
            default => 'Alipay',
        };

        $gatewayName = self::_readableName() . ' ' . $type_text;

        // Keep one unpaid Paylist (tradeno) per invoice and payment channel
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

        $clientIp = trim((string) ($request->getServerParam('REMOTE_ADDR') ?? $_SERVER['REMOTE_ADDR'] ?? ''));
        if ($clientIp === '' || ! filter_var($clientIp, FILTER_VALIDATE_IP)) {
            $clientIp = '127.0.0.1';
        }

        $chargeAmount = round((float) $price * 1.05, 2);

        // 请求参数
        $data = [
            'pid' => $this->epay['partner'],
            'type' => $type,
            'out_trade_no' => $pl->tradeno,
            'notify_url' => self::getCallbackUrl(),
            'return_url' => $redir,
            'name' => $pl->tradeno,
            'money' => number_format($chargeAmount, 2, '.', ''),
            'clientip' => $clientIp,
            'device' => 'jump',
        ];

        $epaySubmit = new EpaySubmit($this->epay);
        $payload = $epaySubmit->buildRequestPara($data);
        $client = new Client();

        try {
            $res = json_decode(
                $client->request(
                    'POST',
                    $this->epay['apiurl'] . 'mapi.php',
                    ['form_params' => $payload]
                )->getBody()->__toString(),
                true
            );

            if (! is_array($res) || ! in_array($res['code'] ?? null, [1, '1'], true)) {
                $upstreamMsg = is_array($res) ? trim((string) ($res['msg'] ?? '')) : '';

                return $response->withJson([
                    'ret' => 0,
                    'msg' => $upstreamMsg !== '' ? $upstreamMsg : I18n::trans('user.gateway_epay_error', $locale),
                ]);
            }

            $payurl = trim((string) ($res['payurl'] ?? ''));
            if (self::isValidExternalRedirectUrl($payurl)) {
                if ($request->getHeaderLine('HX-Request') === 'true') {
                    return $response->withHeader('HX-Redirect', $payurl);
                }

                return $response->withJson([
                    'ret' => 1,
                    'type' => 'payurl',
                    'url' => $payurl,
                ]);
            }

            $qrcode = trim((string) ($res['qrcode'] ?? ''));
            if ($qrcode !== '') {
                return $response->withJson([
                    'ret' => 1,
                    'type' => 'qrcode',
                    'qrcode' => $qrcode,
                ]);
            }

            $urlscheme = trim((string) ($res['urlscheme'] ?? ''));
            if ($urlscheme !== '') {
                $scheme = strtolower((string) parse_url($urlscheme, PHP_URL_SCHEME));
                if ($scheme !== '' && ! in_array($scheme, ['javascript', 'data', 'vbscript'], true)) {
                    return $response->withJson([
                        'ret' => 1,
                        'type' => 'urlscheme',
                        'url' => $urlscheme,
                    ]);
                }
            }

            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.gateway_epay_error', $locale),
            ]);
        } catch (GuzzleException $e) {
            $upstreamMsg = '';
            if ($e instanceof RequestException && $e->hasResponse()) {
                $errRes = json_decode((string) $e->getResponse()?->getBody(), true);
                if (is_array($errRes)) {
                    $upstreamMsg = trim((string) ($errRes['msg'] ?? ''));
                }
            }

            return $response->withJson([
                'ret' => 0,
                'msg' => $upstreamMsg !== '' ? $upstreamMsg : I18n::trans('user.gateway_epay_error', $locale),
            ]);
        }
    }

    public function notify($request, $response, $args): ResponseInterface
    {
        $params = (array) ($request->getParsedBody() ?: $request->getQueryParams());
        if (empty($params)) {
            $params = ! empty($_POST) ? $_POST : $_GET;
        }

        // Verify partner pid if present
        if (isset($params['pid']) && (! is_scalar($params['pid']) || (string) $params['pid'] !== (string) $this->epay['partner'])) {
            return $response->write('failed');
        }

        $epayNotify = new EpayNotify($this->epay);
        $verify_result = $epayNotify->verifyNotify($params);

        if ($verify_result) {
            $trade_status = $params['trade_status'] ?? '';
            $out_trade_no = $params['out_trade_no'] ?? '';
            $money = isset($params['money']) && is_numeric($params['money']) ? (float) $params['money'] : null;

            if ($trade_status === 'TRADE_SUCCESS' && is_string($out_trade_no) && $out_trade_no !== '') {
                if ($money === null) {
                    return $response->write('failed');
                }

                $paylist = (new Paylist())->where('tradeno', $out_trade_no)->first();
                if ($paylist === null) {
                    return $response->write('failed');
                }

                $expectedAmount = round((float) $paylist->total * 1.05, 2);
                if ($money < $expectedAmount - 0.01) {
                    return $response->write('failed');
                }

                $this->postPayment($out_trade_no);
                return $response->write('success');
            }
        }

        return $response->write('failed');
    }

    /**
     * @throws Exception
     */
    public static function getPurchaseHTML(): string
    {
        return View::getSmarty()->fetch('gateway/epay.tpl');
    }

    protected static function ownsPayment(string $gateway): bool
    {
        return str_starts_with($gateway, self::_readableName() . ' ');
    }
}
