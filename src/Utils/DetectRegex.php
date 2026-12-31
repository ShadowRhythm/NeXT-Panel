<?php

declare(strict_types=1);

namespace App\Utils;

use function array_pop;
use function base64_decode;
use function count;
use function end;
use function max;
use function mb_strlen;
use function mb_substr;
use function preg_match;
use function preg_replace;
use function restore_error_handler;
use function set_error_handler;
use function sprintf;
use function strlen;
use function substr;
use function trim;
use const PREG_UNMATCHED_AS_NULL;

/**
 * Validate detect rule regular expressions so rules remain safe and compatible
 * with both PHP (PCRE) and proxy backends (Go RE2 regexp).
 */
final class DetectRegex
{
    private const TOKEN = <<<'REGEX'
/\G(?:
    (?<open>   \( (?:\?:|\?[imsU-]+:|\?[imsU-]+)? )
  | (?<close>  \) )
  | (?<repeat> (?: [*+?] | \{\d+(?:,\d*)?\} ) \?? )
  | (?<one>    \[ \^? \]? (?: \\. | [^\]\\] )+ \]
             | \\ (?: [AbBdDsSwWzZ] | [pP]\{[A-Za-z_]+\} | x[0-9a-fA-F]{2} | x\{[0-9a-fA-F]+\} | [!"#$%&'()*+,\-.\/:;<=>?@\[\\\]^_`{|}~] )
             | [^\\()\[\]*+?{}|] )
  |            \|
)/xAs
REGEX;

    /** Go RE2 maximum repeat count; nested repetitions multiply. */
    private const MAX_REPEAT = 1000;

    private const HTTP_REQUEST = "GET / HTTP/1.1\r\nHost: example.com\r\nUser-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36\r\nAccept: */*\r\nAccept-Language: zh-CN,zh;q=0.9\r\nAccept-Encoding: gzip, deflate\r\nConnection: keep-alive\r\n\r\n";

    /** OpenSSL ClientHello for example.com (invalid UTF-8 bytes replaced with U+FFFD as Go regexp reads it). */
    private const CLIENT_HELLO = <<<'BASE64'
FgMBARcBAAETAwPvv73vv73vv71p77+977+9Ke+/vUkH77+9OO+/ve+/vTdQ77+9Qu+/vSsJIu+/vWrvv73vv702IE7vv73vv70EICJ1VO+/vSwAHO+/
ve+/ve+/ve+/ve+/ve+/ve+/ve+/ve+/ve+/ve+/vRxS77+977+9Bi9S77+977+9U++/vUt1UQAGEwETAhMDAQAA77+9AAoABAACAB0AIwAAABYAAAAX
AAAADQBEAEIJBQkGCQQEAwUDBgMIBwgICBoIGwgcCAkICggLCAQIBQgGBAEFAQYBCREJEgkTCRQJFQkWCRcJGAkZCRoJGwkcBwgAKwADAgMEAC0AAgEB
ADMAJgAkAB0AID7vv710aFpJKBE5IC/vv70WXBRPU++/ve+/ve+/ve+/ve+/vVoxTj4Q77+977+9PCJEABsABwYAAgABAAMAAAAQAA4AAAtleGFtcGxl
LmNvbQAQAA4ADAJoMghodHRwLzEuMQ==
BASE64;

    /**
     * Return an error message explaining why the regex cannot be saved, or null when valid.
     */
    public static function problem(string $regex): ?string
    {
        if (trim($regex) === '') {
            return '正则表达式不能为空：空的规则会让节点断开所有新连接';
        }

        if (preg_match('//u', $regex) !== 1) {
            return '正则表达式不是合法的 UTF-8 文本';
        }

        $problem = self::unsupported($regex);

        if ($problem !== null) {
            return $problem;
        }

        // D: match Go's $ (end of string only, not before trailing newline)
        $pattern = "\x01{$regex}\x01uD";
        $reason = '';
        set_error_handler(static function (int $level, string $message) use (&$reason): bool {
            $reason = (string) preg_replace('/^.*Compilation failed: /', '', $message);

            return true;
        });
        $matched = preg_match($pattern, '');
        restore_error_handler();

        if ($matched === false) {
            return '正则表达式编译不过：' . $reason;
        }

        if ($matched === 1) {
            return '正则表达式能匹配空串，会让节点断开所有新连接：检查有没有多余的 |，或者整条都可有可无（如 .*）';
        }

        foreach (['HTTP 请求' => self::HTTP_REQUEST, 'TLS 握手' => (string) base64_decode(self::CLIENT_HELLO)] as $traffic => $data) {
            $matched = preg_match($pattern, $data);

            if ($matched === 1) {
                return '正则表达式会命中普通的 ' . $traffic . '，让节点断开正常连接：写得更具体些';
            }

            if ($matched === false) {
                return '正则表达式匹配起来太费时，看不出会不会断开正常连接：少用嵌套的 * 和 +';
            }
        }

        return null;
    }

    private static function unsupported(string $regex): ?string
    {
        $groups = [1];
        $last = null;
        $length = strlen($regex);

        for ($offset = 0; $offset < $length; $offset += strlen($token[0])) {
            $known = preg_match(self::TOKEN, $regex, $token, PREG_UNMATCHED_AS_NULL, $offset) === 1;

            if (! $known || ($token['repeat'] !== null && $last === null)) {
                return sprintf(
                    '正则表达式从第 %d 个字符起的「%s」不能用：这里没写完整，或者用了面板和节点不都支持的写法（如环视、反向引用、占有量词）',
                    mb_strlen(substr($regex, 0, $offset), 'UTF-8') + 1,
                    mb_substr(substr($regex, $offset), 0, 10, 'UTF-8')
                );
            }

            if ($token['open'] !== null) {
                $groups[] = 1;
                $last = null;
            } elseif ($token['close'] !== null) {
                $last = count($groups) > 1 ? array_pop($groups) : 1;
            } elseif ($token['repeat'] !== null) {
                $rawMax = $token['max'] ?? null;
                $rawMin = $token['min'] ?? null;
                $repeatCount = 1;
                if ($rawMax !== null && $rawMax !== '') {
                    $repeatCount = max(1, (int) $rawMax);
                } elseif ($rawMin !== null && $rawMin !== '') {
                    $repeatCount = max(1, (int) $rawMin);
                } elseif (preg_match('/^\{(\d+)(?:,(\d*))?\}/', $token['repeat'], $m) === 1) {
                    $repeatCount = max(1, (int) (($m[2] ?? '') !== '' ? $m[2] : $m[1]));
                }
                $last *= $repeatCount;

                if ($last > self::MAX_REPEAT) {
                    return '正则表达式的重复次数太多：节点最多收 ' . self::MAX_REPEAT . ' 次，嵌套的按相乘算';
                }
            } else {
                $last = $token['one'] !== null ? 1 : null;
            }

            $groups[count($groups) - 1] = max((int) end($groups), $last ?? 1);

            if ($token['repeat'] !== null) {
                $last = null;
            }
        }

        return null;
    }
}
