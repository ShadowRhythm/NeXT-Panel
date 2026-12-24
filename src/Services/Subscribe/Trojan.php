<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use App\Models\Config;
use App\Services\Subscribe;
use App\Utils\Tools;
use function http_build_query;
use function rawurlencode;
use const PHP_EOL;
use const PHP_QUERY_RFC3986;

final class Trojan extends Base
{
    public function getContent($user): string
    {
        $links = '';
        //判断是否开启Trojan订阅
        if (! Config::obtain('enable_trojan_sub')) {
            return $links;
        }

        $nodes_raw = Subscribe::getUserNodes($user, false, true);

        foreach ($nodes_raw as $node_raw) {
            $node_custom_config = Tools::decodeCustomConfig($node_raw->custom_config);

            if ((int) $node_raw->sort === 14) {
                $trojan_port = $node_custom_config['offset_port_user'] ?? ($node_custom_config['offset_port_node'] ?? 443);
                $host = $node_custom_config['host'] ?? '';
                $allow_insecure = $node_custom_config['allow_insecure'] ?? '0';
                $security = $node_custom_config['security'] ?? 'tls';
                $mux = $node_custom_config['mux'] ?? '0';
                $network = $node_custom_config['network'] ?? 'tcp';
                $transport_plugin = $node_custom_config['transport_plugin'] ?? '';
                $transport_method = $node_custom_config['transport_method'] ?? '';
                $servicename = $node_custom_config['servicename'] ?? '';
                $path = $node_custom_config['path'] ?? '';

                $server_host = self::formatUriHost((string) $node_raw->server);

                $query = http_build_query([
                    'peer' => $host,
                    'sni' => $host,
                    'obfs' => $transport_plugin,
                    'path' => $path,
                    'mux' => $mux,
                    'allowInsecure' => $allow_insecure,
                    'obfsParam' => $transport_method,
                    'type' => $network,
                    'security' => $security,
                    'serviceName' => $servicename,
                ], '', '&', PHP_QUERY_RFC3986);

                $links .= 'trojan://' . rawurlencode((string) $user->uuid) . '@' . $server_host . ':' . $trojan_port
                    . '?' . $query . '#' . rawurlencode((string) $node_raw->name) . PHP_EOL;
            }
        }

        return $links;
    }
}
