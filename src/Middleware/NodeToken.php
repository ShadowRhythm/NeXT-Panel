<?php

declare(strict_types=1);

namespace App\Middleware;

use App\Models\Config;
use App\Models\Node;
use App\Services\RateLimit;
use Psr\Http\Message\ResponseInterface;
use Psr\Http\Message\ServerRequestInterface;
use Psr\Http\Server\MiddlewareInterface;
use Psr\Http\Server\RequestHandlerInterface;
use RedisException;
use Slim\Factory\AppFactory;
use function hash;
use function hash_equals;
use function is_numeric;
use function is_string;

final class NodeToken implements MiddlewareInterface
{
    /**
     * @throws RedisException
     */
    public function process(ServerRequestInterface $request, RequestHandlerInterface $handler): ResponseInterface
    {
        $key = $request->getQueryParams()['key'] ?? null;

        if (! is_string($key) || $key === '') {
            return AppFactory::determineResponseFactory()->createResponse(401)->withJson([
                'ret' => 0,
                'msg' => 'Invalid request.',
            ]);
        }

        if (Config::obtain('enable_rate_limit') &&
            (! (new RateLimit())->checkRateLimit('webapi_ip', (string) ($request->getServerParam('REMOTE_ADDR') ?? '')) ||
                ! (new RateLimit())->checkRateLimit('webapi_key', hash('sha256', $key)))
        ) {
            return AppFactory::determineResponseFactory()->createResponse(401)->withJson([
                'ret' => 0,
                'msg' => 'Invalid request.',
            ]);
        }

        if (! Config::obtainOrEnv('webAPI', 'webAPI', true) ||
            empty($_ENV['muKey']) ||
            ! hash_equals((string) $_ENV['muKey'], $key) ||
            'https://' . $request->getHeaderLine('Host') !== $_ENV['webAPIUrl']
        ) {
            return AppFactory::determineResponseFactory()->createResponse(401)->withJson([
                'ret' => 0,
                'msg' => 'Invalid request.',
            ]);
        }

        $node_id = $request->getQueryParams()['node_id'] ?? null;
        $verifiedNode = null;
        if (is_numeric($node_id) && (int) $node_id > 0) {
            $verifiedNode = (new Node())->find((int) $node_id);
        }

        if (Config::obtainOrEnv('checkNodeIp', 'checkNodeIp', true)) {
            $ip = (string) ($request->getServerParam('REMOTE_ADDR') ?? '');

            if ($ip !== '127.0.0.1' && $ip !== '::1' && $ip !== '0:0:0:0:0:0:0:1') {
                $ipAllowed = $verifiedNode !== null &&
                    ((string) $verifiedNode->ipv4 === $ip || (string) $verifiedNode->ipv6 === $ip);

                if (! $ipAllowed) {
                    return AppFactory::determineResponseFactory()->createResponse(401)->withJson([
                        'ret' => 0,
                        'msg' => 'Invalid request IP.',
                    ]);
                }
            }
        }

        if ($verifiedNode !== null) {
            $request = $request->withAttribute('node', $verifiedNode);
        }

        return $handler->handle($request);
    }
}
