<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Services\I18n;
use App\Utils\Cookie;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function is_array;
use function parse_url;
use function preg_match;
use function str_contains;
use function str_starts_with;
use function strcasecmp;
use function time;

final class LocaleController extends BaseController
{
    public function switch(ServerRequest $request, Response $response, array $args): Response
    {
        $lang = $args['lang'] ?? '';

        if (I18n::isValidLocale($lang)) {
            // Cookie::set uses secure:true; also call setcookie without secure for HTTP environments
            Cookie::set(['locale' => $lang], time() + 86400 * 365);
            // Ensure current request also sees the new locale immediately
            $_COOKIE['locale'] = $lang;

            // If user is logged in, persist to DB as well
            if ($this->user->isLogin) {
                $this->user->locale = $lang;
                $this->user->save();
            }
        }

        $referer = $request->getHeaderLine('Referer');
        $redirectUrl = $this->isSafeRedirect($referer) ? $referer : '/';

        return $response->withStatus(302)->withHeader('Location', $redirectUrl);
    }

    private function isSafeRedirect(string $url): bool
    {
        if ($url === '' || preg_match('/[\x00-\x1f\x7f]/', $url) === 1 || str_contains($url, '/locale/')) {
            return false;
        }

        if (str_starts_with($url, '/')) {
            return ! str_starts_with($url, '//') && ! str_starts_with($url, '/\\');
        }

        $parts = parse_url($url);
        $base = parse_url((string) ($_ENV['baseUrl'] ?? ''));
        if (! is_array($parts) || ! is_array($base)) {
            return false;
        }

        if (
            ! isset($parts['scheme'], $parts['host'], $base['scheme'], $base['host'])
            || strcasecmp((string) $parts['scheme'], (string) $base['scheme']) !== 0
            || strcasecmp((string) $parts['host'], (string) $base['host']) !== 0
        ) {
            return false;
        }

        $urlPort = $parts['port'] ?? null;
        $basePort = $base['port'] ?? null;

        return $urlPort === $basePort;
    }
}
