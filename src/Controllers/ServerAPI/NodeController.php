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
use function trim;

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

        $currentPrefix = ($node->user_ipv6_prefix ?? '') !== '' ? (string) $node->user_ipv6_prefix : null;
        $rawPrefix = is_array($body) && isset($body['user_ipv6_prefix']) ? trim((string) $body['user_ipv6_prefix']) : '';
        $prefixChanged = false;

        if ($rawPrefix === '') {
            if ($currentPrefix !== null) {
                $update['user_ipv6_prefix'] = null;
                $prefixChanged = true;
            }
        } else {
            $normalizedPrefix = UserIPv6::normalizePrefix($rawPrefix);
            if ($normalizedPrefix !== null && $normalizedPrefix !== $currentPrefix) {
                $update['user_ipv6_prefix'] = $normalizedPrefix;
                $prefixChanged = true;
            }
        }

        $shouldUpgrade = $node->upgrade_pending === 1;
        $shouldRestart = $node->restart_pending === 1;

        $node->update($update);

        if ($prefixChanged) {
            UserIPv6::deactivateNodeAllocations((int) $node->id);
            if (($update['user_ipv6_prefix'] ?? null) !== null) {
                UserIPv6::syncNodeAllocations($node);
            }
            NodeTrafficService::invalidateNodeIpv6UsersCache((int) $node->id);
        }

        UserIPv6::syncStatusFromHeartbeat($node, $body);

        if ($shouldUpgrade) {
            Node::where('id', $node->id)->update(['upgrade_pending' => 0]);
        }
        if ($shouldRestart) {
            Node::where('id', $node->id)->update(['restart_pending' => 0]);
        }
        if ($shouldUpgrade || $shouldRestart || $prefixChanged) {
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
