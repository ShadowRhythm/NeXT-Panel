<?php

declare(strict_types=1);

namespace App\Services\Gateway;

use Alipay\OpenAPISDK\Api\AlipayTradeApi;
use Alipay\OpenAPISDK\ApiException;
use Alipay\OpenAPISDK\Model\AlipayTradePrecreateModel;
use Alipay\OpenAPISDK\Model\AlipayTradeQueryModel;
use Alipay\OpenAPISDK\Util\AlipayConfigUtil;
use Alipay\OpenAPISDK\Util\AlipayLogger;
use Alipay\OpenAPISDK\Util\Model\AlipayConfig;
use App\Models\Config;
use App\Models\Invoice;
use App\Models\Paylist;
use App\Services\Auth;
use App\Services\I18n;
use App\Services\View;
use Exception;
use GuzzleHttp\Client;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use Throwable;
use voku\helper\AntiXSS;
use function is_string;

final class AlipayF2F extends Base
{
    private AlipayConfig $alipayConfig;

    public function __construct()
    {
        $this->antiXss = new AntiXSS();
        AlipayLogger::setNeedEnableLogger(false);
        $this->alipayConfig = new AlipayConfig();
        $this->alipayConfig->setAppid(Config::obtain('f2f_pay_app_id'));
        $this->alipayConfig->setPrivateKey(Config::obtain('f2f_pay_private_key'));
        $this->alipayConfig->setAlipayPublicKey(Config::obtain('f2f_pay_public_key'));
    }

    public static function _name(): string
    {
        return 'f2f';
    }

    public static function _readableName(): string
    {
        return 'Alipay F2F';
    }

    public static function _enable(): bool
    {
        return self::getActiveGateway('f2f');
    }

    /**
     * @throws Exception
     */
    public static function getPurchaseHTML(): string
    {
        return View::getSmarty()->fetch('gateway/f2f.tpl');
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

        if ($price <= 0) {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.gateway_invalid_amount', $locale),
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

        $f2f_pay_notify_url = Config::obtain('f2f_pay_notify_url');

        if ($f2f_pay_notify_url === '') {
            $notifyUrl = self::getCallbackUrl();
        } else {
            $notifyUrl = $f2f_pay_notify_url;
        }

        try {
            $api = $this->createApi();
            $aliRequest = new AlipayTradePrecreateModel();
            $aliRequest->setOutTradeNo($pl->tradeno);
            $aliRequest->setTotalAmount($price);
            $aliRequest->setSubject($pl->tradeno);
            $aliRequest->setNotifyUrl($notifyUrl);

            $aliResponse = $api->precreate($aliRequest);
            // 获取收款二维码内容
            $qrCode = $aliResponse->getQrCode();
        } catch (ApiException|Throwable $e) {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.gateway_payment_request_failed', $locale, ['error' => $e->getMessage()]),
            ]);
        }

        if (! is_string($qrCode) || $qrCode === '') {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.gateway_no_payment_url', $locale),
            ]);
        }

        return $response->withJson([
            'ret' => 1,
            'qrcode' => $qrCode,
        ]);
    }

    public function notify($request, $response, $args): ResponseInterface
    {
        $params = (array) ($request->getParsedBody() ?: $_POST);
        $out_trade_no = $params['out_trade_no'] ?? null;

        if (! is_string($out_trade_no) || $out_trade_no === '') {
            return $response->write('failed');
        }

        try {
            $api = $this->createApi();
            $aliRequest = new AlipayTradeQueryModel();
            $aliRequest->setOutTradeNo($out_trade_no);
            $aliResponse = $api->query($aliRequest);

            if ($aliResponse->getTradeStatus() === 'TRADE_SUCCESS') {
                $totalAmount = (float) $aliResponse->getTotalAmount();
                $this->postPayment($aliResponse->getOutTradeNo(), $totalAmount);
                // https://opendocs.alipay.com/open/194/103296#%E5%BC%82%E6%AD%A5%E9%80%9A%E7%9F%A5%E7%89%B9%E6%80%A7
                return $response->write('success');
            }
        } catch (\Throwable) {
            return $response->write('failed');
        }

        return $response->write('failed');
    }

    private function createApi(): AlipayTradeApi
    {
        $alipayTradeApi = new AlipayTradeApi(new Client());
        $alipayConfigUtil = new AlipayConfigUtil($this->alipayConfig);
        $alipayTradeApi->setAlipayConfigUtil($alipayConfigUtil);

        return $alipayTradeApi;
    }
}
