<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Config;
use function preg_match;
use function trim;

final class SiteImage
{
    public const CORE_ICON = '/favicon.ico';

    public static function isAddress(string $value): bool
    {
        return preg_match('~^(?:https?://[^\s/]|/(?!/))\S*$~Di', $value) === 1;
    }

    public static function logo(): string
    {
        $logo = trim((string) Config::obtain('site_logo'));

        return self::isAddress($logo) ? $logo : '';
    }

    public static function icon(): string
    {
        $icon = trim((string) Config::obtain('site_icon'));

        return $icon !== '' && self::isAddress($icon) ? $icon : self::CORE_ICON;
    }
}
