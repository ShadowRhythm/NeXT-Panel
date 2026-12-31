<?php

declare(strict_types=1);

namespace App\Services\MFA;

use App\Controllers\AuthController;
use App\Models\Config;
use App\Models\MFADevice;
use App\Models\User;
use App\Services\Cache;
use Exception;
use Vectorface\GoogleAuthenticator;
use function date;
use function error_log;
use function hash_equals;
use function intdiv;
use function is_array;
use function is_string;
use function json_decode;
use function json_encode;
use function preg_match;
use function rawurlencode;
use function session_id;
use function time;
use function trim;

final class TOTP
{
    /**
     * @throws Exception
     */
    public static function generateGaToken(): string
    {
        $ga = new GoogleAuthenticator();
        return $ga->createSecret(32);
    }

    public static function registerRequest(User $user): array
    {
        AuthController::startSessionIfNeeded();
        try {
            $TOTPDevice = (new MFADevice())->where('userid', $user->id)
                ->where('type', 'totp')
                ->first();
            if ($TOTPDevice !== null) {
                return [
                    'ret' => 0,
                    'msg' => '您已经注册过TOTP设备，请勿重复注册',
                ];
            }
            $sid = session_id();
            if ($sid === '') {
                return [
                    'ret' => 0,
                    'msg' => '会话异常，请刷新页面重试',
                ];
            }
            $ga = new GoogleAuthenticator();
            $token = $ga->createSecret(32);
            $redis = Cache::client();
            if ($redis === null) {
                return [
                    'ret' => 0,
                    'msg' => '缓存服务不可用，请稍后重试',
                ];
            }
            $redis->setex('totp_register_' . $sid, 300, $token);
            return [
                'ret' => 1,
                'msg' => '',
                'token' => $token,
                'url' => self::getGaUrl($user, $token),
            ];
        } catch (Exception $e) {
            error_log('TOTP registerRequest error: ' . $e->getMessage());
            return [
                'ret' => 0,
                'msg' => '请求失败，请稍后重试',
            ];
        }
    }

    public static function getGaUrl(User $user, string $token): string
    {
        return 'otpauth://totp/' . rawurlencode(Config::getAppName()) . ':' . rawurlencode($user->email) . '?secret=' . $token . '&issuer=' . rawurlencode(Config::getAppName());
    }

    public static function registerHandle(User $user, string $code): array
    {
        AuthController::startSessionIfNeeded();
        $sid = session_id();
        if ($sid === '') {
            return ['ret' => 0, 'msg' => '会话异常，请刷新页面重试'];
        }
        $redis = Cache::client();
        if ($redis === null) {
            return ['ret' => 0, 'msg' => '缓存服务不可用，请稍后重试'];
        }
        $token = $redis->get('totp_register_' . $sid);
        if (! is_string($token) || $token === '') {
            return ['ret' => 0, 'msg' => '注册请求已过期，请刷新页面重试'];
        }
        $code = trim($code);
        $ga = new GoogleAuthenticator();
        if (preg_match('/^\d{6}$/', $code) !== 1 || ! $ga->verifyCode($token, $code)) {
            return ['ret' => 0, 'msg' => '验证码错误'];
        }
        $MFADevice = new MFADevice();
        $MFADevice->userid = $user->id;
        $MFADevice->name = 'TOTP';
        $MFADevice->rawid = 'TOTP';
        $MFADevice->body = json_encode(['token' => $token, 'last_step' => intdiv(time(), 30)]);
        $MFADevice->type = 'totp';
        $MFADevice->created_at = date('Y-m-d H:i:s');
        $MFADevice->save();
        $redis->del('totp_register_' . $sid);
        return ['ret' => 1, 'msg' => '注册成功'];
    }

    public static function assertHandle(User $user, string $code): array
    {
        try {
            $TOTPDevice = (new MFADevice())->where('userid', $user->id)
                ->where('type', 'totp')
                ->first();
            if ($TOTPDevice === null) {
                return [
                    'ret' => 0,
                    'msg' => '您还没有注册TOTP设备，请先注册',
                ];
            }
            $body = json_decode((string) $TOTPDevice->body, true);
            $secret = is_array($body) ? (string) ($body['token'] ?? '') : '';
            $lastStep = is_array($body) ? (int) ($body['last_step'] ?? 0) : 0;
            $code = trim($code);
            if ($secret === '' || preg_match('/^\d{6}$/', $code) !== 1) {
                return [
                    'ret' => 0,
                    'msg' => '验证码错误',
                ];
            }

            $ga = new GoogleAuthenticator();
            $currentSlice = intdiv(time(), 30);
            $matchedSlice = null;
            for ($offset = -1; $offset <= 1; $offset++) {
                $slice = $currentSlice + $offset;
                if (hash_equals($ga->getCode($secret, $slice), $code)) {
                    $matchedSlice = $slice;
                    break;
                }
            }

            if ($matchedSlice === null) {
                return [
                    'ret' => 0,
                    'msg' => '验证码错误',
                ];
            }

            if ($matchedSlice <= $lastStep) {
                return [
                    'ret' => 0,
                    'msg' => '验证码已被使用，请等待新验证码',
                ];
            }

            $body['last_step'] = $matchedSlice;
            $TOTPDevice->body = (string) json_encode($body);
            $TOTPDevice->used_at = date('Y-m-d H:i:s');
            $TOTPDevice->save();

            return [
                'ret' => 1,
                'msg' => '',
            ];
        } catch (Exception $e) {
            error_log('TOTP assertHandle error: ' . $e->getMessage());
            return [
                'ret' => 0,
                'msg' => '请求失败，请稍后重试',
            ];
        }
    }
}
