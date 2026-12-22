<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Config;
use App\Models\Node;
use App\Models\NodeUserIPv6Allocation;
use App\Models\User;
use InvalidArgumentException;
use Throwable;
use function array_chunk;
use function array_key_exists;
use function array_values;
use function count;
use function ctype_digit;
use function explode;
use function hash_hmac;
use function inet_ntop;
use function inet_pton;
use function intdiv;
use function is_array;
use function is_string;
use function max;
use function pack;
use function strlen;
use function strtolower;
use function strtotime;
use function substr;
use function time;
use function trim;
use function unpack;

final class UserIPv6
{
    public const DEFAULT_ROTATE_COOLDOWN = 60;
    public const DEFAULT_ROTATE_DAILY_LIMIT = 5;
    public const STATUS_UNKNOWN = 0;
    public const STATUS_OK = 1;
    public const STATUS_FALLBACK = -1;

    /**
     * Parse and normalize an IPv6 CIDR prefix (mask < 128).
     *
     * @return array{base: array<int, int>, bits: int, cidr: string}|null
     */
    public static function parsePrefix(string $prefixCidr): ?array
    {
        $trimmed = trim($prefixCidr);
        if ($trimmed === '') {
            return null;
        }

        $parts = explode('/', $trimmed, 2);
        if (count($parts) !== 2) {
            return null;
        }

        [$prefixIp, $bitsStr] = $parts;
        if ($bitsStr === '' || ! ctype_digit($bitsStr)) {
            return null;
        }

        $bits = (int) $bitsStr;
        if ($bits < 0 || $bits >= 128) {
            return null;
        }

        $rawPrefix = self::inetPtonIPv6($prefixIp);
        if ($rawPrefix === null) {
            return null;
        }

        $base = self::maskBytes(array_values(unpack('C16', $rawPrefix)), $bits);
        $cidr = inet_ntop(pack('C16', ...$base)) . '/' . $bits;

        return [
            'base' => $base,
            'bits' => $bits,
            'cidr' => $cidr,
        ];
    }

    public static function normalizePrefix(string $prefixCidr): ?string
    {
        $parsed = self::parsePrefix($prefixCidr);

        return $parsed !== null ? $parsed['cidr'] : null;
    }

    public static function normalizeIp(string $ip): ?string
    {
        $raw = self::inetPtonIPv6($ip);
        if ($raw === null) {
            return null;
        }

        $formatted = inet_ntop($raw);

        return is_string($formatted) ? $formatted : null;
    }

    public static function ipMatchesPrefix(string $ip, string $prefixCidr): bool
    {
        $rawIp = self::inetPtonIPv6($ip);
        $parsed = self::parsePrefix($prefixCidr);
        if ($rawIp === null || $parsed === null) {
            return false;
        }

        $masked = self::maskBytes(array_values(unpack('C16', $rawIp)), $parsed['bits']);

        return $masked === $parsed['base'];
    }

    /**
     * Deterministically derive a user's IPv6 address for (nodeKey, prefix, userId, epoch).
     * Byte-for-byte compatible with NeXT-Server's addressForUser implementation.
     */
    public static function deriveUserIPv6(string $prefixCidr, string $nodeKey, int $userId, int $epoch = 0): string
    {
        $parsed = self::parsePrefix($prefixCidr);
        if ($parsed === null) {
            throw new InvalidArgumentException("Invalid IPv6 prefix: {$prefixCidr}");
        }

        $base = $parsed['base'];
        $bits = $parsed['bits'];
        $effectiveEpoch = max(0, $epoch);

        $msg = $effectiveEpoch === 0 ? (string) $userId : "{$userId}:{$effectiveEpoch}";
        $digest = hash_hmac('sha256', $msg, $nodeKey, true);
        $sum = array_values(unpack('C16', $digest));

        $fullBytes = intdiv($bits, 8);
        $remBits = $bits % 8;
        $out = [];

        for ($i = 0; $i < 16; $i++) {
            if ($i < $fullBytes) {
                $out[$i] = $base[$i];
            } elseif ($i === $fullBytes && $remBits > 0) {
                $hostMask = 0xff >> $remBits;
                $out[$i] = ($base[$i] & (~$hostMask & 0xff)) | ($sum[$i] & $hostMask);
            } else {
                $out[$i] = $sum[$i];
            }
        }

        if ($bits <= 126 && $out === $base) {
            $out[15] ^= 1;
        }

        return (string) inet_ntop(pack('C16', ...$out));
    }

    public static function isUserEligibleForNode(Node $node, User $user): bool
    {
        if ((int) $node->type !== 1 || (int) $user->is_banned === 1) {
            return false;
        }

        $bwLimit = (int) $node->node_bandwidth_limit;
        if ($bwLimit > 0 && (int) $node->node_bandwidth >= $bwLimit) {
            return false;
        }

        if ((int) $user->is_admin === 1) {
            return true;
        }

        if ((int) $user->class < (int) $node->node_class) {
            return false;
        }

        $nodeGroup = (int) $node->node_group;

        return $nodeGroup === 0 || $nodeGroup === (int) $user->node_group;
    }

    /**
     * Fetch user_id => max(ipv6_epoch) for a node (only epochs > 0).
     *
     * @return array<int, int>
     */
    public static function getNodeEpochs(int $nodeId): array
    {
        $rows = NodeUserIPv6Allocation::query()
            ->selectRaw('user_id, MAX(ipv6_epoch) as max_epoch')
            ->where('node_id', $nodeId)
            ->where('ipv6_epoch', '>', 0)
            ->groupBy('user_id')
            ->get();

        $epochs = [];
        foreach ($rows as $row) {
            $epochs[(int) $row->user_id] = (int) $row->max_epoch;
        }

        return $epochs;
    }

    /**
     * Batch-load a user's active allocations and max epochs across all nodes.
     *
     * @return array{active: array<int, NodeUserIPv6Allocation>, epochs: array<int, int>}
     */
    public static function getUserNodesSnapshot(int $userId): array
    {
        $activeRows = NodeUserIPv6Allocation::where('user_id', $userId)
            ->where('active', 1)
            ->orderByDesc('id')
            ->get();

        $active = [];
        foreach ($activeRows as $row) {
            $nid = (int) $row->node_id;
            if (! isset($active[$nid])) {
                $active[$nid] = $row;
            }
        }

        $epochRows = NodeUserIPv6Allocation::query()
            ->selectRaw('node_id, MAX(ipv6_epoch) as max_epoch')
            ->where('user_id', $userId)
            ->where('ipv6_epoch', '>', 0)
            ->groupBy('node_id')
            ->get();

        $epochs = [];
        foreach ($epochRows as $row) {
            $epochs[(int) $row->node_id] = (int) $row->max_epoch;
        }

        return [
            'active' => $active,
            'epochs' => $epochs,
        ];
    }

    /**
     * Count today's user-initiated IPv6 rotations per node.
     *
     * @return array<int, int>
     */
    public static function getUserTodayRotateCounts(int $userId, ?int $now = null): array
    {
        $now ??= time();
        $dayStart = strtotime('today', $now);
        $rows = NodeUserIPv6Allocation::query()
            ->selectRaw('node_id, COUNT(*) as rotate_count')
            ->where('user_id', $userId)
            ->where('rotated_at', '>=', $dayStart !== false ? $dayStart : ($now - 86400))
            ->groupBy('node_id')
            ->get();

        $counts = [];
        foreach ($rows as $row) {
            $counts[(int) $row->node_id] = (int) $row->rotate_count;
        }

        return $counts;
    }

    /**
     * Ensure an active allocation row exists and matches the current derived IPv6.
     */
    public static function syncUserAllocation(
        Node $node,
        int $userId,
        ?int $now = null,
        ?array $snapshot = null
    ): ?NodeUserIPv6Allocation {
        $prefix = self::normalizePrefix((string) ($node->user_ipv6_prefix ?? ''));
        $nodeKey = (string) ($node->password ?? '');
        if ($prefix === null || $nodeKey === '' || $userId <= 0) {
            return null;
        }

        $nodeId = (int) $node->id;
        if ($snapshot !== null) {
            $epoch = (int) ($snapshot['epochs'][$nodeId] ?? 0);
            $activeRow = $snapshot['active'][$nodeId] ?? null;
            $expectedIp = self::deriveUserIPv6($prefix, $nodeKey, $userId, $epoch);
            if (
                $activeRow instanceof NodeUserIPv6Allocation
                && (int) $activeRow->ipv6_epoch === $epoch
                && $activeRow->ip === $expectedIp
            ) {
                return $activeRow;
            }
        }

        $now ??= time();
        $connection = (new NodeUserIPv6Allocation())->getConnection();

        return $connection->transaction(static function () use ($nodeId, $userId, $prefix, $nodeKey, $now): NodeUserIPv6Allocation {
            $epoch = (int) (NodeUserIPv6Allocation::where('node_id', $nodeId)
                ->where('user_id', $userId)
                ->lockForUpdate()
                ->max('ipv6_epoch') ?? 0);
            $expectedIp = self::deriveUserIPv6($prefix, $nodeKey, $userId, $epoch);

            $activeRows = NodeUserIPv6Allocation::where('node_id', $nodeId)
                ->where('user_id', $userId)
                ->where('active', 1)
                ->orderByDesc('id')
                ->lockForUpdate()
                ->get();

            $first = $activeRows->first();
            if (
                $first !== null
                && (int) $first->ipv6_epoch === $epoch
                && $first->ip === $expectedIp
            ) {
                if ($activeRows->count() > 1) {
                    NodeUserIPv6Allocation::where('node_id', $nodeId)
                        ->where('user_id', $userId)
                        ->where('active', 1)
                        ->where('id', '!=', (int) $first->id)
                        ->update(['active' => 0, 'updated_at' => $now]);
                }

                return $first;
            }

            if ($activeRows->isNotEmpty()) {
                NodeUserIPv6Allocation::where('node_id', $nodeId)
                    ->where('user_id', $userId)
                    ->where('active', 1)
                    ->update(['active' => 0, 'updated_at' => $now]);
            }

            return self::insertAllocation($nodeId, $userId, $epoch, $expectedIp, 0, $now);
        });
    }

    public static function ensureUserAllocationsForEnabledNodes(int $userId, ?int $now = null): void
    {
        if ($userId <= 0) {
            return;
        }

        $nodes = Node::whereNotNull('user_ipv6_prefix')
            ->where('user_ipv6_prefix', '!=', '')
            ->get();

        if ($nodes->isEmpty()) {
            return;
        }

        $snapshot = self::getUserNodesSnapshot($userId);
        $now ??= time();

        foreach ($nodes as $node) {
            self::syncUserAllocation($node, $userId, $now, $snapshot);
        }
    }

    /**
     * Batch-sync active allocations for all eligible users of a single enabled node.
     */
    public static function syncNodeAllocations(Node $node, ?int $now = null): int
    {
        $prefix = self::normalizePrefix((string) ($node->user_ipv6_prefix ?? ''));
        $nodeKey = (string) ($node->password ?? '');
        $nodeId = (int) $node->id;
        if ($prefix === null || $nodeKey === '' || $nodeId <= 0) {
            return 0;
        }

        $eligibleIds = NodeTrafficService::queryEligibleUsers($node, ['id'])
            ->pluck('id')
            ->map(static fn ($id): int => (int) $id)
            ->all();

        if ($eligibleIds === []) {
            return 0;
        }

        $now ??= time();
        $connection = (new NodeUserIPv6Allocation())->getConnection();

        return $connection->transaction(
            static fn (): int => self::syncNodeAllocationsInTransaction($nodeId, $prefix, $nodeKey, $eligibleIds, $now)
        );
    }

    /**
     * @param array<int, int> $eligibleIds
     */
    private static function syncNodeAllocationsInTransaction(
        int $nodeId,
        string $prefix,
        string $nodeKey,
        array $eligibleIds,
        int $now
    ): int {
        Node::where('id', $nodeId)->lockForUpdate()->first();
        $epochs = self::getNodeEpochs($nodeId);
        $activeRows = NodeUserIPv6Allocation::where('node_id', $nodeId)
            ->where('active', 1)
            ->orderByDesc('id')
            ->lockForUpdate()
            ->get(['id', 'user_id', 'ipv6_epoch', 'ip']);

        $activeByUser = [];
        $deactivateIds = [];
        foreach ($activeRows as $row) {
            $uid = (int) $row->user_id;
            if (isset($activeByUser[$uid])) {
                $deactivateIds[] = (int) $row->id;
            } else {
                $activeByUser[$uid] = $row;
            }
        }

        $toInsert = [];
        foreach ($eligibleIds as $uid) {
            $epoch = (int) ($epochs[$uid] ?? 0);
            $expectedIp = self::deriveUserIPv6($prefix, $nodeKey, $uid, $epoch);
            $current = $activeByUser[$uid] ?? null;

            if ($current !== null && (int) $current->ipv6_epoch === $epoch && $current->ip === $expectedIp) {
                continue;
            }

            if ($current !== null) {
                $deactivateIds[] = (int) $current->id;
            }

            $toInsert[] = [
                'node_id' => $nodeId,
                'user_id' => $uid,
                'ipv6_epoch' => $epoch,
                'ip' => $expectedIp,
                'active' => 1,
                'rotated_at' => 0,
                'created_at' => $now,
                'updated_at' => $now,
            ];
        }

        foreach (array_chunk($deactivateIds, 500) as $chunk) {
            NodeUserIPv6Allocation::whereIn('id', $chunk)->update([
                'active' => 0,
                'updated_at' => $now,
            ]);
        }

        foreach (array_chunk($toInsert, 500) as $chunk) {
            NodeUserIPv6Allocation::insert($chunk);
        }

        return count($toInsert);
    }

    public static function syncAllEnabledNodes(?int $now = null): int
    {
        $nodes = Node::where('type', 1)
            ->whereNotNull('user_ipv6_prefix')
            ->where('user_ipv6_prefix', '!=', '')
            ->get();

        $now ??= time();
        $inserted = 0;

        foreach ($nodes as $node) {
            $inserted += self::syncNodeAllocations($node, $now);
        }

        return $inserted;
    }

    public static function syncEnabledNodesMissingActiveAllocations(?int $now = null): int
    {
        $nodes = Node::where('type', 1)
            ->whereNotNull('user_ipv6_prefix')
            ->where('user_ipv6_prefix', '!=', '')
            ->get();

        if ($nodes->isEmpty()) {
            return 0;
        }

        $activeNodeIds = NodeUserIPv6Allocation::query()
            ->where('active', 1)
            ->distinct()
            ->pluck('node_id')
            ->map(static fn ($id): int => (int) $id)
            ->all();

        $activeSet = [];
        foreach ($activeNodeIds as $nid) {
            $activeSet[$nid] = true;
        }

        $now ??= time();
        $inserted = 0;

        foreach ($nodes as $node) {
            if (! isset($activeSet[(int) $node->id])) {
                $inserted += self::syncNodeAllocations($node, $now);
            }
        }

        return $inserted;
    }

    /**
     * Rotate a user's dedicated IPv6 address on a single node.
     *
     * @return array{ok: bool, code: string, ip: string, epoch: int, retry_after: int, limit: int, today_used: int}
     */
    public static function rotateUserIp(Node $node, User $user, ?int $now = null): array
    {
        $prefix = self::normalizePrefix((string) ($node->user_ipv6_prefix ?? ''));
        $nodeKey = (string) ($node->password ?? '');
        if ($prefix === null || $nodeKey === '' || ! self::isUserEligibleForNode($node, $user)) {
            return self::rotateResult(false, 'unavailable');
        }

        $now ??= time();
        $nodeId = (int) $node->id;
        $userId = (int) $user->id;
        $cooldown = self::getCooldownSeconds();
        $dailyLimit = self::getDailyLimit();

        $lockKey = 'lock:user_ipv6_rotate:' . $nodeId . ':' . $userId;
        if (! self::acquireLock($lockKey, 5)) {
            return self::rotateResult(false, 'cooldown', '', 0, max(1, $cooldown));
        }

        try {
            $connection = (new NodeUserIPv6Allocation())->getConnection();
            $result = $connection->transaction(
                static function () use ($nodeId, $userId, $prefix, $nodeKey, $now, $cooldown, $dailyLimit): array {
                    Node::where('id', $nodeId)->lockForUpdate()->first();
                    $limitFailure = self::checkRotationRateLimit($nodeId, $userId, $now, $cooldown, $dailyLimit);
                    if ($limitFailure !== null) {
                        return $limitFailure;
                    }

                    $currentEpoch = (int) (NodeUserIPv6Allocation::where('node_id', $nodeId)
                        ->where('user_id', $userId)
                        ->lockForUpdate()
                        ->max('ipv6_epoch') ?? 0);
                    $newEpoch = $currentEpoch + 1;
                    $newIp = self::deriveUserIPv6($prefix, $nodeKey, $userId, $newEpoch);

                    NodeUserIPv6Allocation::where('node_id', $nodeId)
                        ->where('user_id', $userId)
                        ->where('active', 1)
                        ->update(['active' => 0, 'updated_at' => $now]);

                    self::insertAllocation($nodeId, $userId, $newEpoch, $newIp, $now, $now);

                    $dayStart = strtotime('today', $now);
                    $todayUsed = NodeUserIPv6Allocation::where('node_id', $nodeId)
                        ->where('user_id', $userId)
                        ->where('rotated_at', '>=', $dayStart !== false ? $dayStart : ($now - 86400))
                        ->count();

                    return self::rotateResult(true, 'ok', $newIp, $newEpoch, 0, $dailyLimit, $todayUsed);
                }
            );
        } finally {
            self::releaseLock($lockKey);
        }

        if ($result['ok']) {
            NodeTrafficService::invalidateNodeIpv6UsersCache($nodeId);
        }

        return $result;
    }

    public static function deactivateNodeAllocations(int $nodeId, ?int $now = null): int
    {
        if ($nodeId <= 0) {
            return 0;
        }

        return NodeUserIPv6Allocation::where('node_id', $nodeId)
            ->where('active', 1)
            ->update([
                'active' => 0,
                'updated_at' => $now ?? time(),
            ]);
    }

    /**
     * Reverse-lookup an IPv6 address against recorded allocations first, then live-derive fallback.
     *
     * @return array{
     *     valid: bool,
     *     ip: string,
     *     db_matches: array<int, array<string, int|string>>,
     *     derived_matches: array<int, array<string, int|string>>
     * }
     */
    public static function reverseLookupIp(string $rawIp): array
    {
        $normalizedIp = self::normalizeIp($rawIp);
        if ($normalizedIp === null) {
            return [
                'valid' => false,
                'ip' => '',
                'db_matches' => [],
                'derived_matches' => [],
            ];
        }

        $dbMatches = self::findRecordedIpMatches($normalizedIp);
        if ($dbMatches !== []) {
            return [
                'valid' => true,
                'ip' => $normalizedIp,
                'db_matches' => $dbMatches,
                'derived_matches' => [],
            ];
        }

        return [
            'valid' => true,
            'ip' => $normalizedIp,
            'db_matches' => [],
            'derived_matches' => self::findDerivedIpMatches($normalizedIp),
        ];
    }

    private static function inetPtonIPv6(string $ip): ?string
    {
        $trimmed = trim($ip);
        if ($trimmed === '') {
            return null;
        }

        $raw = @inet_pton($trimmed);
        if (! is_string($raw) || strlen($raw) !== 16) {
            return null;
        }

        // Reject IPv4-mapped IPv6 addresses (::ffff:0:0/96) to match netip.Addr.Is4In6().
        if (substr($raw, 0, 12) === "\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\xff\xff") {
            return null;
        }

        return $raw;
    }

    /**
     * @param array<int, int> $bytes
     *
     * @return array<int, int>
     */
    private static function maskBytes(array $bytes, int $bits): array
    {
        $fullBytes = intdiv($bits, 8);
        $remBits = $bits % 8;

        for ($i = $fullBytes; $i < 16; $i++) {
            if ($i === $fullBytes && $remBits > 0) {
                $keepMask = (0xff << (8 - $remBits)) & 0xff;
                $bytes[$i] &= $keepMask;
            } else {
                $bytes[$i] = 0;
            }
        }

        return $bytes;
    }

    private static function insertAllocation(
        int $nodeId,
        int $userId,
        int $epoch,
        string $ip,
        int $rotatedAt,
        int $now
    ): NodeUserIPv6Allocation {
        $row = new NodeUserIPv6Allocation();
        $row->node_id = $nodeId;
        $row->user_id = $userId;
        $row->ipv6_epoch = $epoch;
        $row->ip = $ip;
        $row->active = 1;
        $row->rotated_at = $rotatedAt;
        $row->created_at = $now;
        $row->updated_at = $now;
        $row->save();

        return $row;
    }

    private static function checkRotationRateLimit(
        int $nodeId,
        int $userId,
        int $now,
        int $cooldown,
        int $dailyLimit
    ): ?array {
        if ($cooldown > 0) {
            $lastRotatedAt = (int) (NodeUserIPv6Allocation::where('node_id', $nodeId)
                ->where('user_id', $userId)
                ->where('rotated_at', '>', 0)
                ->lockForUpdate()
                ->max('rotated_at') ?? 0);

            if ($lastRotatedAt > 0 && ($now - $lastRotatedAt) < $cooldown) {
                return self::rotateResult(false, 'cooldown', '', 0, $cooldown - ($now - $lastRotatedAt));
            }
        }

        if ($dailyLimit > 0) {
            $dayStart = strtotime('today', $now);
            $todayCount = NodeUserIPv6Allocation::where('node_id', $nodeId)
                ->where('user_id', $userId)
                ->where('rotated_at', '>=', $dayStart !== false ? $dayStart : ($now - 86400))
                ->lockForUpdate()
                ->count();

            if ($todayCount >= $dailyLimit) {
                return self::rotateResult(false, 'daily_limit', '', 0, 0, $dailyLimit);
            }
        }

        return null;
    }

    /**
     * @return array{ok: bool, code: string, ip: string, epoch: int, retry_after: int, limit: int, today_used: int}
     */
    private static function rotateResult(
        bool $ok,
        string $code,
        string $ip = '',
        int $epoch = 0,
        int $retryAfter = 0,
        int $limit = 0,
        int $todayUsed = 0
    ): array {
        return [
            'ok' => $ok,
            'code' => $code,
            'ip' => $ip,
            'epoch' => $epoch,
            'retry_after' => $retryAfter,
            'limit' => $limit,
            'today_used' => $todayUsed,
        ];
    }

    public static function getCooldownSeconds(): int
    {
        try {
            $val = Config::obtain('user_ipv6_rotate_cooldown');
            if ($val !== '') {
                return max(0, (int) $val);
            }
        } catch (Throwable) {
            // Fall back to default when config table is unavailable.
        }

        return self::DEFAULT_ROTATE_COOLDOWN;
    }

    public static function getDailyLimit(): int
    {
        try {
            $val = Config::obtain('user_ipv6_rotate_daily_limit');
            if ($val !== '') {
                return max(0, (int) $val);
            }
        } catch (Throwable) {
            // Fall back to default when config table is unavailable.
        }

        return self::DEFAULT_ROTATE_DAILY_LIMIT;
    }

    public static function statusCacheKey(int $nodeId): string
    {
        return 'node_user_ipv6_status_' . $nodeId;
    }

    public static function clearStatusCache(int $nodeId): void
    {
        Cache::forget(self::statusCacheKey($nodeId));
    }

    /**
     * Build DB update fields for node user_ipv6_prefix and user_ipv6_status from a heartbeat payload.
     *
     * @return array{update: array<string, int|string|null>, prefix_changed: bool, status_changed: bool}
     */
    public static function buildHeartbeatUpdate(Node $node, mixed $body, ?int $now = null): array
    {
        $update = [];
        $currentPrefix = ($node->user_ipv6_prefix ?? '') !== '' ? (string) $node->user_ipv6_prefix : null;
        $hasPrefixKey = is_array($body) && array_key_exists('user_ipv6_prefix', $body);
        $prefixChanged = false;

        if ($hasPrefixKey) {
            $rawPrefix = $body['user_ipv6_prefix'] === null ? '' : trim((string) $body['user_ipv6_prefix']);
            if ($rawPrefix === '') {
                if ($currentPrefix !== null) {
                    $update['user_ipv6_prefix'] = null;
                    $prefixChanged = true;
                }
            } else {
                $normalizedPrefix = self::normalizePrefix($rawPrefix);
                if ($normalizedPrefix !== null && $normalizedPrefix !== $currentPrefix) {
                    $update['user_ipv6_prefix'] = $normalizedPrefix;
                    $prefixChanged = true;
                }
            }
        }

        $effectivePrefix = array_key_exists('user_ipv6_prefix', $update)
            ? $update['user_ipv6_prefix']
            : $currentPrefix;

        return self::appendStatusHeartbeatUpdate($node, $body, $effectivePrefix, $update, $prefixChanged, $now ?? time());
    }

    /**
     * @param array<string, int|string|null> $update
     *
     * @return array{update: array<string, int|string|null>, prefix_changed: bool, status_changed: bool}
     */
    private static function appendStatusHeartbeatUpdate(
        Node $node,
        mixed $body,
        ?string $effectivePrefix,
        array $update,
        bool $prefixChanged,
        int $now
    ): array {
        $currentStatus = (int) ($node->user_ipv6_status ?? self::STATUS_UNKNOWN);
        $hasStatusKey = is_array($body) && array_key_exists('user_ipv6_status', $body);
        $rawStatus = $hasStatusKey && $body['user_ipv6_status'] !== null
            ? strtolower(trim((string) $body['user_ipv6_status']))
            : '';
        $mappedStatus = match ($rawStatus) {
            'ok' => self::STATUS_OK,
            'fallback' => self::STATUS_FALLBACK,
            default => null,
        };
        $statusChanged = false;

        if ($effectivePrefix === null) {
            if ($currentStatus !== self::STATUS_UNKNOWN || (int) ($node->user_ipv6_status_updated_at ?? 0) !== 0) {
                $update['user_ipv6_status'] = self::STATUS_UNKNOWN;
                $update['user_ipv6_status_updated_at'] = 0;
                $statusChanged = true;
            }
        } elseif ($hasStatusKey) {
            if ($mappedStatus !== null) {
                if ($mappedStatus !== $currentStatus) {
                    $update['user_ipv6_status'] = $mappedStatus;
                    $update['user_ipv6_status_updated_at'] = $now;
                    $statusChanged = true;
                }
            } elseif ($rawStatus === '' && $currentStatus !== self::STATUS_UNKNOWN) {
                $update['user_ipv6_status'] = self::STATUS_UNKNOWN;
                $update['user_ipv6_status_updated_at'] = 0;
                $statusChanged = true;
            }
        }

        return [
            'update' => $update,
            'prefix_changed' => $prefixChanged,
            'status_changed' => $statusChanged,
        ];
    }

    /**
     * Send admin notifications driven by an authoritative DB status transition.
     */
    public static function notifyStatusTransition(Node $node, int $previousStatus, int $newStatus): void
    {
        if ($previousStatus === $newStatus) {
            return;
        }

        if ($newStatus === self::STATUS_OK) {
            Cache::set(self::statusCacheKey((int) $node->id), 'ok', 86400);
        } elseif ($newStatus === self::STATUS_FALLBACK) {
            Cache::set(self::statusCacheKey((int) $node->id), 'fallback', 86400);
        } else {
            self::clearStatusCache((int) $node->id);
        }

        if ($newStatus === self::STATUS_FALLBACK) {
            self::sendStatusNotification($node, true);
        } elseif ($newStatus === self::STATUS_OK && $previousStatus === self::STATUS_FALLBACK) {
            self::sendStatusNotification($node, false);
        }
    }

    public static function syncStatusFromHeartbeat(Node $node, mixed $body): void
    {
        if (($node->user_ipv6_prefix ?? '') === '') {
            self::clearStatusCache((int) $node->id);
            return;
        }
        if (! is_array($body) || ! isset($body['user_ipv6_status'])) {
            return;
        }

        self::handleStatusHeartbeat($node, strtolower(trim((string) $body['user_ipv6_status'])));
    }

    /**
     * Track node user_ipv6_status transitions in cache and notify admins once per transition.
     */
    public static function handleStatusHeartbeat(Node $node, string $status): void
    {
        if ($status !== 'ok' && $status !== 'fallback') {
            return;
        }
        if (Cache::client() === null) {
            return;
        }

        $key = self::statusCacheKey((int) $node->id);
        $previous = Cache::get($key);
        Cache::set($key, $status, 86400);

        if ($status === 'fallback' && $previous !== 'fallback') {
            self::sendStatusNotification($node, true);
        } elseif ($status === 'ok' && $previous === 'fallback') {
            self::sendStatusNotification($node, false);
        }
    }

    private static function sendStatusNotification(Node $node, bool $isFallback): void
    {
        $appName = (string) ($_ENV['appName'] ?? 'NeXT-Panel');
        $title = $appName . ($isFallback ? '-系统警告' : '-系统提示');
        $message = $isFallback
            ? '管理员你好，系统发现节点 ' . $node->name . ' 的独立 IPv6 出站异常，已自动回退到主 IP，请你及时检查。'
            : '管理员你好，节点 ' . $node->name . ' 的独立 IPv6 出站已恢复正常。';

        try {
            Notification::notifyAdmin($title, $message);
        } catch (Throwable) {
            // Do not fail heartbeat when notification delivery errors.
        }
    }

    private static function acquireLock(string $key, int $ttl): bool
    {
        try {
            $client = Cache::client();
            if ($client === null) {
                return true;
            }

            return (bool) $client->set($key, '1', ['nx', 'ex' => $ttl]);
        } catch (Throwable) {
            return true;
        }
    }

    private static function releaseLock(string $key): void
    {
        Cache::forget($key);
    }

    /**
     * @return array<int, array<string, int|string>>
     */
    private static function findRecordedIpMatches(string $normalizedIp): array
    {
        $records = NodeUserIPv6Allocation::where('ip', $normalizedIp)
            ->orderByDesc('active')
            ->orderByDesc('id')
            ->get();

        if ($records->isEmpty()) {
            return [];
        }

        $nodeIds = $records->pluck('node_id')->unique()->values();
        $userIds = $records->pluck('user_id')->unique()->values();
        $nodes = $nodeIds->isNotEmpty() ? Node::whereIn('id', $nodeIds)->pluck('name', 'id')->all() : [];
        $users = $userIds->isNotEmpty()
            ? User::whereIn('id', $userIds)->get(['id', 'user_name', 'email'])->keyBy('id')
            : null;

        $matches = [];
        foreach ($records as $record) {
            $uid = (int) $record->user_id;
            $nid = (int) $record->node_id;
            $user = $users?->get($uid);
            $matches[] = [
                'id' => (int) $record->id,
                'node_id' => $nid,
                'node_name' => (string) ($nodes[$nid] ?? '已删除节点'),
                'user_id' => $uid,
                'user_name' => $user !== null ? (string) $user->user_name : '已注销',
                'user_email' => $user !== null ? (string) $user->email : '',
                'ipv6_epoch' => (int) $record->ipv6_epoch,
                'ip' => (string) $record->ip,
                'active' => (int) $record->active,
                'rotated_at' => (int) $record->rotated_at,
                'created_at' => (int) $record->created_at,
            ];
        }

        return $matches;
    }

    /**
     * @return array<int, array<string, int|string>>
     */
    private static function findDerivedIpMatches(string $normalizedIp): array
    {
        $nodes = Node::whereNotNull('user_ipv6_prefix')
            ->where('user_ipv6_prefix', '!=', '')
            ->get(['id', 'name', 'password', 'user_ipv6_prefix']);

        $candidateNodes = [];
        foreach ($nodes as $node) {
            $prefix = (string) ($node->user_ipv6_prefix ?? '');
            $key = (string) ($node->password ?? '');
            if ($key !== '' && self::ipMatchesPrefix($normalizedIp, $prefix)) {
                $candidateNodes[] = $node;
            }
        }

        if ($candidateNodes === []) {
            return [];
        }

        $nodeEpochs = [];
        foreach ($candidateNodes as $node) {
            $nodeEpochs[(int) $node->id] = self::getNodeEpochs((int) $node->id);
        }

        $matches = [];
        User::query()
            ->select(['id', 'user_name', 'email'])
            ->chunkById(1000, static function ($users) use ($candidateNodes, $nodeEpochs, $normalizedIp, &$matches): void {
                foreach ($users as $user) {
                    $uid = (int) $user->id;
                    foreach ($candidateNodes as $node) {
                        $nid = (int) $node->id;
                        $epoch = (int) ($nodeEpochs[$nid][$uid] ?? 0);
                        $derived = self::deriveUserIPv6(
                            (string) $node->user_ipv6_prefix,
                            (string) $node->password,
                            $uid,
                            $epoch
                        );
                        if ($derived === $normalizedIp) {
                            $matches[] = [
                                'node_id' => $nid,
                                'node_name' => (string) $node->name,
                                'user_id' => $uid,
                                'user_name' => (string) $user->user_name,
                                'user_email' => (string) $user->email,
                                'ipv6_epoch' => $epoch,
                                'ip' => $derived,
                            ];
                        }
                    }
                }
            });

        return $matches;
    }
}
