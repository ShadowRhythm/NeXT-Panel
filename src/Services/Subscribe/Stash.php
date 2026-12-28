<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use App\Services\Subscribe;
use App\Utils\Tools;
use function array_merge;
use function array_values;
use function explode;
use function implode;
use function is_array;
use function is_numeric;
use function is_string;
use function preg_match;
use function strtoupper;
use function strtolower;
use function trim;
use function yaml_emit;
use const YAML_UTF8_ENCODING;

/**
 * Stash (iOS/macOS) YAML subscription adapter.
 *
 * Aligns node fields with Stash's own kernel (not Mihomo/Clash.Meta):
 *   - SS2022 uses hyphenated `udp-over-tcp`
 *   - Hysteria 2 uses `auth`, `up-speed`, `down-speed`
 *   - Filters out unsupported `GEOSITE`, desktop `PROCESS-NAME`, and non-country `GEOIP` rules
 *   - Omits desktop-only `tun`, `external-controller`, and `find-process-mode` blocks
 */
final class Stash extends Base
{
    public function getContent($user): string
    {
        $stash_config = is_array($_ENV['Stash_Config'] ?? null)
            ? $_ENV['Stash_Config']
            : self::buildDefaultConfig();

        $group_indexes = is_array($_ENV['Stash_Group_Indexes'] ?? null)
            ? $_ENV['Stash_Group_Indexes']
            : ($_ENV['Clash_Group_Indexes'] ?? []);

        $group_config = is_array($_ENV['Stash_Group_Config'] ?? null)
            ? $_ENV['Stash_Group_Config']
            : ($_ENV['Clash_Group_Config'] ?? []);

        if (is_array($group_config['rules'] ?? null)) {
            $group_config['rules'] = self::filterRules($group_config['rules']);
        }

        $nodes = [];
        $nodeNames = [];
        $nodes_raw = Subscribe::getUserNodes($user, false, true);

        foreach ($nodes_raw as $node_raw) {
            $node_custom_config = Tools::decodeCustomConfig($node_raw->custom_config);
            $node = self::buildProxy($user, $node_raw, $node_custom_config);

            if ($node === []) {
                continue;
            }

            $nodes[] = $node;
            $nodeNames[] = (string) $node['name'];

            foreach ($group_indexes as $index) {
                if (isset($group_config['proxy-groups'][$index]['proxies'])) {
                    $group_config['proxy-groups'][$index]['proxies'][] = $node['name'];
                }
            }
        }

        foreach ($group_indexes as $index) {
            if (isset($group_config['proxy-groups'][$index]) && empty($group_config['proxy-groups'][$index]['proxies'])) {
                $group_config['proxy-groups'][$index]['proxies'] = ['DIRECT'];
            }
        }

        $group_config['proxy-groups'] = Clash::applyRegionGroups($group_config['proxy-groups'] ?? [], $nodeNames);

        return yaml_emit(
            array_merge($stash_config, ['proxies' => $nodes], $group_config),
            YAML_UTF8_ENCODING
        );
    }

    /**
     * Build default Stash top-level config without desktop-only fields or geosite DNS policies.
     *
     * @return array<string, mixed>
     */
    public static function buildDefaultConfig(): array
    {
        return [
            'mode' => 'rule',
            'ipv6' => true,
            'log-level' => 'error',
            'dns' => [
                'enable' => true,
                'ipv6' => true,
                'enhanced-mode' => 'fake-ip',
                'fake-ip-range' => '198.18.0.1/16',
                'fake-ip-filter' => [
                    '*.lan',
                    '*.local',
                    '*.arpa',
                    '+.orb.local',
                    '+.ts.net',
                    'stun.*',
                    '+.stun.*',
                    'time.*.com',
                    'ntp.*.com',
                    '+.pool.ntp.org',
                    '+.msftconnecttest.com',
                    '+.msftncsi.com',
                    'msftconnecttest.com',
                    'msftncsi.com',
                    'localhost.ptlogin2.qq.com',
                ],
                'default-nameserver' => [
                    '223.5.5.5',
                    '119.29.29.29',
                ],
                'nameserver' => [
                    'https://223.5.5.5/dns-query',
                    'https://doh.pub/dns-query',
                ],
                'fallback' => [
                    'https://1.1.1.1/dns-query',
                    'https://8.8.8.8/dns-query',
                ],
                'fallback-filter' => [
                    'geoip' => true,
                    'geoip-code' => 'CN',
                ],
            ],
        ];
    }

    /**
     * Filter out rules unsupported by Stash (GEOSITE, PROCESS-NAME, non-ISO GEOIP like GEOIP,netflix).
     *
     * @param list<string> $rules
     *
     * @return list<string>
     */
    public static function filterRules(array $rules): array
    {
        $filtered = [];
        foreach ($rules as $rule) {
            if (! is_string($rule)) {
                continue;
            }
            $trimmed = trim($rule);
            if ($trimmed === '') {
                continue;
            }

            $parts = explode(',', $trimmed);
            $type = strtoupper(trim($parts[0]));

            if ($type === 'GEOSITE' || $type === 'PROCESS-NAME') {
                continue;
            }

            if ($type === 'GEOIP') {
                $target = strtoupper(trim($parts[1] ?? ''));
                if (preg_match('/^[A-Z]{2}$/', $target) !== 1) {
                    continue;
                }
                $parts[1] = $target;
                $trimmed = implode(',', $parts);
            }

            $filtered[] = $trimmed;
        }

        return array_values($filtered);
    }

    /**
     * Serialize a single node into Stash proxy YAML array format.
     *
     * @param array<string, mixed> $config
     *
     * @return array<string, mixed>
     */
    public static function buildProxy(object $user, object $node_raw, array $config): array
    {
        $server = trim((string) $node_raw->server, '[]');
        $name = (string) $node_raw->name;

        switch ((int) $node_raw->sort) {
            case 0:
                $node = [
                    'name' => $name,
                    'type' => 'ss',
                    'server' => $server,
                    'port' => (int) $user->port,
                    'password' => $user->passwd,
                    'cipher' => $user->method,
                    'udp' => (bool) ($config['udp'] ?? true),
                ];

                $plugin = $config['plugin'] ?? '';
                if (is_string($plugin) && $plugin !== '') {
                    $node['plugin'] = $plugin;
                    if (is_array($config['plugin_option'] ?? null) && $config['plugin_option'] !== []) {
                        $node['plugin-opts'] = $config['plugin_option'];
                    }
                }

                return $node;

            case 1:
                $port = (int) ($config['offset_port_user'] ?? ($config['offset_port_node'] ?? 443));
                $method = (string) ($config['method'] ?? '2022-blake3-aes-128-gcm');
                $user_pk = Tools::genSs2022UserPk($user->passwd, $method);

                if (! $user_pk) {
                    return [];
                }

                $server_key = (string) ($config['server_key'] ?? '');
                $node = [
                    'name' => $name,
                    'type' => 'ss',
                    'server' => $server,
                    'port' => $port,
                    'password' => $server_key === '' ? $user_pk : $server_key . ':' . $user_pk,
                    'cipher' => $method,
                    'udp' => (bool) ($config['udp'] ?? true),
                ];

                if (! empty($config['uot'])) {
                    $node['udp-over-tcp'] = true;
                }

                return $node;

            case 2:
                $port = (int) ($config['offset_port_user'] ?? ($config['offset_port_node'] ?? 443));
                $host = (string) ($config['host'] ?? ($config['sni'] ?? ''));
                $congestion = (string) ($config['congestion_control'] ?? 'bbr');

                $node = [
                    'name' => $name,
                    'type' => 'tuic',
                    'server' => $server,
                    'port' => $port,
                    'password' => $user->passwd,
                    'uuid' => $user->uuid,
                    'congestion-controller' => $congestion,
                    'reduce-rtt' => true,
                ];

                if ($host !== '') {
                    $node['sni'] = $host;
                }

                return $node;

            case 4:
                $port = (int) ($config['offset_port_user'] ?? ($config['offset_port_node'] ?? 443));
                $host = (string) ($config['host'] ?? ($config['sni'] ?? ''));
                $allow_insecure = (bool) ($config['allow_insecure'] ?? false);
                $up_mbps = self::parseMbps($config['up_mbps'] ?? ($config['up'] ?? ($config['up-speed'] ?? 0)));
                $down_mbps = self::parseMbps($config['down_mbps'] ?? ($config['down'] ?? ($config['down-speed'] ?? 0)));
                $obfs_type = (string) ($config['obfs'] ?? ($config['obfs_type'] ?? ''));
                $obfs_password = (string) ($config['obfs_password'] ?? ($config['obfs-password'] ?? ''));
                $ports = (string) ($config['ports'] ?? ($config['server_ports'] ?? ''));

                $node = [
                    'name' => $name,
                    'type' => 'hysteria2',
                    'server' => $server,
                    'port' => $port,
                    'auth' => $user->passwd,
                    'skip-cert-verify' => $allow_insecure,
                    'alpn' => ['h3'],
                ];

                if ($host !== '') {
                    $node['sni'] = $host;
                }
                if ($ports !== '') {
                    $node['ports'] = $ports;
                }
                if ($up_mbps > 0) {
                    $node['up-speed'] = $up_mbps;
                }
                if ($down_mbps > 0) {
                    $node['down-speed'] = $down_mbps;
                }
                if ($obfs_type !== '' && $obfs_password !== '') {
                    $node['obfs'] = $obfs_type;
                    $node['obfs-password'] = $obfs_password;
                }

                return $node;

            case 5:
                $port = (int) ($config['offset_port_user'] ?? ($config['offset_port_node'] ?? 443));
                $host = (string) ($config['host'] ?? ($config['sni'] ?? ''));
                $allow_insecure = (bool) ($config['allow_insecure'] ?? false);
                $udp = (bool) ($config['udp'] ?? true);
                $fp = (string) ($config['client_fingerprint'] ?? ($config['client-fingerprint'] ?? ($config['fp'] ?? '')));
                $alpn = self::parseAlpn($config['alpn'] ?? null);

                $node = [
                    'name' => $name,
                    'type' => 'anytls',
                    'server' => $server,
                    'port' => $port,
                    'password' => $user->passwd,
                    'skip-cert-verify' => $allow_insecure,
                    'udp' => $udp,
                ];

                if ($host !== '') {
                    $node['sni'] = $host;
                }
                if ($fp !== '') {
                    $node['client-fingerprint'] = $fp;
                }
                if ($alpn !== []) {
                    $node['alpn'] = $alpn;
                }

                return $node;

            case 11:
                $port = (int) ($config['offset_port_user'] ?? ($config['offset_port_node'] ?? 443));
                $security = (string) ($config['security'] ?? 'none');
                $encryption = (string) ($config['encryption'] ?? 'auto');
                $network = (string) ($config['network'] ?? 'tcp');
                if ($network === '') {
                    $network = 'tcp';
                }
                $host = (string) ($config['header']['request']['headers']['Host'][0] ?? ($config['host'] ?? ''));
                $allow_insecure = (bool) ($config['allow_insecure'] ?? false);
                $ws_opts = is_array($config['ws-opts'] ?? null)
                    ? $config['ws-opts']
                    : (is_array($config['ws_opts'] ?? null) ? $config['ws_opts'] : []);
                $h2_opts = is_array($config['h2-opts'] ?? null)
                    ? $config['h2-opts']
                    : (is_array($config['h2_opts'] ?? null) ? $config['h2_opts'] : []);
                $http_opts = is_array($config['http-opts'] ?? null)
                    ? $config['http-opts']
                    : (is_array($config['http_opts'] ?? null) ? $config['http_opts'] : []);
                $grpc_opts = is_array($config['grpc-opts'] ?? null)
                    ? $config['grpc-opts']
                    : (is_array($config['grpc_opts'] ?? null) ? $config['grpc_opts'] : []);

                if ($network === 'ws' || $network === 'httpupgrade') {
                    $resolvedPath = $config['header']['request']['path'][0] ?? $config['path'] ?? '/';
                    $ws_opts += [
                        'path' => (is_string($resolvedPath) && $resolvedPath !== '') ? $resolvedPath : '/',
                    ];
                    if ($host !== '') {
                        $headers = is_array($ws_opts['headers'] ?? null) ? $ws_opts['headers'] : [];
                        $hasHost = false;
                        foreach ($headers as $hk => $_hv) {
                            if (strtolower((string) $hk) === 'host') {
                                $hasHost = true;
                                break;
                            }
                        }
                        if (! $hasHost) {
                            $headers['Host'] = $host;
                        }
                        $ws_opts['headers'] = $headers;
                    }
                }
                if ($network === 'httpupgrade') {
                    $network = 'ws';
                    $ws_opts += ['v2ray-http-upgrade' => true];
                }
                if ($network === 'grpc' && ! empty($config['servicename'])) {
                    $grpc_opts += ['grpc-service-name' => $config['servicename']];
                }

                $node = [
                    'name' => $name,
                    'type' => 'vmess',
                    'server' => $server,
                    'port' => $port,
                    'uuid' => $user->uuid,
                    'alterId' => 0,
                    'cipher' => $encryption,
                    'udp' => (bool) ($config['udp'] ?? true),
                    'tls' => $security === 'tls',
                    'skip-cert-verify' => $allow_insecure,
                    'network' => $network,
                ];

                if ($host !== '') {
                    $node['servername'] = $host;
                }
                if ($network === 'ws' && $ws_opts !== []) {
                    $node['ws-opts'] = $ws_opts;
                }
                if ($network === 'h2' && $h2_opts !== []) {
                    $node['h2-opts'] = $h2_opts;
                }
                if ($network === 'http' && $http_opts !== []) {
                    $node['http-opts'] = $http_opts;
                }
                if ($network === 'grpc' && $grpc_opts !== []) {
                    $node['grpc-opts'] = $grpc_opts;
                }

                return $node;

            case 14:
                $port = (int) ($config['offset_port_user'] ?? ($config['offset_port_node'] ?? 443));
                $network = (string) ($config['network'] ?? 'tcp');
                if ($network === '') {
                    $network = 'tcp';
                }
                $host = (string) ($config['host'] ?? ($config['sni'] ?? ''));
                $allow_insecure = (bool) ($config['allow_insecure'] ?? false);
                $ws_opts = is_array($config['ws-opts'] ?? null)
                    ? $config['ws-opts']
                    : (is_array($config['ws_opts'] ?? null) ? $config['ws_opts'] : []);
                $grpc_opts = is_array($config['grpc-opts'] ?? null)
                    ? $config['grpc-opts']
                    : (is_array($config['grpc_opts'] ?? null) ? $config['grpc_opts'] : []);

                if ($network === 'ws' || $network === 'httpupgrade') {
                    $resolvedPath = $config['header']['request']['path'][0] ?? $config['path'] ?? '/';
                    $ws_opts += [
                        'path' => (is_string($resolvedPath) && $resolvedPath !== '') ? $resolvedPath : '/',
                    ];
                    if ($host !== '') {
                        $headers = is_array($ws_opts['headers'] ?? null) ? $ws_opts['headers'] : [];
                        $hasHost = false;
                        foreach ($headers as $hk => $_hv) {
                            if (strtolower((string) $hk) === 'host') {
                                $hasHost = true;
                                break;
                            }
                        }
                        if (! $hasHost) {
                            $headers['Host'] = $host;
                        }
                        $ws_opts['headers'] = $headers;
                    }
                }
                if ($network === 'httpupgrade') {
                    $network = 'ws';
                    $ws_opts += ['v2ray-http-upgrade' => true];
                }
                if ($network === 'grpc' && ! empty($config['servicename'])) {
                    $grpc_opts += ['grpc-service-name' => $config['servicename']];
                }

                $node = [
                    'name' => $name,
                    'type' => 'trojan',
                    'server' => $server,
                    'port' => $port,
                    'password' => $user->uuid,
                    'network' => $network,
                    'udp' => (bool) ($config['udp'] ?? true),
                    'skip-cert-verify' => $allow_insecure,
                ];

                if ($host !== '') {
                    $node['sni'] = $host;
                }
                if ($network === 'ws' && $ws_opts !== []) {
                    $node['ws-opts'] = $ws_opts;
                }
                if ($network === 'grpc' && $grpc_opts !== []) {
                    $node['grpc-opts'] = $grpc_opts;
                }

                return $node;

            case 15:
                $vless = self::parseVlessConfig($config);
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
                    'name' => $name,
                    'type' => 'vless',
                    'server' => $server,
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

                return $node;

            default:
                return [];
        }
    }

    private static function parseMbps(mixed $value): int
    {
        if (is_numeric($value)) {
            return (int) $value;
        }
        if (is_string($value) && preg_match('/(\d+)/', $value, $matches) === 1) {
            return (int) $matches[1];
        }

        return 0;
    }
}
