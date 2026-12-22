<?php

declare(strict_types=1);

namespace App\Utils;

use function explode;
use function filter_var;
use function is_string;
use function parse_url;
use function setcookie;
use function strcasecmp;
use function trim;
use const FILTER_VALIDATE_IP;
use const PHP_URL_HOST;

final class Cookie
{
    public static function set(array $arg, int $time): void
    {
        $isHttps = (! empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off')
            || (($_SERVER['SERVER_PORT'] ?? '') == 443)
            || (($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '') === 'https');

        foreach ($arg as $key => $value) {
            setcookie((string) $key, (string) $value, [
                'expires' => $time,
                'path' => '/',
                'secure' => $isHttps,
                'httponly' => true,
                'samesite' => 'Lax',
            ]);
        }
    }

    public static function setWithDomain(array $arg, int $time, string $domain): void
    {
        $isHttps = (! empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off')
            || (($_SERVER['SERVER_PORT'] ?? '') == 443)
            || (($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '') === 'https');

        $cleanDomain = trim(explode(':', $domain)[0]);
        $baseHost = parse_url((string) ($_ENV['baseUrl'] ?? ''), PHP_URL_HOST);

        $cookieOptions = [
            'expires' => $time,
            'path' => '/',
            'secure' => $isHttps,
            'httponly' => true,
            'samesite' => 'Lax',
        ];

        if (
            $cleanDomain !== ''
            && is_string($baseHost)
            && $baseHost !== ''
            && strcasecmp($cleanDomain, $baseHost) === 0
            && ! filter_var($cleanDomain, FILTER_VALIDATE_IP)
            && strcasecmp($cleanDomain, 'localhost') !== 0
        ) {
            $cookieOptions['domain'] = $cleanDomain;
        }

        foreach ($arg as $key => $value) {
            setcookie((string) $key, (string) $value, $cookieOptions);
        }
    }

    public static function get(string $key): ?string
    {
        return $_COOKIE[$key] ?? null;
    }
}
