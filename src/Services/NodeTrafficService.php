<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Config;
use App\Models\HourlyUsage;
use App\Models\Node;
use App\Models\User;
use App\Utils\Tools;
use Illuminate\Database\ConnectionInterface;
use Illuminate\Database\QueryException;
use Psr\Http\Message\RequestInterface;
use Psr\Http\Message\ResponseInterface;
use function date;
use function hash;
use function is_array;
use function json_decode;
use function json_encode;
use function round;
use function str_contains;
use function strlen;
use function strtolower;
use function time;

final class NodeTrafficService
{
    public const NODE_USERS_CACHE_TTL = 10;
    private const NODE_USERS_VERSION_KEY = 'next:node_users:ver2';
    private const NODE_IPV6_VERSION_PREFIX = 'next:node_ipv6_ver2:';

    public static function resolveNodeRate(Node $node): float|int
    {
        if (! $node->is_dynamic_rate) {
            return $node->traffic_rate;
        }

        $dynamicRateConfig = json_decode((string) $node->dynamic_rate_config);
        $dynamicRateType = match ($node->dynamic_rate_type) {
            1 => 'linear',
            default => 'logistic',
        };

        return DynamicRate::getRateByTime(
            (float) ($dynamicRateConfig?->max_rate ?? 1),
            (int) ($dynamicRateConfig?->max_rate_time ?? 0),
            (float) ($dynamicRateConfig?->min_rate ?? 1),
            (int) ($dynamicRateConfig?->min_rate_time ?? 0),
            (int) date('H'),
            $dynamicRateType
        );
    }

    /**
     * Claim a (node_id, endpoint, report_id) tuple for idempotent ServerAPI ingestion.
     *
     * Returns true when the caller should process the report, false when it is a duplicate.
     * Gracefully returns true if the server_report_dedup table has not been migrated yet (SQLSTATE 42S02).
     */
    public static function claimReportId(
        ConnectionInterface $connection,
        int $nodeId,
        string $endpoint,
        ?string $reportId,
        int $now
    ): bool {
        if ($reportId === null || $reportId === '' || strlen($reportId) > 64 || $nodeId <= 0) {
            return true;
        }

        $driver = strtolower((string) $connection->getDriverName());
        $sql = $driver === 'sqlite'
            ? 'INSERT OR IGNORE INTO server_report_dedup (node_id, endpoint, report_id, created_at) VALUES (?, ?, ?, ?)'
            : 'INSERT IGNORE INTO server_report_dedup (node_id, endpoint, report_id, created_at) VALUES (?, ?, ?, ?)';

        try {
            $affected = $connection->affectingStatement($sql, [$nodeId, $endpoint, $reportId, $now]);
            return $affected > 0;
        } catch (QueryException $e) {
            $sqlState = (string) ($e->errorInfo[0] ?? $e->getCode());
            $driverCode = (int) ($e->errorInfo[1] ?? 0);
            $message = strtolower($e->getMessage());

            // Table not migrated yet: fall back gracefully without breaking ingestion.
            if ($sqlState === '42S02' || $driverCode === 1146 || ($driver === 'sqlite' && str_contains($message, 'no such table'))) {
                return true;
            }

            // Duplicate key constraint violation.
            if ($sqlState === '23000' || $driverCode === 1062 || $driverCode === 19) {
                return false;
            }

            throw $e;
        }
    }

    /**
     * Aggregate and persist node-reported user traffic, hourly usage, and node bandwidth inside one DB transaction.
     *
     * @param array<int, object|null> $logs
     */
    public static function recordNodeTraffic(
        Node $node,
        array $logs,
        ?callable $nodeUpdater = null,
        ?int $now = null,
        ?string $reportId = null,
        string $endpoint = 'traffic'
    ): int {
        $rate = self::resolveNodeRate($node);
        $now ??= time();
        $isTrafficLog = (bool) Config::obtain('traffic_log');

        $userDeltas = [];
        $hourlyUsages = [];
        $hourlyBilledUsages = [];
        $sum = 0;

        foreach ($logs as $log) {
            $u = $log?->u ?? 0;
            $d = $log?->d ?? 0;
            $userId = (int) ($log?->user_id ?? 0);
            $bytes = (int) ($u + $d);

            if ($userId > 0 && $bytes > 0) {
                $billedU = $u * $rate;
                $billedD = $d * $rate;
                $billedBytes = (int) round($billedU + $billedD);

                if (! isset($userDeltas[$userId])) {
                    $userDeltas[$userId] = [
                        'billed_u' => 0,
                        'billed_d' => 0,
                        'raw' => 0,
                    ];
                }

                $userDeltas[$userId]['billed_u'] += $billedU;
                $userDeltas[$userId]['billed_d'] += $billedD;
                $userDeltas[$userId]['raw'] += $bytes;

                if ($isTrafficLog) {
                    $hourlyUsages[$userId] = ($hourlyUsages[$userId] ?? 0) + $bytes;
                    $hourlyBilledUsages[$userId] = ($hourlyBilledUsages[$userId] ?? 0) + $billedBytes;
                }
            }

            $sum += $bytes;
        }

        $connection = (new User())->getConnection();
        $isDuplicate = false;
        $connection->transaction(static function () use (
            $connection,
            $node,
            $userDeltas,
            $isTrafficLog,
            $hourlyUsages,
            $hourlyBilledUsages,
            $sum,
            $now,
            $nodeUpdater,
            $reportId,
            $endpoint,
            &$isDuplicate
        ): void {
            if (! self::claimReportId($connection, (int) $node->id, $endpoint, $reportId, $now)) {
                $isDuplicate = true;
                return;
            }

            if ($userDeltas !== []) {
                User::addTrafficBatch($userDeltas, $now);
            }

            if ($isTrafficLog && $hourlyUsages !== []) {
                HourlyUsage::addBatch($hourlyUsages, $hourlyBilledUsages);
            }

            if ($nodeUpdater !== null) {
                $nodeUpdater($sum);
            } elseif ($sum > 0) {
                Node::where('id', $node->id)->increment('node_bandwidth', $sum);
            }
        });

        return $isDuplicate ? 0 : $sum;
    }

    public static function respondWithCachedNodeUsers(
        RequestInterface $request,
        ResponseInterface $response,
        Node $node,
        bool $keepConnect,
        string $method,
        callable $builder,
        int $ttlSeconds = self::NODE_USERS_CACHE_TTL
    ): ResponseInterface {
        $cacheKey = self::buildNodeUsersCacheKey('server', $node, $keepConnect, $method);
        $cached = Cache::get($cacheKey);

        if (is_array($cached) && isset($cached['etag'], $cached['body'])) {
            return self::writeEtagJson($request, $response, (string) $cached['etag'], (string) $cached['body']);
        }

        $data = $builder();
        $etag = 'W/"' . hash('xxh64', (string) json_encode($data)) . '"';
        $body = (string) json_encode([
            'ret' => 1,
            'data' => $data,
        ]);

        Cache::set($cacheKey, [
            'etag' => $etag,
            'body' => $body,
        ], $ttlSeconds);

        return self::writeEtagJson($request, $response, $etag, $body);
    }

    /**
     * Fetch eligible raw user entries (with SS2022 derived keys precomputed) using a short Redis cache.
     *
     * @return array<int, array<string, int|string>>
     */
    public static function getCachedEligibleUsersForWebApi(
        Node $node,
        bool $keepConnect,
        string $method,
        int $ttlSeconds = self::NODE_USERS_CACHE_TTL
    ): array {
        $cacheKey = self::buildNodeUsersCacheKey('webapi', $node, $keepConnect, $method);
        $cached = Cache::get($cacheKey);
        if (is_array($cached)) {
            return $cached;
        }

        $usersRaw = self::queryEligibleUsers($node, [
            'id',
            'u',
            'd',
            'transfer_enable',
            'node_speedlimit',
            'node_iplimit',
            'method',
            'port',
            'passwd',
            'uuid',
        ]);

        $rows = [];
        foreach ($usersRaw as $userRaw) {
            if ($userRaw->transfer_enable <= $userRaw->u + $userRaw->d) {
                if ($keepConnect) {
                    $userRaw->node_speedlimit = 1;
                } else {
                    continue;
                }
            }

            if ((int) $node->sort === 1) {
                $userPk = Tools::genSs2022UserPk((string) $userRaw->passwd, $method);
                if (! $userPk) {
                    continue;
                }
                $userRaw->passwd = $userPk;
            }

            $rows[] = [
                'id' => (int) $userRaw->id,
                'u' => (int) $userRaw->u,
                'd' => (int) $userRaw->d,
                'transfer_enable' => (int) $userRaw->transfer_enable,
                'node_speedlimit' => (int) $userRaw->node_speedlimit,
                'node_iplimit' => (int) $userRaw->node_iplimit,
                'method' => (string) ($userRaw->method ?? ''),
                'port' => (int) ($userRaw->port ?? 0),
                'passwd' => (string) ($userRaw->passwd ?? ''),
                'uuid' => (string) ($userRaw->uuid ?? ''),
            ];
        }

        Cache::set($cacheKey, $rows, $ttlSeconds);

        return $rows;
    }

    /**
     * @param array<int, string> $columns
     *
     * @return \Illuminate\Database\Eloquent\Collection<int, User>
     */
    public static function queryEligibleUsers(Node $node, array $columns)
    {
        return (new User())->where(static function ($query) use ($node): void {
            $query->where('is_banned', 0)
                ->where(static function ($query) use ($node): void {
                    $query->where('class', '>=', $node->node_class)
                        ->where(static function ($query) use ($node): void {
                            if ((int) $node->node_group !== 0) {
                                $query->where('node_group', $node->node_group);
                            }
                        });
                })
                ->orWhere(static function ($query): void {
                    $query->where('is_admin', 1)->where('is_banned', 0);
                });
        })->get($columns);
    }

    public static function invalidateNodeUsersCache(): void
    {
        Cache::incr(self::NODE_USERS_VERSION_KEY, 86400);
    }

    public static function invalidateNodeIpv6UsersCache(int $nodeId): void
    {
        if ($nodeId <= 0) {
            return;
        }

        Cache::incr(self::NODE_IPV6_VERSION_PREFIX . $nodeId, 86400);
    }

    private static function getNodeIpv6UsersVersion(int $nodeId): int
    {
        return Cache::getInt(self::NODE_IPV6_VERSION_PREFIX . $nodeId, 0);
    }

    private static function buildNodeUsersCacheKey(
        string $scope,
        Node $node,
        bool $keepConnect,
        string $method
    ): string {
        $ver = Cache::getInt(self::NODE_USERS_VERSION_KEY, 0);
        $hasUserIpv6 = $scope === 'server' && (($node->user_ipv6_prefix ?? '') !== '');
        $nodeScope = $hasUserIpv6
            ? ':n' . (int) $node->id . ':e' . self::getNodeIpv6UsersVersion((int) $node->id)
            : '';

        return 'next:node_users:' . $scope
            . ':v' . $ver
            . ':c' . (int) $node->node_class
            . ':g' . (int) $node->node_group
            . ':s' . (int) $node->sort
            . ':k' . ($keepConnect ? 1 : 0)
            . ':m' . hash('xxh64', $method)
            . $nodeScope;
    }

    private static function writeEtagJson(
        RequestInterface $request,
        ResponseInterface $response,
        string $etag,
        string $body
    ): ResponseInterface {
        if ($etag === $request->getHeaderLine('If-None-Match')) {
            return $response->withStatus(304);
        }

        $response->getBody()->write($body);

        return $response
            ->withHeader('Content-Type', 'application/json')
            ->withHeader('ETag', $etag);
    }
}
