<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use App\Models\Config;
use App\Services\Subscribe;
use App\Utils\Tools;
use function base64_encode;
use function json_encode;
use const PHP_EOL;

final class V2Ray extends Base
{
    public function getContent($user): string
    {
        $links = '';
        //判断是否开启V2Ray订阅
        if (! Config::obtain('enable_v2_sub')) {
            return $links;
        }

        $nodes_raw = Subscribe::getUserNodes($user, false, true);

        foreach ($nodes_raw as $node_raw) {
            $node_custom_config = Tools::decodeCustomConfig($node_raw->custom_config);

            switch ((int) $node_raw->sort) {
                case 4:
                    $links .= Hysteria2::buildUri($user, $node_raw, $node_custom_config);
                    break;
                case 5:
                    $links .= AnyTLS::buildUri($user, $node_raw, $node_custom_config);
                    break;
                case 15:
                    $links .= VLESS::buildUri($user, $node_raw, $node_custom_config);
                    break;
                case 11:
                    $v2_port = $node_custom_config['offset_port_user'] ?? ($node_custom_config['offset_port_node'] ?? 443);
                    $security = $node_custom_config['security'] ?? 'none';
                    $network = $node_custom_config['network'] ?? '';
                    $header = $node_custom_config['header'] ?? ['type' => 'none'];
                    $header_type = $header['type'] ?? '';
                    $host = $node_custom_config['header']['request']['headers']['Host'][0] ?? $node_custom_config['host'] ?? '';
                    // v2rayN share links carry the gRPC service name in path.
                    $path = $network === 'grpc' ? ($node_custom_config['servicename'] ?? '') :
                        ($node_custom_config['header']['request']['path'][0] ?? $node_custom_config['path'] ?? '/');

                    $v2rayn_array = [
                        'v' => '2',
                        'ps' => $node_raw->name,
                        'add' => $node_raw->server,
                        'port' => $v2_port,
                        'id' => $user->uuid,
                        'aid' => 0,
                        'net' => $network,
                        'type' => $header_type,
                        'host' => $host,
                        'path' => $path,
                        'tls' => $security,
                    ];

                    $links .= 'vmess://' . base64_encode(json_encode($v2rayn_array)) . PHP_EOL;
                    break;
            }
        }

        return $links;
    }
}
