<?php

declare(strict_types=1);

namespace App\Services\Gateway\Epay;

use App\Models\Config;
use function hash;
use function hash_equals;
use function in_array;
use function is_scalar;
use function is_string;
use function ksort;
use function stripslashes;
use function strlen;
use function strtolower;
use function substr;
use function trim;

final class EpayTool
{
    private static function getSignAlgo(): string
    {
        $algo = strtolower(trim((string) Config::obtain('epay_sign_type')));

        return in_array($algo, ['md5', 'sha256'], true) ? $algo : 'md5';
    }

    public static function sign($prestr, $key): string
    {
        $prestr .= $key;

        return hash(self::getSignAlgo(), $prestr);
    }

    public static function verify($prestr, $sign, $key): bool
    {
        if (! is_string($sign) || $sign === '' || ! is_string($key) || $key === '') {
            return false;
        }

        $prestr .= $key;
        $correct_sign = hash(self::getSignAlgo(), $prestr);

        return hash_equals($correct_sign, strtolower(trim($sign)));
    }

    public static function createLinkstring($para): string
    {
        $arg = '';

        foreach ($para as $key => $val) {
            if (! is_scalar($val)) {
                continue;
            }
            $arg .= $key . '=' . $val . '&';
        }
        //去掉最后一个&字符
        $arg = substr($arg, 0, strlen($arg) - 1);
        //如果存在转义字符，那么去掉转义
        return stripslashes($arg);
    }

    public static function paraFilter($para): array
    {
        $para_filter = [];

        foreach ($para as $key => $val) {
            if (! is_scalar($val) || $key === 'sign' || $key === 'sign_type' || $val === '') {
                continue;
            }
            $para_filter[$key] = $val;
        }

        return $para_filter;
    }

    public static function argSort($para)
    {
        ksort($para);

        return $para;
    }
}
