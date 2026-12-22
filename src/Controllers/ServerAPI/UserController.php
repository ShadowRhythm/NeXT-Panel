<?php

declare(strict_types=1);

namespace App\Controllers\ServerAPI;

use App\Controllers\BaseController;
use App\Models\Config;
use App\Models\DetectLog;
use App\Models\Node;
use App\Services\GlobalIpLimit;
use App\Services\NodeTrafficService;
use App\Services\UserIPv6;
use App\Utils\Tools;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function array_chunk;
use function count;
use function is_array;
use function is_finite;
use function is_numeric;
use function is_string;
use function json_decode;
use function strlen;
use function time;
use function trim;

final class UserController extends BaseController
{
    private const MAX_TRAFFIC_BYTES = 1_000_000_000_000_000; // 1 PB per entry sanity bound
    private const MAX_DETECT_LOG_BATCH = 5000;
    /**
     * GET /api/server/v1/users
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        /** @var Node|null $node */
        $node = $request->getAttribute('node');

        if ($node === null) {
            return $response->withStatus(401)->withJson([
                'error' => [
                    'code' => 'unauthorized',
                    'message' => 'Invalid token.',
                ],
            ]);
        }

        if ($node->node_bandwidth_limit !== 0 && $node->node_bandwidth_limit <= $node->node_bandwidth) {
            return $response->withStatus(400)->withJson([
                'error' => [
                    'code' => 'out_of_bandwidth',
                    'message' => 'Node out of bandwidth.',
                ],
            ]);
        }

        $keepConnect = (bool) Config::obtain('keep_connect');
        $method = (int) $node->sort === 1
            ? (string) (Tools::decodeCustomConfig($node->custom_config)['method'] ?? '2022-blake3-aes-128-gcm')
            : '';

        return NodeTrafficService::respondWithCachedNodeUsers(
            $request,
            $response,
            $node,
            $keepConnect,
            $method,
            static function () use ($node, $keepConnect, $method): array {
                $users_raw = NodeTrafficService::queryEligibleUsers($node, [
                    'id',
                    'u',
                    'd',
                    'transfer_enable',
                    'node_speedlimit',
                    'node_iplimit',
                    'passwd',
                    'uuid',
                ]);

                $hasUserIpv6 = ($node->user_ipv6_prefix ?? '') !== '';
                $ipv6Epochs = $hasUserIpv6 ? UserIPv6::getNodeEpochs((int) $node->id) : [];

                $users = [];

                foreach ($users_raw as $user_raw) {
                    if ($user_raw->transfer_enable <= $user_raw->u + $user_raw->d) {
                        if ($keepConnect) {
                            // 流量耗尽用户限速至 1Mbps
                            $user_raw->node_speedlimit = 1;
                        } else {
                            continue;
                        }
                    }

                    // sort=1: SS2022 — passwd only (derived key), sort=4: Hysteria2, sort=5: AnyTLS — passwd only
                    // sort=2: TUIC — uuid + passwd, sort=11: VMess, sort=14: Trojan — uuid only
                    if ($node->sort === 1) {
                        $user_pk = Tools::genSs2022UserPk($user_raw->passwd, $method);

                        if (! $user_pk) {
                            continue;
                        }

                        $user_raw->passwd = $user_pk;
                    }

                    $user_entry = [
                        'id' => $user_raw->id,
                        'node_speedlimit' => $user_raw->node_speedlimit,
                        'node_iplimit' => (int) $user_raw->node_iplimit,
                    ];

                    if ($hasUserIpv6) {
                        $ipv6Epoch = (int) ($ipv6Epochs[(int) $user_raw->id] ?? 0);
                        if ($ipv6Epoch > 0) {
                            $user_entry['ipv6_epoch'] = $ipv6Epoch;
                        }
                    }

                    $user_entry = match ($node->sort) {
                        1, 4, 5 => $user_entry + ['passwd' => $user_raw->passwd],
                        2       => $user_entry + ['uuid' => $user_raw->uuid, 'passwd' => $user_raw->passwd],
                        default => $user_entry + ['uuid' => $user_raw->uuid],  // VMess(11), Trojan(14), VLESS(15)
                    };

                    $users[] = $user_entry;
                }

                return $users;
            }
        );
    }

    /**
     * POST /api/server/v1/users/traffic
     */
    public function addTraffic(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        /** @var Node|null $node */
        $node = $request->getAttribute('node');

        if ($node === null) {
            return $response->withStatus(401)->withJson([
                'error' => [
                    'code' => 'unauthorized',
                    'message' => 'Invalid token.',
                ],
            ]);
        }

        $body = json_decode($request->getBody()->__toString());

        if (! $body || ! isset($body->traffic) || ! is_array($body->traffic)) {
            return $response->withStatus(400)->withJson([
                'error' => [
                    'code' => 'invalid_data',
                    'message' => 'Invalid data.',
                ],
            ]);
        }

        $reportId = null;
        if (isset($body->report_id) && $body->report_id !== null) {
            if (! is_string($body->report_id)) {
                return $response->withStatus(400)->withJson([
                    'error' => [
                        'code' => 'invalid_data',
                        'message' => 'Invalid report_id.',
                    ],
                ]);
            }
            $trimmedReportId = trim($body->report_id);
            if (strlen($trimmedReportId) > 64) {
                return $response->withStatus(400)->withJson([
                    'error' => [
                        'code' => 'invalid_data',
                        'message' => 'Invalid report_id.',
                    ],
                ]);
            }
            $reportId = $trimmedReportId !== '' ? $trimmedReportId : null;
        }

        $data = $body->traffic;

        foreach ($data as $log) {
            $u = $log?->u ?? 0;
            $d = $log?->d ?? 0;

            if (
                ! is_numeric($u) || ! is_numeric($d)
                || ! is_finite((float) $u) || ! is_finite((float) $d)
                || (float) $u < 0 || (float) $d < 0
                || (float) $u > self::MAX_TRAFFIC_BYTES || (float) $d > self::MAX_TRAFFIC_BYTES
            ) {
                return $response->withStatus(400)->withJson([
                    'error' => [
                        'code' => 'invalid_data',
                        'message' => 'Invalid traffic data.',
                    ],
                ]);
            }
        }

        NodeTrafficService::recordNodeTraffic($node, $data, null, null, $reportId, 'traffic');

        return $response->withJson([
            'data' => 'ok',
        ]);
    }

    /**
     * POST /api/server/v1/users/online
     */
    public function addOnline(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        /** @var Node|null $node */
        $node = $request->getAttribute('node');

        if ($node === null) {
            return $response->withStatus(401)->withJson([
                'error' => [
                    'code' => 'unauthorized',
                    'message' => 'Invalid token.',
                ],
            ]);
        }

        $body = json_decode($request->getBody()->__toString());

        if (! $body || ! isset($body->online) || ! is_array($body->online)) {
            return $response->withStatus(400)->withJson([
                'error' => [
                    'code' => 'invalid_data',
                    'message' => 'Invalid data.',
                ],
            ]);
        }

        GlobalIpLimit::recordAndEnforce((int) $node->id, $body->online);

        return $response->withJson([
            'data' => 'ok',
        ]);
    }

    /**
     * POST /api/server/v1/users/detect_logs
     */
    public function addDetectLogs(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        /** @var Node|null $node */
        $node = $request->getAttribute('node');

        if ($node === null) {
            return $response->withStatus(401)->withJson([
                'error' => [
                    'code' => 'unauthorized',
                    'message' => 'Invalid token.',
                ],
            ]);
        }

        $body = json_decode($request->getBody()->__toString());

        if (! $body || ! isset($body->logs) || ! is_array($body->logs)) {
            return $response->withStatus(400)->withJson([
                'error' => [
                    'code' => 'invalid_data',
                    'message' => 'Invalid data.',
                ],
            ]);
        }

        if (count($body->logs) > self::MAX_DETECT_LOG_BATCH) {
            return $response->withStatus(400)->withJson([
                'error' => [
                    'code' => 'invalid_data',
                    'message' => 'Too many detect logs.',
                ],
            ]);
        }

        $reportId = null;
        if (isset($body->report_id) && $body->report_id !== null) {
            if (! is_string($body->report_id)) {
                return $response->withStatus(400)->withJson([
                    'error' => [
                        'code' => 'invalid_data',
                        'message' => 'Invalid report_id.',
                    ],
                ]);
            }
            $trimmedReportId = trim($body->report_id);
            if (strlen($trimmedReportId) > 64) {
                return $response->withStatus(400)->withJson([
                    'error' => [
                        'code' => 'invalid_data',
                        'message' => 'Invalid report_id.',
                    ],
                ]);
            }
            $reportId = $trimmedReportId !== '' ? $trimmedReportId : null;
        }

        $now = time();
        $rows = [];

        foreach ($body->logs as $log) {
            $list_id = (int) ($log?->rule_id ?? 0);
            $user_id = (int) ($log?->user_id ?? 0);

            if ($user_id <= 0 || $list_id <= 0) {
                continue;
            }

            $rows[] = [
                'user_id' => $user_id,
                'list_id' => $list_id,
                'node_id' => $node->id,
                'datetime' => $now,
            ];
        }

        $connection = (new DetectLog())->getConnection();
        $connection->transaction(static function () use ($connection, $node, $reportId, $now, $rows): void {
            if (! NodeTrafficService::claimReportId($connection, (int) $node->id, 'detect-logs', $reportId, $now)) {
                return;
            }

            foreach (array_chunk($rows, 500) as $chunk) {
                (new DetectLog())->insert($chunk);
            }
        });

        return $response->withJson([
            'data' => 'ok',
        ]);
    }
}
