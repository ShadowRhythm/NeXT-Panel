<?php

declare(strict_types=1);

namespace App\Controllers\ServerAPI;

use App\Controllers\BaseController;
use App\Models\Node;
use App\Services\GlobalIpLimit;
use App\Services\NodeTrafficService;
use App\Services\UserIPv6;
use App\Utils\ResponseHelper;
use App\Utils\Tools;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function is_array;
use function json_decode;
use function max;
use function time;

final class NodeController extends BaseController
{
    /**
     * GET /api/server/v1/info
     */
    public function getInfo(ServerRequest $request, Response $response, array $args): ResponseInterface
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

        $data = [
            'node_speedlimit' => $node->node_speedlimit,
            'sort' => $node->sort,
            'server' => $node->server,
            'custom_config' => Tools::decodeCustomConfig($node->custom_config),
        ];

        return ResponseHelper::successWithDataEtag($request, $response, $data);
    }

    /**
     * PUT /api/server/v1/heartbeat
     */
    public function heartbeat(ServerRequest $request, Response $response, array $args): ResponseInterface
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

        $body = json_decode($request->getBody()->__toString(), true);
        $online_user = is_array($body) && isset($body['online_user']) ? (int) $body['online_user'] : 0;

        $update = [
            'online_user'    => max(0, $online_user),
            'node_heartbeat' => time(),
        ];

        if (is_array($body) && isset($body['version']) && $body['version'] !== '') {
            $update['backend_version'] = (string) $body['version'];
        }

        $freshNode = Node::where('id', $node->id)->first();
        if ($freshNode !== null) {
            $node = $freshNode;
        }
        $previousIpv6Status = (int) ($node->user_ipv6_status ?? UserIPv6::STATUS_UNKNOWN);
        $ipv6Heartbeat = UserIPv6::buildHeartbeatUpdate($node, $body);
        $prefixChanged = $ipv6Heartbeat['prefix_changed'];
        $statusChanged = $ipv6Heartbeat['status_changed'];
        $update += $ipv6Heartbeat['update'];

        $shouldUpgrade = (int) $node->upgrade_pending === 1;
        $shouldRestart = (int) $node->restart_pending === 1;

        $statusClaimed = false;
        if ($statusChanged) {
            $affected = Node::where('id', $node->id)
                ->where('user_ipv6_status', $previousIpv6Status)
                ->update($update);
            $statusClaimed = $affected > 0;
            if (! $statusClaimed) {
                $node->update($update);
            } else {
                $node->fill($update);
            }
        } else {
            $node->update($update);
        }

        if ($prefixChanged) {
            UserIPv6::deactivateNodeAllocations((int) $node->id);
            if (($update['user_ipv6_prefix'] ?? null) !== null) {
                UserIPv6::syncNodeAllocations($node);
            }
            NodeTrafficService::invalidateNodeIpv6UsersCache((int) $node->id);
        }

        $newIpv6Status = (int) ($node->user_ipv6_status ?? UserIPv6::STATUS_UNKNOWN);
        if (($node->user_ipv6_prefix ?? '') === '') {
            UserIPv6::clearStatusCache((int) $node->id);
        } elseif ($statusClaimed) {
            UserIPv6::notifyStatusTransition($node, $previousIpv6Status, $newIpv6Status);
        }

        if ($shouldUpgrade) {
            Node::where('id', $node->id)->update(['upgrade_pending' => 0]);
        }
        if ($shouldRestart) {
            Node::where('id', $node->id)->update(['restart_pending' => 0]);
        }
        if ($shouldUpgrade || $shouldRestart || $prefixChanged || $statusChanged) {
            Node::forgetTokenCache((string) $node->password);
        }

        $kickIps = GlobalIpLimit::drainKickIps((int) $node->id);

        return $response->withJson(array_filter([
            'data'     => 'ok',
            'upgrade'  => $shouldUpgrade ?: null,
            'restart'  => $shouldRestart ?: null,
            'kick_ips' => $kickIps !== [] ? $kickIps : null,
        ], static fn ($v) => $v !== null));
    }
}
