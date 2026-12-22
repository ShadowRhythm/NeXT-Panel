<?php

declare(strict_types=1);

namespace App\Controllers\WebAPI;

use App\Controllers\BaseController;
use App\Models\Config;
use App\Models\DetectLog;
use App\Models\Node;
use App\Models\OnlineLog;
use App\Services\NodeTrafficService;
use App\Utils\ResponseHelper;
use App\Utils\Tools;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function array_chunk;
use function count;
use function is_array;
use function is_finite;
use function is_numeric;
use function json_decode;
use function max;
use function time;

final class UserController extends BaseController
{
    private const MAX_TRAFFIC_BYTES = 1_000_000_000_000_000; // 1 PB per entry sanity bound
    private const MAX_DETECT_LOG_BATCH = 5000;

    private function resolveVerifiedNode(ServerRequest $request, mixed $nodeId): ?Node
    {
        /** @var Node|null $verifiedNode */
        $verifiedNode = $request->getAttribute('node');
        if ($verifiedNode instanceof Node) {
            if ($nodeId !== null && $nodeId !== '' && (int) $verifiedNode->id !== (int) $nodeId) {
                return null;
            }
            return $verifiedNode;
        }

        if ($nodeId === null || $nodeId === '' || ! is_numeric($nodeId)) {
            return null;
        }

        return (new Node())->find((int) $nodeId);
    }
    /**
     * GET /mod_mu/users
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $node_id = $request->getQueryParam('node_id');
        $node = $this->resolveVerifiedNode($request, $node_id);

        if ($node === null) {
            return ResponseHelper::error($response, 'Node not found.');
        }

        if ((int) $node->type === 0) {
            return ResponseHelper::error($response, 'Node is not enabled.');
        }

        $node->update(['node_heartbeat' => time()]);

        if ($node->node_bandwidth_limit !== 0 && $node->node_bandwidth_limit <= $node->node_bandwidth) {
            return ResponseHelper::error($response, 'Node out of bandwidth.');
        }

        $keepConnect = (bool) Config::obtain('keep_connect');
        $method = (int) $node->sort === 1
            ? (string) (Tools::decodeCustomConfig($node->custom_config)['method'] ?? '2022-blake3-aes-128-gcm')
            : '';

        $users_raw = NodeTrafficService::getCachedEligibleUsersForWebApi($node, $keepConnect, $method);

        $keys_unset = match ($node->sort) {
            15, 14, 11 => ['u', 'd', 'transfer_enable', 'method', 'port', 'passwd', 'node_iplimit'],
            2 => ['u', 'd', 'transfer_enable', 'method', 'port', 'node_iplimit'],
            1, 4, 5 => ['u', 'd', 'transfer_enable', 'method', 'port', 'uuid', 'node_iplimit'],
            default => ['u', 'd', 'transfer_enable', 'uuid', 'node_iplimit']
        };

        $hasIpLimit = false;
        foreach ($users_raw as $entry) {
            if ((int) ($entry['node_iplimit'] ?? 0) !== 0) {
                $hasIpLimit = true;
                break;
            }
        }
        $onlineIpCounts = $hasIpLimit ? OnlineLog::getActiveIpCounts() : [];

        $users = [];
        foreach ($users_raw as $user_raw) {
            $uid = (int) $user_raw['id'];
            $ipLimit = (int) $user_raw['node_iplimit'];
            if ($ipLimit !== 0 && $ipLimit < ($onlineIpCounts[$uid] ?? 0)) {
                continue;
            }

            foreach ($keys_unset as $key) {
                unset($user_raw[$key]);
            }

            $users[] = $user_raw;
        }

        return ResponseHelper::successWithDataEtag($request, $response, $users);
    }

    /**
     * POST /mod_mu/users/traffic
     */
    public function addTraffic(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $data = json_decode($request->getBody()->__toString());

        if (! $data || ! is_array($data->data)) {
            return ResponseHelper::error($response, 'Invalid data.');
        }

        $data = $data->data;

        foreach ($data as $log) {
            $u = $log?->u ?? 0;
            $d = $log?->d ?? 0;

            if (
                ! is_numeric($u) || ! is_numeric($d)
                || ! is_finite((float) $u) || ! is_finite((float) $d)
                || (float) $u < 0 || (float) $d < 0
                || (float) $u > self::MAX_TRAFFIC_BYTES || (float) $d > self::MAX_TRAFFIC_BYTES
            ) {
                return ResponseHelper::error($response, 'Invalid data.');
            }
        }

        $node_id = $request->getQueryParam('node_id');
        $node = $this->resolveVerifiedNode($request, $node_id);

        if ($node === null) {
            return ResponseHelper::error($response, 'Node not found.');
        }

        if ((int) $node->type === 0) {
            return ResponseHelper::error($response, 'Node is not enabled.');
        }

        $onlineUsers = max(0, count($data) - 1);
        NodeTrafficService::recordNodeTraffic(
            $node,
            $data,
            static function (int $sum) use ($node, $onlineUsers): void {
                Node::where('id', $node->id)->increment('node_bandwidth', $sum, [
                    'online_user' => $onlineUsers,
                ]);
            }
        );

        return ResponseHelper::success($response, 'ok');
    }

    /**
     * POST /mod_mu/users/aliveip
     */
    public function addAliveIp(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $data = json_decode($request->getBody()->__toString());

        if (! $data || ! is_array($data->data)) {
            return ResponseHelper::error($response, 'Invalid data.');
        }

        $data = $data->data;
        $node_id = $request->getQueryParam('node_id');
        $node = $this->resolveVerifiedNode($request, $node_id);

        if ($node === null) {
            return ResponseHelper::error($response, 'Node not found.');
        }

        if ((int) $node->type === 0) {
            return ResponseHelper::error($response, 'Node is not enabled.');
        }

        OnlineLog::recordBatch((int) $node->id, $data);

        return ResponseHelper::success($response, 'ok');
    }

    /**
     * POST /mod_mu/users/detectlog
     */
    public function addDetectLog(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $data = json_decode($request->getBody()->__toString());

        if (! $data || ! is_array($data->data)) {
            return ResponseHelper::error($response, 'Invalid data.');
        }

        $data = $data->data;
        if (count($data) > self::MAX_DETECT_LOG_BATCH) {
            return ResponseHelper::error($response, 'Too many detect logs.');
        }
        $node_id = $request->getQueryParam('node_id');
        $node = $this->resolveVerifiedNode($request, $node_id);

        if ($node === null) {
            return ResponseHelper::error($response, 'Node not found.');
        }

        if ((int) $node->type === 0) {
            return ResponseHelper::error($response, 'Node is not enabled.');
        }

        $now = time();
        $rows = [];

        foreach ($data as $log) {
            $list_id = (int) ($log?->list_id ?? 0);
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

        foreach (array_chunk($rows, 500) as $chunk) {
            (new DetectLog())->insert($chunk);
        }

        return ResponseHelper::success($response, 'ok');
    }
}
