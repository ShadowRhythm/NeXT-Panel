<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Config;
use App\Models\Order;
use App\Models\Product;
use App\Models\User;
use App\Models\UserTrafficExchangeLog;
use App\Utils\Tools;
use function array_is_list;
use function date;
use function is_array;
use function is_numeric;
use function json_decode;
use function ksort;
use function max;
use function round;
use function strtotime;
use function time;
use function trim;

final class TrafficExchange
{
    public const BYTES_PER_GB = 1073741824;

    /**
     * Load runtime configuration for traffic-to-class exchange.
     *
     * @return array{
     *     enabled: bool,
     *     rates: array<int, array{class: int, gb_per_day: float, speed_limit: int, ip_limit: int, node_group: int}>,
     *     min_days: int,
     *     max_days: int,
     *     min_remain_gb: int,
     *     cooldown_days: int
     * }
     */
    public static function getConfig(): array
    {
        $enabled = (bool) Config::obtain('enable_traffic_exchange_class');
        $rates = self::parseRatesConfig((string) Config::obtain('traffic_exchange_class_rates'));
        $minDays = max(1, (int) Config::obtain('traffic_exchange_min_days'));
        $maxDays = max($minDays, (int) Config::obtain('traffic_exchange_max_days'));
        $minRemainGb = max(0, (int) Config::obtain('traffic_exchange_min_remain_gb'));
        $cooldownDays = max(0, (int) Config::obtain('traffic_exchange_cooldown_days'));

        return [
            'enabled' => $enabled,
            'rates' => $rates,
            'min_days' => $minDays,
            'max_days' => $maxDays,
            'min_remain_gb' => $minRemainGb,
            'cooldown_days' => $cooldownDays,
        ];
    }

    /**
     * Parse JSON rate configuration into a class-keyed map sorted ascending.
     *
     * Supports:
     * - {"1": {"gb_per_day": 10, "speed_limit": 0, "ip_limit": 0, "node_group": 0}}
     * - {"1": 10}
     * - [{"class": 1, "gb_per_day": 10, "speed_limit": 0, "ip_limit": 0, "node_group": 0}]
     *
     * @return array<int, array{class: int, gb_per_day: float, speed_limit: int, ip_limit: int, node_group: int}>
     */
    public static function parseRatesConfig(string $rawJson): array
    {
        $trimmed = trim($rawJson);
        if ($trimmed === '') {
            return [];
        }

        $decoded = json_decode($trimmed, true);
        if (! is_array($decoded) || $decoded === []) {
            return [];
        }

        $rates = [];
        $isList = array_is_list($decoded);

        foreach ($decoded as $key => $entry) {
            if ($isList) {
                if (! is_array($entry)) {
                    continue;
                }
                $classLevel = (int) ($entry['class'] ?? 0);
                $gbPerDay = (float) ($entry['gb_per_day'] ?? 0);
                $speedLimit = max(0, (int) ($entry['speed_limit'] ?? 0));
                $ipLimit = max(0, (int) ($entry['ip_limit'] ?? 0));
                $nodeGroup = max(0, (int) ($entry['node_group'] ?? 0));
            } else {
                if (! is_numeric((string) $key)) {
                    continue;
                }
                $classLevel = (int) $key;
                if (is_array($entry)) {
                    $gbPerDay = (float) ($entry['gb_per_day'] ?? 0);
                    $speedLimit = max(0, (int) ($entry['speed_limit'] ?? 0));
                    $ipLimit = max(0, (int) ($entry['ip_limit'] ?? 0));
                    $nodeGroup = max(0, (int) ($entry['node_group'] ?? 0));
                } elseif (is_numeric($entry)) {
                    $gbPerDay = (float) $entry;
                    $speedLimit = 0;
                    $ipLimit = 0;
                    $nodeGroup = 0;
                } else {
                    continue;
                }
            }

            if ($classLevel <= 0 || $gbPerDay <= 0) {
                continue;
            }

            $rates[$classLevel] = [
                'class' => $classLevel,
                'gb_per_day' => round($gbPerDay, 4),
                'speed_limit' => $speedLimit,
                'ip_limit' => $ipLimit,
                'node_group' => $nodeGroup,
            ];
        }

        ksort($rates);

        return $rates;
    }

    public static function calculateCostBytes(float $gbPerDay, int $days): int
    {
        if ($gbPerDay <= 0 || $days <= 0) {
            return 0;
        }

        return (int) round($gbPerDay * $days * self::BYTES_PER_GB);
    }

    public static function isUserClassExpired(User $user, int $now): bool
    {
        if ((int) ($user->class ?? 0) <= 0) {
            return true;
        }

        $expireRaw = trim((string) ($user->class_expire ?? ''));
        if ($expireRaw === '' || $expireRaw === '0000-00-00 00:00:00') {
            return true;
        }

        $expireTs = strtotime($expireRaw);

        return $expireTs === false || $expireTs <= $now;
    }

    public static function hasBlockingPackageOrder(int $userId, int $now): bool
    {
        $orders = (new Order())
            ->where('user_id', $userId)
            ->whereIn('product_type', ['tabp', 'time'])
            ->whereIn('status', ['activated', 'pending_activation'])
            ->get(['id', 'product_type', 'product_content', 'status', 'update_time']);

        foreach ($orders as $order) {
            if ($order->status === 'pending_activation') {
                return true;
            }

            if ($order->product_type === 'tabp' && $order->status === 'activated') {
                $days = max(1, Product::getCycleDaysFromContent($order->product_content, 30));
                $expireTs = (int) $order->update_time + $days * 86400;
                if ($expireTs > $now) {
                    return true;
                }
            }
        }

        return false;
    }

    /**
     * Evaluate whether a user is currently eligible for traffic-to-class exchange.
     *
     * @param array{
     *     enabled: bool,
     *     rates: array<int, array{class: int, gb_per_day: float, speed_limit: int, ip_limit: int, node_group: int}>,
     *     min_days: int,
     *     max_days: int,
     *     min_remain_gb: int,
     *     cooldown_days: int
     * } $config
     *
     * @return array{
     *     enabled: bool,
     *     eligible: bool,
     *     reason_key: ?string,
     *     reason_params: array<string, mixed>,
     *     unused_bytes: int,
     *     unused_gb: float,
     *     min_remain_bytes: int,
     *     exchangeable_bytes: int,
     *     exchangeable_gb: float,
     *     cooldown_until: ?int
     * }
     */
    public static function evaluateEligibility(
        User $user,
        int $now,
        bool $hasBlockingOrder,
        ?int $lastExchangeAt,
        array $config
    ): array {
        $unusedBytes = max(0, (int) $user->transfer_enable - ((int) $user->u + (int) $user->d));
        $minRemainBytes = Tools::gbToB($config['min_remain_gb']);
        $exchangeableBytes = max(0, $unusedBytes - $minRemainBytes);

        $reasonKey = null;
        $reasonParams = [];
        $cooldownUntil = null;

        if (! $config['enabled'] || $config['rates'] === []) {
            $reasonKey = 'user.traffic_exchange_disabled';
        } elseif ((int) ($user->is_banned ?? 0) !== 0 || (int) ($user->is_shadow_banned ?? 0) !== 0) {
            $reasonKey = 'user.traffic_exchange_account_restricted';
        } elseif (! self::isUserClassExpired($user, $now)) {
            $reasonKey = 'user.traffic_exchange_only_expired_or_free';
        } elseif ($hasBlockingOrder) {
            $reasonKey = 'user.traffic_exchange_has_active_package';
        } elseif ($config['cooldown_days'] > 0 && $lastExchangeAt !== null) {
            $unlockAt = $lastExchangeAt + $config['cooldown_days'] * 86400;
            if ($unlockAt > $now) {
                $cooldownUntil = $unlockAt;
                $reasonKey = 'user.traffic_exchange_in_cooldown';
                $reasonParams = ['date' => Tools::toDateTime($unlockAt)];
            }
        }

        return [
            'enabled' => $config['enabled'] && $config['rates'] !== [],
            'eligible' => $reasonKey === null,
            'reason_key' => $reasonKey,
            'reason_params' => $reasonParams,
            'unused_bytes' => $unusedBytes,
            'unused_gb' => round($unusedBytes / self::BYTES_PER_GB, 2),
            'min_remain_bytes' => $minRemainBytes,
            'exchangeable_bytes' => $exchangeableBytes,
            'exchangeable_gb' => round($exchangeableBytes / self::BYTES_PER_GB, 2),
            'cooldown_until' => $cooldownUntil,
        ];
    }

    public static function getStatusForUser(User $user): array
    {
        $now = time();
        $config = self::getConfig();
        $hasBlockingOrder = self::hasBlockingPackageOrder((int) $user->id, $now);
        $lastLog = (new UserTrafficExchangeLog())
            ->where('user_id', (int) $user->id)
            ->orderBy('id', 'desc')
            ->first();
        $lastExchangeAt = $lastLog !== null ? (int) $lastLog->created_at : null;

        $eligibility = self::evaluateEligibility($user, $now, $hasBlockingOrder, $lastExchangeAt, $config);

        return [
            'config' => $config,
            'eligibility' => $eligibility,
        ];
    }

    /**
     * Execute a traffic-for-class exchange atomically inside a DB transaction.
     *
     * @return array{ret: int, msg: string, data?: array<string, mixed>}
     */
    public static function exchange(int $userId, int $targetClass, int $days, ?string $locale = null): array
    {
        $config = self::getConfig();

        if (! $config['enabled'] || $config['rates'] === []) {
            return [
                'ret' => 0,
                'msg' => I18n::trans('user.traffic_exchange_disabled', $locale),
            ];
        }

        if (! isset($config['rates'][$targetClass])) {
            return [
                'ret' => 0,
                'msg' => I18n::trans('user.traffic_exchange_invalid_class', $locale),
            ];
        }

        if ($days < $config['min_days'] || $days > $config['max_days']) {
            return [
                'ret' => 0,
                'msg' => I18n::trans('user.traffic_exchange_invalid_days', $locale, [
                    'min' => $config['min_days'],
                    'max' => $config['max_days'],
                ]),
            ];
        }

        $rate = $config['rates'][$targetClass];
        $costBytes = self::calculateCostBytes($rate['gb_per_day'], $days);
        if ($costBytes <= 0) {
            return [
                'ret' => 0,
                'msg' => I18n::trans('user.traffic_exchange_invalid_class', $locale),
            ];
        }

        $result = DB::transaction(static function () use ($userId, $targetClass, $days, $rate, $costBytes, $config, $locale): array {
            $now = time();
            $user = User::where('id', $userId)->lockForUpdate()->first();
            if ($user === null) {
                return [
                    'ret' => 0,
                    'msg' => I18n::trans('user.traffic_exchange_account_restricted', $locale),
                ];
            }

            $hasBlockingOrder = self::hasBlockingPackageOrder($userId, $now);
            $lastLog = UserTrafficExchangeLog::where('user_id', $userId)
                ->orderBy('id', 'desc')
                ->lockForUpdate()
                ->first();
            $lastExchangeAt = $lastLog !== null ? (int) $lastLog->created_at : null;

            $eligibility = self::evaluateEligibility($user, $now, $hasBlockingOrder, $lastExchangeAt, $config);
            if (! $eligibility['eligible']) {
                return [
                    'ret' => 0,
                    'msg' => I18n::trans(
                        (string) $eligibility['reason_key'],
                        $locale,
                        $eligibility['reason_params']
                    ),
                ];
            }

            $unusedBytes = $eligibility['unused_bytes'];
            $minRemainBytes = $eligibility['min_remain_bytes'];
            $transferBefore = (int) $user->transfer_enable;

            if ($transferBefore < $costBytes || ($unusedBytes - $costBytes) < $minRemainBytes) {
                return [
                    'ret' => 0,
                    'msg' => I18n::trans('user.traffic_exchange_insufficient_traffic', $locale, [
                        'min_remain' => $config['min_remain_gb'],
                    ]),
                ];
            }

            $fromClass = (int) $user->class;
            $fromExpire = $user->class_expire;
            $newExpire = date('Y-m-d H:i:s', $now + $days * 86400);
            $transferAfter = $transferBefore - $costBytes;

            $user->transfer_enable = $transferAfter;
            if ((int) ($user->pending_rollover_traffic ?? 0) > 0 && (int) Config::obtain('class_expire_reset_traffic') < 0) {
                $remainingAfter = max(0, $transferAfter - ((int) $user->u + (int) $user->d));
                $user->pending_rollover_traffic = min((int) $user->pending_rollover_traffic, $remainingAfter);
            }
            $user->class = $targetClass;
            $user->class_expire = $newExpire;
            $user->node_speedlimit = (int) $rate['speed_limit'];
            $user->node_iplimit = (int) $rate['ip_limit'];
            $user->node_group = (int) $rate['node_group'];
            $user->expire_notified = 0;
            $user->save();

            $log = new UserTrafficExchangeLog();
            $log->user_id = $userId;
            $log->target_class = $targetClass;
            $log->days = $days;
            $log->cost_bytes = $costBytes;
            $log->from_class = $fromClass;
            $log->from_expire = ($fromExpire !== '' && $fromExpire !== null && $fromExpire !== '0000-00-00 00:00:00')
                ? $fromExpire
                : null;
            $log->to_expire = $newExpire;
            $log->transfer_before = $transferBefore;
            $log->transfer_after = $transferAfter;
            $log->created_at = $now;
            $log->save();

            return [
                'ret' => 1,
                'msg' => I18n::trans('user.traffic_exchange_success', $locale, [
                    'class' => $targetClass,
                    'days' => $days,
                    'expire' => $newExpire,
                ]),
                'data' => [
                    'class' => $targetClass,
                    'class_expire' => $newExpire,
                    'cost_bytes' => $costBytes,
                    'remaining_traffic' => Tools::autoBytes($transferAfter - ((int) $user->u + (int) $user->d)),
                ],
            ];
        });

        if (($result['ret'] ?? 0) === 1) {
            try {
                NodeTrafficService::invalidateNodeUsersCache();
            } catch (\Throwable) {
                // Ignore cache invalidation errors if Redis is unavailable
            }
        }

        return $result;
    }
}
