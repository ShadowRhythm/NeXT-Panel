<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use App\Services\Subscribe;
use App\Utils\Tools;
use function http_build_query;
use function implode;
use function in_array;
use function rawurlencode;
use const PHP_EOL;
use const PHP_QUERY_RFC3986;

final class VLESS extends Base
{
    /**
     * Build a standard `vless://` share URI for a sort=15 node.
     *
     * @param array<string, mixed> $node_custom_config
     */
    public static function buildUri($user, $node_raw, array $node_custom_config): string
    {
        $vless = self::parseVlessConfig($node_custom_config);
        $server_host = self::formatUriHost((string) $node_raw->server);

        $params = [
            'encryption' => 'none',
            'security' => $vless['security'],
            'type' => $vless['network'],
        ];

        if ($vless['flow'] !== '') {
            $params['flow'] = $vless['flow'];
        }
        if ($vless['host'] !== '') {
            $params['sni'] = $vless['host'];
            if (in_array($vless['network'], ['ws', 'httpupgrade', 'h2', 'http'], true)) {
                $params['host'] = $vless['host'];
            }
        }
        if ($vless['fp'] !== '') {
            $params['fp'] = $vless['fp'];
        }
        if ($vless['alpn'] !== []) {
            $params['alpn'] = implode(',', $vless['alpn']);
        }
        if ($vless['security'] === 'reality') {
            if ($vless['public_key'] !== '') {
                $params['pbk'] = $vless['public_key'];
            }
            if ($vless['short_id'] !== '') {
                $params['sid'] = $vless['short_id'];
            }
        } elseif ($vless['security'] === 'tls' && $vless['allow_insecure']) {
            $params['allowInsecure'] = '1';
        }

        if ($vless['network'] === 'grpc') {
            if ($vless['service_name'] !== '') {
                $params['serviceName'] = $vless['service_name'];
            }
        } elseif ($vless['network'] !== 'tcp' && $vless['path'] !== '') {
            $params['path'] = $vless['path'];
        }

        $query = '?' . http_build_query($params, '', '&', PHP_QUERY_RFC3986);

        return 'vless://' . rawurlencode((string) $user->uuid) . '@' . $server_host . ':' . $vless['port']
            . $query . '#' . rawurlencode((string) $node_raw->name) . PHP_EOL;
    }

    public function getContent($user): string
    {
        $links = '';
        $nodes_raw = Subscribe::getUserNodes($user, false, true);

        foreach ($nodes_raw as $node_raw) {
            $node_custom_config = Tools::decodeCustomConfig($node_raw->custom_config);

            if ((int) $node_raw->sort === 15) {
                $links .= self::buildUri($user, $node_raw, $node_custom_config);
            }
        }

        return $links;
    }
}
