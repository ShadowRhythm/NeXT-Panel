<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Models\Config;
use App\Models\User;
use App\Services\Auth\Cookie as AuthCookie;
use App\Services\Cache;
use App\Services\Captcha;
use App\Services\I18n;
use App\Services\Password;
use App\Services\RateLimit;
use App\Utils\Hash;
use App\Utils\ResponseHelper;
use Psr\Http\Message\ResponseInterface;
use RedisException;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use Smarty\Exception;
use Throwable;
use function error_log;
use function is_string;
use function str_contains;
use function strlen;
use function strtolower;
use function trim;

final class PasswordController extends BaseController
{
    /**
     * @throws Exception
     */
    public function reset(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $captcha = [];

        if (Config::obtain('enable_reset_password_captcha')) {
            $captcha = Captcha::generate();
        }

        return $response->write(
            $this->view()
                ->assign('captcha', $captcha)
                ->fetch('password/reset.tpl')
        );
    }

    public function handleReset(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $locale = I18n::getCurrentLocale();

        if (Config::obtain('enable_reset_password_captcha')) {
            $ret = Captcha::verify($request->getParams());

            if (! $ret) {
                return ResponseHelper::error($response, I18n::trans('user.captcha_failed', $locale));
            }
        }

        $rawEmail = $request->getParam('email');
        $email = is_string($rawEmail) ? strtolower(trim($this->antiXss->xss_clean($rawEmail))) : '';

        if ($email === '') {
            return ResponseHelper::error($response, I18n::trans('user.email_empty', $locale));
        }

        if (! (new RateLimit())->checkRateLimit('email_request_ip', (string) ($request->getServerParam('REMOTE_ADDR') ?? '')) ||
            ! (new RateLimit())->checkRateLimit('email_request_address', $email)
        ) {
            return ResponseHelper::error($response, I18n::trans('user.request_too_frequent', $locale));
        }

        $user = (new User())->where('email', $email)->first();
        $msg = I18n::trans('user.reset_password_email_sent', $locale);

        if ($user !== null) {
            try {
                Password::sendResetEmail($user->email);
            } catch (Throwable $e) {
                error_log('Password reset email send error: ' . $e->getMessage());
            }
        }

        return ResponseHelper::success($response, $msg);
    }

    /**
     * @throws Exception
     */
    public function token(ServerRequest $request, Response $response, array $args)
    {
        $token = $this->antiXss->xss_clean($args['token']);
        $redis = Cache::client();
        if ($redis === null) {
            return $response->withStatus(302)->withHeader('Location', '/password/reset');
        }

        try {
            $email = $redis->get('password_reset:' . $token);
        } catch (RedisException) {
            return $response->withStatus(302)->withHeader('Location', '/password/reset');
        }

        if (! $email) {
            return $response->withStatus(302)->withHeader('Location', '/password/reset');
        }

        return $response->write(
            $this->view()
                ->assign('token', $token)
                ->fetch('password/token.tpl')
        );
    }

    public function handleToken(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $locale = I18n::getCurrentLocale();
        $token = $args['token'] ?? '';
        if ($token === '' || str_contains($token, 'location.pathname') || str_contains($token, '{')) {
            $token = $request->getParam('token') ?? '';
        }
        $token = $this->antiXss->xss_clean($token);
        $password = $request->getParam('password');
        $confirm_password = $request->getParam('confirm_password');

        if (! is_string($password) || ! is_string($confirm_password)) {
            return ResponseHelper::error($response, I18n::trans('user.password_not_match', $locale));
        }

        if ($password !== $confirm_password) {
            return ResponseHelper::error($response, I18n::trans('user.password_not_match', $locale));
        }

        if (strlen($password) < 8) {
            return ResponseHelper::error($response, I18n::trans('user.password_too_short', $locale));
        }

        $redis = Cache::client();
        if ($redis === null) {
            return ResponseHelper::error($response, I18n::trans('user.invalid_token', $locale));
        }

        try {
            $email = $redis->get('password_reset:' . $token);
        } catch (RedisException) {
            return ResponseHelper::error($response, I18n::trans('user.invalid_token', $locale));
        }

        if (! $email) {
            return ResponseHelper::error($response, I18n::trans('user.invalid_token', $locale));
        }

        $user = (new User())->where('email', $email)->first();

        if ($user === null) {
            return ResponseHelper::error($response, I18n::trans('user.invalid_token', $locale));
        }
        // reset password
        $hashPassword = Hash::passwordHash($password);
        $user->pass = $hashPassword;

        if (! $user->save()) {
            return ResponseHelper::error($response, I18n::trans('user.reset_failed_retry', $locale));
        }

        try {
            $redis->del('password_reset:' . $token);
        } catch (RedisException) {
            // ignore
        }

        try {
            AuthCookie::revokeOtherSessions((int) $user->id);
        } catch (Throwable) {
            // ignore if user_session table is not migrated yet
        }

        if (Config::obtain('enable_forced_replacement')) {
            $user->removeLink();
        }

        return $response->withHeader('HX-Redirect', '/auth/login')->withJson([
            'ret' => 1,
            'msg' => I18n::trans('user.reset_success', $locale),
        ]);
    }
}
