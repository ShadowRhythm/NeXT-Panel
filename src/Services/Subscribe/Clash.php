<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use App\Models\Config;
use App\Services\Subscribe;
use App\Utils\Tools;
use function array_merge;
use function array_splice;
use function in_array;
use function is_array;
use function is_string;
use function strtolower;
use function yaml_emit;
use const YAML_UTF8_ENCODING;

final class Clash extends Base
{
    public function getContent($user): string
    {
        $nodes = [];
        $clash_config = $_ENV['Clash_Config'];

        $tcpConcurrent = Config::obtain('tcp_concurrent');
        if ($tcpConcurrent !== '') {
            $clash_config['tcp-concurrent'] = (bool) $tcpConcurrent;
        }
        $clash_group_indexes = $_ENV['Clash_Group_Indexes'];
        $clash_group_config = $_ENV['Clash_Group_Config'];
        $nodes_raw = Subscribe::getUserNodes($user, false, true);

        foreach ($nodes_raw as $node_raw) {
            $node_custom_config = Tools::decodeCustomConfig($node_raw->custom_config);

            switch ((int) $node_raw->sort) {
                case 0:
                    $plugin = $node_custom_config['plugin'] ?? '';
                    $plugin_option = $node_custom_config['plugin_option'] ?? null;
                    // Clash 特定配置
                    $udp = $node_custom_config['udp'] ?? true;

                    $node = [
                        'name' => $node_raw->name,
                        'type' => 'ss',
                        'server' => trim((string) $node_raw->server, '[]'),
                        'port' => (int) $user->port,
                        'password' => $user->passwd,
                        'cipher' => $user->method,
                        'udp' => (bool) $udp,
                        'plugin' => $plugin,
                        'plugin-opts' => $plugin_option,
                    ];

                    break;
                case 1:
                    $ss_2022_port = $node_custom_config['offset_port_user'] ??
                        ($node_custom_config['offset_port_node'] ?? 443);
                    $method = $node_custom_config['method'] ?? '2022-blake3-aes-128-gcm';
                    $user_pk = Tools::genSs2022UserPk($user->passwd, $method);

                    if (! $user_pk) {
                        $node = [];
                        break;
                    }

                    // Clash 特定配置
                    $udp = $node_custom_config['udp'] ?? true;
                    $server_key = $node_custom_config['server_key'] ?? '';
                    $uot = $node_custom_config['uot'] ?? false;

                    $node = [
                        'name' => $node_raw->name,
                        'type' => 'ss',
                        'server' => trim((string) $node_raw->server, '[]'),
                        'port' => (int) $ss_2022_port,
                        'password' => $server_key === '' ? $user_pk : $server_key . ':' .$user_pk,
                        'cipher' => $method,
                        'udp' => (bool) $udp,
                        'udp_over_tcp' => (bool) $uot,
                    ];

                    break;
                case 2:
                    $tuic_port = $node_custom_config['offset_port_user'] ??
                        ($node_custom_config['offset_port_node'] ?? 443);
                    $host = $node_custom_config['host'] ?? '';
                    $congestion_control = $node_custom_config['congestion_control'] ?? 'bbr';
                    // Only Clash.Meta core has TUIC support
                    // Tuic V5 Only
                    $node = [
                        'name' => $node_raw->name,
                        'type' => 'tuic',
                        'server' => trim((string) $node_raw->server, '[]'),
                        'port' => (int) $tuic_port,
                        'password' => $user->passwd,
                        'uuid' => $user->uuid,
                        'sni' => $host,
                        'congestion-controller' => $congestion_control,
                        'reduce-rtt' => true,
                    ];

                    break;
                case 4:
                    $hy2_port = $node_custom_config['offset_port_user'] ??
                        ($node_custom_config['offset_port_node'] ?? 443);
                    $host = $node_custom_config['host'] ?? ($node_custom_config['sni'] ?? '');
                    $allow_insecure = $node_custom_config['allow_insecure'] ?? false;
                    $up_mbps = $node_custom_config['up_mbps'] ?? ($node_custom_config['up'] ?? 0);
                    $down_mbps = $node_custom_config['down_mbps'] ?? ($node_custom_config['down'] ?? 0);
                    $obfs_type = $node_custom_config['obfs'] ?? ($node_custom_config['obfs_type'] ?? '');
                    $obfs_password = $node_custom_config['obfs_password'] ?? ($node_custom_config['obfs-password'] ?? '');
                    $ports = $node_custom_config['ports'] ?? ($node_custom_config['server_ports'] ?? '');

                    $node = [
                        'name' => $node_raw->name,
                        'type' => 'hysteria2',
                        'server' => trim((string) $node_raw->server, '[]'),
                        'port' => (int) $hy2_port,
                        'password' => $user->passwd,
                        'sni' => $host,
                        'skip-cert-verify' => (bool) $allow_insecure,
                        'alpn' => ['h3'],
                    ];

                    if ($ports !== '') {
                        $node['ports'] = (string) $ports;
                    }
                    if ($up_mbps > 0) {
                        $node['up'] = is_numeric($up_mbps) ? $up_mbps . ' Mbps' : (string) $up_mbps;
                    }
                    if ($down_mbps > 0) {
                        $node['down'] = is_numeric($down_mbps) ? $down_mbps . ' Mbps' : (string) $down_mbps;
                    }
                    if ($obfs_type !== '' && $obfs_password !== '') {
                        $node['obfs'] = $obfs_type;
                        $node['obfs-password'] = $obfs_password;
                    }

                    break;
                case 5:
                    $anytls_port = $node_custom_config['offset_port_user'] ??
                        ($node_custom_config['offset_port_node'] ?? 443);
                    $host = (string) ($node_custom_config['host'] ?? ($node_custom_config['sni'] ?? ''));
                    $allow_insecure = $node_custom_config['allow_insecure'] ?? false;
                    $udp = $node_custom_config['udp'] ?? true;
                    $fingerprint = (string) ($node_custom_config['client_fingerprint'] ??
                        ($node_custom_config['client-fingerprint'] ?? ($node_custom_config['fp'] ?? '')));
                    $alpn = self::parseAlpn($node_custom_config['alpn'] ?? null);

                    $node = [
                        'name' => $node_raw->name,
                        'type' => 'anytls',
                        'server' => trim((string) $node_raw->server, '[]'),
                        'port' => (int) $anytls_port,
                        'password' => $user->passwd,
                        'skip-cert-verify' => (bool) $allow_insecure,
                        'udp' => (bool) $udp,
                    ];

                    if ($host !== '') {
                        $node['sni'] = $host;
                    }
                    if ($fingerprint !== '') {
                        $node['client-fingerprint'] = $fingerprint;
                    }
                    if ($alpn !== []) {
                        $node['alpn'] = $alpn;
                    }

                    break;
                case 11:
                    $v2_port = $node_custom_config['offset_port_user'] ??
                        ($node_custom_config['offset_port_node'] ?? 443);
                    $security = $node_custom_config['security'] ?? 'none';
                    $encryption = $node_custom_config['encryption'] ?? 'auto';
                    $network = $node_custom_config['network'] ?? '';
                    $host = $node_custom_config['header']['request']['headers']['Host'][0] ??
                        $node_custom_config['host'] ?? '';
                    $allow_insecure = $node_custom_config['allow_insecure'] ?? false;
                    $tls = $security === 'tls';
                    // Clash 特定配置
                    $udp = $node_custom_config['udp'] ?? true;
                    $ws_opts = $node_custom_config['ws-opts'] ?? $node_custom_config['ws_opts'] ?? null;
                    $h2_opts = $node_custom_config['h2-opts'] ?? $node_custom_config['h2_opts'] ?? null;
                    $http_opts = $node_custom_config['http-opts'] ?? $node_custom_config['http_opts'] ?? null;
                    $grpc_opts = $node_custom_config['grpc-opts'] ?? $node_custom_config['grpc_opts'] ?? null;
                    if ($network === 'ws' || $network === 'httpupgrade') {
                        $ws_opts = is_array($ws_opts) ? $ws_opts : [];
                        $resolvedPath = $node_custom_config['header']['request']['path'][0] ?? $node_custom_config['path'] ?? '/';
                        $ws_opts += [
                            'path' => (is_string($resolvedPath) && $resolvedPath !== '') ? $resolvedPath : '/',
                        ];
                        if ($host !== '') {
                            $headers = is_array($ws_opts['headers'] ?? null) ? $ws_opts['headers'] : [];
                            $hasHostHeader = false;
                            foreach ($headers as $hk => $_hv) {
                                if (strtolower((string) $hk) === 'host') {
                                    $hasHostHeader = true;
                                    break;
                                }
                            }
                            if (! $hasHostHeader) {
                                $headers['Host'] = $host;
                            }
                            $ws_opts['headers'] = $headers;
                        }
                    }
                    // HTTPUpgrade 在 Clash.Meta 内核中属于 ws 类型
                    if ($network === 'httpupgrade') {
                        $network = 'ws';
                        $ws_opts += ['v2ray-http-upgrade' => true];
                    }
                    if ($network === 'grpc') {
                        $grpc_opts = (is_array($grpc_opts) ? $grpc_opts : []) + [
                            'grpc-service-name' => $node_custom_config['servicename'] ?? '',
                        ];
                    }

                    $node = [
                        'name' => $node_raw->name,
                        'type' => 'vmess',
                        'server' => trim((string) $node_raw->server, '[]'),
                        'port' => (int) $v2_port,
                        'uuid' => $user->uuid,
                        'alterId' => 0,
                        'cipher' => $encryption,
                        'udp' => (bool) $udp,
                        'tls' => $tls,
                        'skip-cert-verify' => (bool) $allow_insecure,
                        'servername' => $host,
                        'network' => $network,
                        'ws-opts' => $ws_opts,
                        'h2-opts' => $h2_opts,
                        'http-opts' => $http_opts,
                        'grpc-opts' => $grpc_opts,
                    ];

                    break;
                case 14:
                    $trojan_port = $node_custom_config['offset_port_user'] ??
                        ($node_custom_config['offset_port_node'] ?? 443);
                    $network = $node_custom_config['network'] ?? 'tcp';
                    if ($network === '') {
                        $network = 'tcp';
                    }
                    $host = $node_custom_config['host'] ?? '';
                    $allow_insecure = $node_custom_config['allow_insecure'] ?? false;
                    // Clash 特定配置
                    $udp = $node_custom_config['udp'] ?? true;
                    $ws_opts = $node_custom_config['ws-opts'] ?? $node_custom_config['ws_opts'] ?? null;
                    $grpc_opts = $node_custom_config['grpc-opts'] ?? $node_custom_config['grpc_opts'] ?? null;
                    if ($network === 'ws' || $network === 'httpupgrade') {
                        $ws_opts = is_array($ws_opts) ? $ws_opts : [];
                        $resolvedPath = $node_custom_config['header']['request']['path'][0] ?? $node_custom_config['path'] ?? '/';
                        $ws_opts += [
                            'path' => (is_string($resolvedPath) && $resolvedPath !== '') ? $resolvedPath : '/',
                        ];
                        if ($host !== '') {
                            $headers = is_array($ws_opts['headers'] ?? null) ? $ws_opts['headers'] : [];
                            $hasHostHeader = false;
                            foreach ($headers as $hk => $_hv) {
                                if (strtolower((string) $hk) === 'host') {
                                    $hasHostHeader = true;
                                    break;
                                }
                            }
                            if (! $hasHostHeader) {
                                $headers['Host'] = $host;
                            }
                            $ws_opts['headers'] = $headers;
                        }
                    }
                    // HTTPUpgrade 在 Clash.Meta 内核中属于 ws 类型
                    if ($network === 'httpupgrade') {
                        $network = 'ws';
                        $ws_opts += ['v2ray-http-upgrade' => true];
                    }

                    $node = [
                        'name' => $node_raw->name,
                        'type' => 'trojan',
                        'server' => trim((string) $node_raw->server, '[]'),
                        'sni' => $host,
                        'port' => (int) $trojan_port,
                        'password' => $user->uuid,
                        'network' => $network,
                        'udp' => (bool) $udp,
                        'skip-cert-verify' => (bool) $allow_insecure,
                        'ws-opts' => $ws_opts,
                        'grpc-opts' => $grpc_opts,
                    ];

                    break;
                case 15:
                    $vless = self::parseVlessConfig($node_custom_config);
                    $network = $vless['network'];
                    $ws_opts = $vless['ws_opts'];
                    $grpc_opts = $vless['grpc_opts'];

                    if ($network === 'ws' || $network === 'httpupgrade') {
                        $ws_opts += [
                            'path' => $vless['path'] !== '' ? $vless['path'] : '/',
                        ];
                        if ($vless['host'] !== '') {
                            $ws_opts['headers'] = (is_array($ws_opts['headers'] ?? null) ? $ws_opts['headers'] : []) + ['Host' => $vless['host']];
                        }
                    }
                    if ($network === 'httpupgrade') {
                        $network = 'ws';
                        $ws_opts += ['v2ray-http-upgrade' => true];
                    }
                    if ($network === 'grpc' && $vless['service_name'] !== '') {
                        $grpc_opts += [
                            'grpc-service-name' => $vless['service_name'],
                        ];
                    }

                    $node = [
                        'name' => $node_raw->name,
                        'type' => 'vless',
                        'server' => trim((string) $node_raw->server, '[]'),
                        'port' => $vless['port'],
                        'uuid' => $user->uuid,
                        'network' => $network,
                        'udp' => $vless['udp'],
                        'tls' => $vless['security'] === 'tls' || $vless['security'] === 'reality',
                    ];

                    if ($vless['flow'] !== '') {
                        $node['flow'] = $vless['flow'];
                    }
                    if ($vless['host'] !== '') {
                        $node['servername'] = $vless['host'];
                    }
                    if ($vless['fp'] !== '') {
                        $node['client-fingerprint'] = $vless['fp'];
                    }
                    if ($vless['alpn'] !== []) {
                        $node['alpn'] = $vless['alpn'];
                    }
                    if ($vless['security'] === 'reality') {
                        $reality_opts = [];
                        if ($vless['public_key'] !== '') {
                            $reality_opts['public-key'] = $vless['public_key'];
                        }
                        if ($vless['short_id'] !== '') {
                            $reality_opts['short-id'] = $vless['short_id'];
                        }
                        if ($reality_opts !== []) {
                            $node['reality-opts'] = $reality_opts;
                        }
                    } elseif ($vless['security'] === 'tls') {
                        $node['skip-cert-verify'] = $vless['allow_insecure'];
                    }

                    if ($network === 'ws' && $ws_opts !== []) {
                        $node['ws-opts'] = $ws_opts;
                    }
                    if ($network === 'grpc' && $grpc_opts !== []) {
                        $node['grpc-opts'] = $grpc_opts;
                    }

                    break;
                default:
                    $node = [];
                    break;
            }

            if ($node === []) {
                continue;
            }

            $nodes[] = $node;

            foreach ($clash_group_indexes as $index) {
                if (isset($clash_group_config['proxy-groups'][$index])) {
                    $clash_group_config['proxy-groups'][$index]['proxies'][] = $node_raw->name;
                }
            }
        }

        $clash_nodes = [
            'proxies' => $nodes,
        ];

        foreach ($clash_group_indexes as $index) {
            if (isset($clash_group_config['proxy-groups'][$index]) && empty($clash_group_config['proxy-groups'][$index]['proxies'])) {
                $clash_group_config['proxy-groups'][$index]['proxies'] = ['DIRECT'];
            }
        }

        $nodeNames = [];
        foreach ($nodes as $n) {
            if (isset($n['name'])) {
                $nodeNames[] = (string) $n['name'];
            }
        }
        $clash_group_config['proxy-groups'] = self::applyRegionGroups($clash_group_config['proxy-groups'] ?? [], $nodeNames);

        return yaml_emit(
            array_merge($clash_config, $clash_nodes, $clash_group_config),
            YAML_UTF8_ENCODING
        );
    }

    /**
     * Add US/JP/SG/HK selector + url-test proxy groups and insert the selectors after the Auto group.
     *
     * @param list<array<string, mixed>> $groups
     * @param list<string>               $nodeNames
     *
     * @return list<array<string, mixed>>
     */
    public static function applyRegionGroups(array $groups, array $nodeNames): array
    {
        $regionNodes = self::collectRegionNodeNames($nodeNames);
        if ($regionNodes === [] || $groups === []) {
            return $groups;
        }

        $existingNames = [];
        $autoIndex = null;
        $autoTemplate = null;
        foreach ($groups as $idx => $group) {
            $name = (string) ($group['name'] ?? '');
            if ($name !== '') {
                $existingNames[] = $name;
            }
            if ($autoTemplate === null && ($group['type'] ?? '') === 'url-test') {
                $autoIndex = $idx;
                $autoTemplate = $group;
            }
        }

        $autoTag = (string) ($autoTemplate['name'] ?? '♻️ Auto');
        $autoUrl = (string) ($autoTemplate['url'] ?? 'http://cp.cloudflare.com/generate_204');
        $autoInterval = (int) ($autoTemplate['interval'] ?? 300);

        $regionTags = [];
        $selectorGroups = [];
        $autoGroups = [];
        foreach ($regionNodes as $code => $names) {
            $selectorName = self::PRIORITY_REGION_GROUPS[$code];
            $autoName = $selectorName . ' Auto';
            if (in_array($selectorName, $existingNames, true) || in_array($autoName, $existingNames, true)) {
                continue;
            }
            if (in_array($selectorName, $nodeNames, true) || in_array($autoName, $nodeNames, true)) {
                continue;
            }

            $regionTags[] = $selectorName;
            $selectorGroups[] = [
                'name' => $selectorName,
                'type' => 'select',
                'proxies' => array_merge([$autoName], $names),
            ];

            $autoGroup = [
                'name' => $autoName,
                'type' => 'url-test',
                'url' => $autoUrl,
                'interval' => $autoInterval,
                'proxies' => $names,
            ];
            if ($autoTemplate !== null) {
                foreach (['tolerance', 'lazy'] as $optKey) {
                    if (isset($autoTemplate[$optKey])) {
                        $autoGroup[$optKey] = $autoTemplate[$optKey];
                    }
                }
            }
            $autoGroups[] = $autoGroup;
        }

        if ($regionTags === []) {
            return $groups;
        }

        foreach ($groups as &$group) {
            if (($group['type'] ?? '') === 'select' && is_array($group['proxies'] ?? null)) {
                $group['proxies'] = self::insertAfterAutoTag($group['proxies'], $autoTag, $regionTags);
            }
        }
        unset($group);

        if ($autoIndex !== null) {
            array_splice($groups, $autoIndex + 1, 0, $selectorGroups);
        } else {
            $groups = array_merge($groups, $selectorGroups);
        }

        return array_merge($groups, $autoGroups);
    }
}
