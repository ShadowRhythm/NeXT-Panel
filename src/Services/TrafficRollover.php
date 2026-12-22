<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Config;
use App\Models\Order;
use App\Models\User;
use App\Models\UserTrafficRolloverLog;
use function max;
use function min;
use function round;
use function time;

final class TrafficRollover
{
    public const BYTES_PER_GB = 1073741824;

    /**
     * @return array{enabled: bool, rate: float, max_gb: int, grace_days: int}
     */
    public static function getConfig(): array
    {
        $enabled = (bool) Config::obtain('enable_traffic_rollover');
        $rate = max(0.0, min(1.0, (float) Config::obtain('traffic_rollover_rate')));
        $maxGb = max(0, (int) Config::obtain('traffic_rollover_max_gb'));
        $graceDays = (int) Config::obtain('traffic_rollover_grace_days');
        if ($graceDays < -1) {
            $graceDays = -1;
        }

        return [
            'enabled' => $enabled,
            'rate' => $rate,
            'max_gb' => $maxGb,
            'grace_days' => $graceDays,
        ];
    }

    /**
     * Remaining rolled-over traffic bytes in the current package.
     * Rolled-over traffic is consumed first as (u + d) grows from 0.
     */
    public static function calculateUnusedRolloverBytes(int $transferEnable, int $usedBytes, int $rolloverTraffic): int
    {
        $totalUnused = max(0, $transferEnable - $usedBytes);
        $rolloverUnused = max(0, $rolloverTraffic - $usedBytes);

        return min($totalUnused, $rolloverUnused);
    }

    /**
     * Breakdown of non-package traffic (e.g. check-in/gift rewards) for an active TABP user.
     * Consumed after prior rolled-over traffic and before paid package/bandwidth base.
     *
     * @return array{total: int, used: int, remaining: int, used_percent: float}
     */
    public static function calculateGiftTrafficBreakdown(
        int $transferEnable,
        int $usedBytes,
        int $rolloverTraffic,
        int $rolloverBaseTraffic
    ): array {
        if ($rolloverBaseTraffic <= 0) {
            return ['total' => 0, 'used' => 0, 'remaining' => 0, 'used_percent' => 0.0];
        }

        $safeRollover = max(0, $rolloverTraffic);
        $total = max(0, $transferEnable - $safeRollover - $rolloverBaseTraffic);
        if ($total === 0) {
            return ['total' => 0, 'used' => 0, 'remaining' => 0, 'used_percent' => 0.0];
        }

        $usedBeyondRollover = max(0, $usedBytes - $safeRollover);
        $used = min($total, $usedBeyondRollover);
        $remaining = max(0, $total - $used);
        $usedPercent = min(100.0, round($used / $total * 100, 1));

        return [
            'total' => $total,
            'used' => $used,
            'remaining' => $remaining,
            'used_percent' => $usedPercent,
        ];
    }

    /**
     * Remaining paid-package traffic bytes eligible to roll over next.
     * Consumption order: prior rollover -> non-package traffic (e.g. check-in rewards) -> paid package/bandwidth base.
     */
    public static function calculateEligibleOwnBytes(
        int $transferEnable,
        int $usedBytes,
        int $rolloverTraffic,
        int $rolloverBaseTraffic
    ): int {
        if ($rolloverBaseTraffic <= 0) {
            return 0;
        }

        $totalUnused = max(0, $transferEnable - $usedBytes);
        $unusedRollover = self::calculateUnusedRolloverBytes($transferEnable, $usedBytes, $rolloverTraffic);
        $ownUnused = max(0, $totalUnused - $unusedRollover);

        return min($ownUnused, $rolloverBaseTraffic);
    }

    /**
     * Compute rolled-over bytes granted to the next package.
     */
    public static function calculateRolloverGrant(int $eligibleBytes, float $rate, int $maxGb): int
    {
        if ($eligibleBytes <= 0 || $rate <= 0.0) {
            return 0;
        }

        $grant = (int) round($eligibleBytes * $rate);
        if ($maxGb > 0) {
            $grant = min($grant, $maxGb * self::BYTES_PER_GB);
        }

        return max(0, $grant);
    }

    /**
     * Check whether pending rollover snapshot is still within the configured grace period.
     */
    public static function isPendingRolloverValid(int $pendingBytes, int $pendingExpireAt, int $graceDays, int $now): bool
    {
        if ($pendingBytes <= 0) {
            return false;
        }

        if ($graceDays === 0) {
            // 0 = seamless only; allow brief same-cron transition window if set
            return $pendingExpireAt > 0 && $pendingExpireAt >= $now;
        }

        if ($graceDays === -1) {
            return true;
        }

        if ($pendingExpireAt === 0) {
            return true;
        }

        return $pendingExpireAt >= $now;
    }

    /**
     * Strip any unused rolled-over traffic when a package expires without immediate replacement.
     */
    public static function stripUnusedRollover(User $user): void
    {
        $rolloverTraffic = (int) ($user->rollover_traffic ?? 0);
        if ($rolloverTraffic <= 0) {
            if ((int) ($user->rollover_traffic ?? 0) !== 0) {
                $user->rollover_traffic = 0;
            }
            return;
        }

        $usedBytes = (int) $user->u + (int) $user->d;
        $unusedRollover = self::calculateUnusedRolloverBytes((int) $user->transfer_enable, $usedBytes, $rolloverTraffic);
        if ($unusedRollover > 0) {
            $user->transfer_enable = max($usedBytes, (int) $user->transfer_enable - $unusedRollover);
        }

        $user->rollover_traffic = 0;
    }

    /**
     * Snapshot eligible remaining traffic when an active TABP order expires,
     * and remove any unused prior rollover traffic from transfer_enable.
     */
    public static function snapshotOnTabpExpire(User $user, int $now, bool $isSeamlessTransition = false): void
    {
        $config = self::getConfig();
        $usedBytes = (int) $user->u + (int) $user->d;
        $eligibleBytes = self::calculateEligibleOwnBytes(
            (int) $user->transfer_enable,
            $usedBytes,
            (int) ($user->rollover_traffic ?? 0),
            (int) ($user->rollover_base_traffic ?? 0)
        );

        self::stripUnusedRollover($user);
        $user->rollover_base_traffic = 0;

        if (! $config['enabled'] || $config['rate'] <= 0.0 || $eligibleBytes <= 0) {
            $user->pending_rollover_traffic = 0;
            $user->pending_rollover_expire_at = 0;
            return;
        }

        $user->pending_rollover_traffic = $eligibleBytes;
        if ($config['grace_days'] === -1) {
            $user->pending_rollover_expire_at = 0;
        } elseif ($config['grace_days'] === 0) {
            // Brief window so processTabpOrderActivation loop 2 can still consume it seamlessly
            $user->pending_rollover_expire_at = $isSeamlessTransition ? ($now + 300) : 0;
            if (! $isSeamlessTransition) {
                $user->pending_rollover_traffic = 0;
            }
        } else {
            $user->pending_rollover_expire_at = $now + $config['grace_days'] * 86400;
        }
    }

    /**
     * Resolve and consume rollover traffic when a new TABP order activates.
     * Must be called inside the activation DB transaction with the user row locked,
     * BEFORE $user->u, $user->d, and $user->transfer_enable are reset.
     */
    public static function consumeForNewTabp(
        User $user,
        Order $newOrder,
        ?Order $supersedingActiveOrder,
        bool $isUpgrade,
        int $now
    ): int {
        if ($isUpgrade) {
            $user->rollover_traffic = 0;
            $user->rollover_base_traffic = 0;
            $user->pending_rollover_traffic = 0;
            $user->pending_rollover_expire_at = 0;
            return 0;
        }

        $config = self::getConfig();
        if (! $config['enabled'] || $config['rate'] <= 0.0) {
            $user->rollover_traffic = 0;
            $user->rollover_base_traffic = 0;
            $user->pending_rollover_traffic = 0;
            $user->pending_rollover_expire_at = 0;
            return 0;
        }

        $eligibleBytes = 0;
        $fromOrderId = 0;

        if ($supersedingActiveOrder !== null) {
            // Direct seamless transition where previous TABP order is still marked activated
            $usedBytes = (int) $user->u + (int) $user->d;
            $eligibleBytes = self::calculateEligibleOwnBytes(
                (int) $user->transfer_enable,
                $usedBytes,
                (int) ($user->rollover_traffic ?? 0),
                (int) ($user->rollover_base_traffic ?? 0)
            );
            $fromOrderId = (int) $supersedingActiveOrder->id;
        } else {
            $pendingBytes = (int) ($user->pending_rollover_traffic ?? 0);
            $pendingExpireAt = (int) ($user->pending_rollover_expire_at ?? 0);

            if (self::isPendingRolloverValid($pendingBytes, $pendingExpireAt, $config['grace_days'], $now)) {
                $eligibleBytes = $pendingBytes;

                // When class_expire_reset_traffic < 0, clamp by current unused traffic to prevent double-spend
                // (e.g. if user consumed free traffic or exchanged traffic for level during the gap).
                if ((int) Config::obtain('class_expire_reset_traffic') < 0) {
                    $currentUnused = max(0, (int) $user->transfer_enable - ((int) $user->u + (int) $user->d));
                    $eligibleBytes = min($eligibleBytes, $currentUnused);
                }

                $lastExpiredOrder = Order::where('user_id', (int) $user->id)
                    ->where('product_type', 'tabp')
                    ->where('status', 'expired')
                    ->where('id', '!=', (int) $newOrder->id)
                    ->orderBy('id', 'desc')
                    ->first(['id']);
                $fromOrderId = $lastExpiredOrder !== null ? (int) $lastExpiredOrder->id : 0;
            }
        }

        $grantBytes = self::calculateRolloverGrant($eligibleBytes, $config['rate'], $config['max_gb']);

        $user->rollover_traffic = $grantBytes;
        $user->pending_rollover_traffic = 0;
        $user->pending_rollover_expire_at = 0;

        if ($grantBytes > 0) {
            $log = new UserTrafficRolloverLog();
            $log->user_id = (int) $user->id;
            $log->from_order_id = $fromOrderId;
            $log->to_order_id = (int) $newOrder->id;
            $log->eligible_bytes = $eligibleBytes;
            $log->rate = $config['rate'];
            $log->rollover_bytes = $grantBytes;
            $log->created_at = $now;
            $log->save();
        }

        return $grantBytes;
    }

    /**
     * Compute how many bytes are currently eligible for the next TABP rollover (for UI display).
     */
    public static function getPreviewEligibleBytes(User $user, bool $hasActiveTabp, int $now): int
    {
        $config = self::getConfig();
        if (! $config['enabled'] || $config['rate'] <= 0.0) {
            return 0;
        }

        if ($hasActiveTabp) {
            return self::calculateEligibleOwnBytes(
                (int) $user->transfer_enable,
                (int) $user->u + (int) $user->d,
                (int) ($user->rollover_traffic ?? 0),
                (int) ($user->rollover_base_traffic ?? 0)
            );
        }

        $pendingBytes = (int) ($user->pending_rollover_traffic ?? 0);
        $pendingExpireAt = (int) ($user->pending_rollover_expire_at ?? 0);

        if (! self::isPendingRolloverValid($pendingBytes, $pendingExpireAt, $config['grace_days'], $now)) {
            return 0;
        }

        if ((int) Config::obtain('class_expire_reset_traffic') < 0) {
            $currentUnused = max(0, (int) $user->transfer_enable - ((int) $user->u + (int) $user->d));
            return min($pendingBytes, $currentUnused);
        }

        return $pendingBytes;
    }
}
