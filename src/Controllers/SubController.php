<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Models\Config;
use App\Models\Link;
use App\Models\SubscribeLog;
use App\Services\I18n;
use App\Services\RateLimit;
use App\Services\Subscribe;
use App\Services\Subscribe\Only;
use App\Utils\ResponseHelper;
use GuzzleHttp\Exception\GuzzleException;
use Psr\Http\Client\ClientExceptionInterface;
use Psr\Http\Message\ResponseInterface;
use RedisException;
use Telegram\Bot\Exceptions\TelegramSDKException;
use function hash;
use function hash_equals;
use function in_array;
use function preg_replace;
use function strtotime;
use function trim;

final class SubController extends BaseController
{
    /**
     * @throws ClientExceptionInterface
     * @throws GuzzleException
     * @throws RedisException
     * @throws TelegramSDKException
     */
    public function index($request, $response, $args): ResponseInterface
    {
        $err_msg = I18n::trans('user.invalid_sub_link');
        $subtype = $args['subtype'];
        $subtype_list = [
            'json', 'clash', 'stash', 'loon', 'sip008', 'singbox', 'v2rayjson',
            'sip002', 'ss', 'v2ray', 'vless', 'trojan', 'qx',
            'hysteria2', 'hysteria', 'hy2', 'anytls',
        ];

        if (! Config::obtainOrEnv('subscribe_enable', 'Subscribe', true) ||
            ! in_array($subtype, $subtype_list) ||
            'https://' . $request->getHeaderLine('Host') !== Config::getSubUrl()
        ) {
            return ResponseHelper::error($response, $err_msg);
        }

        $token = (string) $this->antiXss->xss_clean((string) $args['token']);

        if ($token === '') {
            return ResponseHelper::error($response, $err_msg);
        }

        if (Config::obtain('enable_rate_limit')) {
            $rateLimit = new RateLimit();
            if (! $rateLimit->checkRateLimit('sub_ip', (string) ($request->getServerParam('REMOTE_ADDR') ?? '')) ||
                ! $rateLimit->checkRateLimit('sub_token', hash('sha256', $token))
            ) {
                return ResponseHelper::error($response, $err_msg);
            }
        }

        $link = (new Link())->where('token', $token)->first();

        if ($link === null || ! hash_equals((string) $link->token, $token) || ! $link->isValid()) {
            return ResponseHelper::error($response, $err_msg);
        }

        $user = $link->user();
        if ($user === null) {
            return ResponseHelper::error($response, $err_msg);
        }
        $only = Only::of($request->getQueryParams()['only'] ?? null);
        $sub_info = Subscribe::getContent($user, $subtype, $only);

        $content_type = match ($subtype) {
            'clash', 'stash' => 'application/yaml',
            'loon' => 'text/plain; charset=utf-8',
            'json','sip008','singbox','v2rayjson' => 'application/json',
            default => 'text/plain',
        };

        $sub_details = ' upload=' . $user->u
        . '; download=' . $user->d
        . '; total=' . $user->transfer_enable
        . '; expire=' . strtotime($user->class_expire);
        // Clash specific
        $safeAppName = trim((string) preg_replace('/[\r\n"\\\\;]+/', '_', Config::getAppName()));
        if ($safeAppName === '') {
            $safeAppName = 'subscription';
        }
        $sub_content_disposition = 'attachment; filename="' . $safeAppName . '"';
        $sub_profile_update_interval = 6;
        $sub_profile_web_page_url = $_ENV['baseUrl'];

        if (Config::obtain('subscribe_log')) {
            (new SubscribeLog())->add(
                $user,
                $subtype,
                $this->antiXss->xss_clean($request->getHeaderLine('User-Agent'))
            );
        }

        if (in_array($subtype, ['clash', 'stash', 'loon'], true)) {
            return $response->withHeader('Subscription-Userinfo', $sub_details)
                ->withHeader('Content-Disposition', $sub_content_disposition)
                ->withHeader('Profile-Update-Interval', $sub_profile_update_interval)
                ->withHeader('Profile-Web-Page-Url', $sub_profile_web_page_url)
                ->withHeader('Content-Type', $content_type)
                ->write($sub_info);
        }

        return $response->withHeader('Subscription-Userinfo', $sub_details)
            ->withHeader('Content-Type', $content_type)
            ->write($sub_info);
    }
}
