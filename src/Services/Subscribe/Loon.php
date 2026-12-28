<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use App\Services\Subscribe;
use App\Utils\Tools;
use function array_values;
use function explode;
use function implode;
use function is_array;
use function is_numeric;
use function is_string;
use function preg_match;
use function str_contains;
use function str_replace;
use function strtolower;
use function strtoupper;
use function trim;
use const PHP_EOL;

/**
 * Loon (iOS) native INI profile subscription adapter.
 *
 * Emits [General], [Proxy], [Proxy Group], and [Rule] sections.
 * Supports Shadowsocks, SS2022, Hysteria2, AnyTLS, VMess, Trojan, and VLESS.
 */
final class Loon extends Base
{
    public function getContent($user): string
    {
        $loon_config = is_array($_ENV['Loon_Config'] ?? null) ? $_ENV['Loon_Config'] : [];
        $group_indexes = is_array($loon_config['group_indexes'] ?? null)
            ? $loon_config['group_indexes']
            : ($_ENV['Clash_Group_Indexes'] ?? []);
        $base_groups = is_array($loon_config['proxy-groups'] ?? null)
            ? $loon_config['proxy-groups']
            : ($_ENV['Clash_Group_Config']['proxy-groups'] ?? []);
        $base_rules = is_array($loon_config['rules'] ?? null)
            ? $loon_config['rules']
            : ($_ENV['Clash_Group_Config']['rules'] ?? []);

        $proxyLines = [];
        $nodeNames = [];
        $nodes_raw = Subscribe::getUserNodes($user, false, true);

        foreach ($nodes_raw as $node_raw) {
            $node_custom_config = Tools::decodeCustomConfig($node_raw->custom_config);
            $line = self::buildProxyLine($user, $node_raw, $node_custom_config);

            if ($line === '') {
                continue;
            }

            $safeName = self::sanitizeName((string) $node_raw->name);
            $proxyLines[] = $line;
            $nodeNames[] = $safeName;

            foreach ($group_indexes as $index) {
                if (isset($base_groups[$index]['proxies'])) {
                    $base_groups[$index]['proxies'][] = $safeName;
                }
            }
        }

        foreach ($group_indexes as $index) {
            if (isset($base_groups[$index]) && empty($base_groups[$index]['proxies'])) {
                $base_groups[$index]['proxies'] = ['DIRECT'];
            }
        }

        $groups = Clash::applyRegionGroups($base_groups, $nodeNames);
        $groupLines = self::buildGroupLines($groups);
        $ruleLines = self::convertRules($base_rules);

        $generalLines = is_array($loon_config['general'] ?? null)
            ? $loon_config['general']
            : [
                'ipv6 = true',
                'skip-proxy = 192.168.0.0/16, 10.0.0.0/8, 172.16.0.0/12, localhost, *.local',
                'dns-server = 223.5.5.5, 119.29.29.29, 1.1.1.1, 8.8.8.8',
                'proxy-test-url = http://cp.cloudflare.com/generate_204',
                'test-timeout = 3',
            ];

        $sections = [
            implode(PHP_EOL, self::prefixHeader('[General]', $generalLines)),
            implode(PHP_EOL, self::prefixHeader('[Proxy]', $proxyLines)),
            implode(PHP_EOL, self::prefixHeader('[Proxy Group]', $groupLines)),
            implode(PHP_EOL, self::prefixHeader('[Rule]', $ruleLines)),
        ];

        return implode(PHP_EOL . PHP_EOL, $sections) . PHP_EOL;
    }

    /**
     * Build a single Loon [Proxy] line. Returns '' for unsupported protocols/transports.
     *
     * @param array<string, mixed> $config
     */
    public static function buildProxyLine(object $user, object $node_raw, array $config): string
    {
        $name = self::sanitizeName((string) $node_raw->name);
        $server = trim((string) $node_raw->server, '[]');

        switch ((int) $node_raw->sort) {
            case 0:
                $port = (int) $user->port;
                $cipher = (string) $user->method;
                $password = self::escapeQuoted((string) $user->passwd);
                $udp = ($config['udp'] ?? true) ? 'true' : 'false';
                $parts = [
                    "Shadowsocks, {$server}, {$port}, {$cipher}, \"{$password}\"",
                    "udp={$udp}",
                ];

                $plugin = (string) ($config['plugin'] ?? '');
                $pluginOpts = is_array($config['plugin_option'] ?? null) ? $config['plugin_option'] : [];
                if (($plugin === 'obfs-local' || $plugin === 'simple-obfs') && ! empty($pluginOpts['obfs'])) {
                    $parts[] = 'obfs-name=' . $pluginOpts['obfs'];
                    if (! empty($pluginOpts['obfs-host'])) {
                        $parts[] = 'obfs-host=' . $pluginOpts['obfs-host'];
                    }
                }

                return $name . ' = ' . implode(', ', $parts);

            case 1:
                $port = (int) ($config['offset_port_user'] ?? ($config['offset_port_node'] ?? 443));
                $method = (string) ($config['method'] ?? '2022-blake3-aes-128-gcm');
                $user_pk = Tools::genSs2022UserPk($user->passwd, $method);
                if (! $user_pk) {
                    return '';
                }
                $server_key = (string) ($config['server_key'] ?? '');
                $password = self::escapeQuoted($server_key === '' ? $user_pk : $server_key . ':' . $user_pk);
                $udp = ($config['udp'] ?? true) ? 'true' : 'false';

                return "{$name} = Shadowsocks, {$server}, {$port}, {$method}, \"{$password}\", udp={$udp}";

            case 4:
                $port = (int) ($config['offset_port_user'] ?? ($config['offset_port_node'] ?? 443));
                $password = self::escapeQuoted((string) $user->passwd);
                $host = (string) ($config['host'] ?? ($config['sni'] ?? ''));
                $allow_insecure = ! empty($config['allow_insecure']) ? 'true' : 'false';
                $down_mbps = self::parseMbps($config['down_mbps'] ?? ($config['down'] ?? ($config['down-speed'] ?? 0)));
                $obfs_type = strtolower((string) ($config['obfs'] ?? ($config['obfs_type'] ?? '')));
                $obfs_password = (string) ($config['obfs_password'] ?? ($config['obfs-password'] ?? ''));

                $parts = [
                    "Hysteria2, {$server}, {$port}, \"{$password}\"",
                    "skip-cert-verify={$allow_insecure}",
                    'udp=true',
                ];
                if ($host !== '') {
                    $parts[] = 'sni=' . $host;
                }
                if ($down_mbps > 0) {
                    $parts[] = 'download-bandwidth=' . $down_mbps;
                }
                if ($obfs_type === 'salamander' && $obfs_password !== '') {
                    $parts[] = 'salamander-password=' . str_replace(["\r", "\n"], '', $obfs_password);
                }

                return $name . ' = ' . implode(', ', $parts);

            case 5:
                $port = (int) ($config['offset_port_user'] ?? ($config['offset_port_node'] ?? 443));
                $password = self::escapeQuoted((string) $user->passwd);
                $host = (string) ($config['host'] ?? ($config['sni'] ?? ''));
                $allow_insecure = ! empty($config['allow_insecure']) ? 'true' : 'false';
                $udp = ($config['udp'] ?? true) ? 'true' : 'false';

                $parts = [
                    "AnyTLS, {$server}, {$port}, \"{$password}\"",
                    "skip-cert-verify={$allow_insecure}",
                    "udp={$udp}",
                ];
                if ($host !== '') {
                    $parts[] = 'sni=' . $host;
                }

                return $name . ' = ' . implode(', ', $parts);

            case 11:
                $port = (int) ($config['offset_port_user'] ?? ($config['offset_port_node'] ?? 443));
                $security = (string) ($config['security'] ?? 'none');
                $encryption = (string) ($config['encryption'] ?? 'auto');
                $network = strtolower((string) ($config['network'] ?? 'tcp'));
                if ($network === '') {
                    $network = 'tcp';
                }
                if ($network !== 'tcp' && $network !== 'ws') {
                    return '';
                }
                $ws_opts = is_array($config['ws-opts'] ?? null)
                    ? $config['ws-opts']
                    : (is_array($config['ws_opts'] ?? null) ? $config['ws_opts'] : []);
                $ws_headers = is_array($ws_opts['headers'] ?? null) ? $ws_opts['headers'] : [];
                $host = (string) ($config['header']['request']['headers']['Host'][0]
                    ?? $ws_headers['Host']
                    ?? $ws_headers['host']
                    ?? $config['host']
                    ?? '');
                $path = (string) ($config['header']['request']['path'][0]
                    ?? $ws_opts['path']
                    ?? $config['path']
                    ?? '/');
                $allow_insecure = ! empty($config['allow_insecure']) ? 'true' : 'false';
                $tls = $security === 'tls' ? 'true' : 'false';
                $udp = ($config['udp'] ?? true) ? 'true' : 'false';
                $uuid = self::escapeQuoted((string) $user->uuid);

                $parts = [
                    "vmess, {$server}, {$port}, {$encryption}, \"{$uuid}\"",
                    "transport={$network}",
                    "over-tls={$tls}",
                    "skip-cert-verify={$allow_insecure}",
                    'alterId=0',
                    "udp={$udp}",
                ];
                if ($host !== '' && $tls === 'true') {
                    $parts[] = 'tls-name=' . $host;
                }
                if ($network === 'ws') {
                    $parts[] = 'path=' . ($path !== '' ? $path : '/');
                    if ($host !== '') {
                        $parts[] = 'host=' . $host;
                    }
                }

                return $name . ' = ' . implode(', ', $parts);

            case 14:
                $port = (int) ($config['offset_port_user'] ?? ($config['offset_port_node'] ?? 443));
                $network = strtolower((string) ($config['network'] ?? 'tcp'));
                if ($network === '') {
                    $network = 'tcp';
                }
                if ($network !== 'tcp' && $network !== 'ws') {
                    return '';
                }
                $ws_opts = is_array($config['ws-opts'] ?? null)
                    ? $config['ws-opts']
                    : (is_array($config['ws_opts'] ?? null) ? $config['ws_opts'] : []);
                $ws_headers = is_array($ws_opts['headers'] ?? null) ? $ws_opts['headers'] : [];
                $host = (string) ($config['header']['request']['headers']['Host'][0]
                    ?? $ws_headers['Host']
                    ?? $ws_headers['host']
                    ?? $config['host']
                    ?? $config['sni']
                    ?? '');
                $path = (string) ($config['header']['request']['path'][0]
                    ?? $ws_opts['path']
                    ?? $config['path']
                    ?? '/');
                $allow_insecure = ! empty($config['allow_insecure']) ? 'true' : 'false';
                $udp = ($config['udp'] ?? true) ? 'true' : 'false';
                $password = self::escapeQuoted((string) $user->uuid);

                $parts = [
                    "Trojan, {$server}, {$port}, \"{$password}\"",
                    "skip-cert-verify={$allow_insecure}",
                    "udp={$udp}",
                ];
                if ($host !== '') {
                    $parts[] = 'tls-name=' . $host;
                }
                if ($network === 'ws') {
                    $parts[] = 'transport=ws';
                    $parts[] = 'path=' . ($path !== '' ? $path : '/');
                    if ($host !== '') {
                        $parts[] = 'host=' . $host;
                    }
                }

                return $name . ' = ' . implode(', ', $parts);

            case 15:
                $vless = self::parseVlessConfig($config);
                $network = strtolower($vless['network']);
                if ($network !== 'tcp' && $network !== 'ws' && $network !== 'grpc') {
                    return '';
                }
                $uuid = self::escapeQuoted((string) $user->uuid);
                $tls = ($vless['security'] === 'tls' || $vless['security'] === 'reality') ? 'true' : 'false';
                $udp = $vless['udp'] ? 'true' : 'false';

                $parts = [
                    "VLESS, {$server}, {$vless['port']}, \"{$uuid}\"",
                    "transport={$network}",
                    "over-tls={$tls}",
                    "udp={$udp}",
                ];
                if ($vless['flow'] !== '') {
                    $parts[] = 'flow=' . $vless['flow'];
                }
                if ($vless['host'] !== '') {
                    $parts[] = 'tls-name=' . $vless['host'];
                }
                if ($vless['security'] === 'reality') {
                    if ($vless['public_key'] !== '') {
                        $parts[] = 'public-key="' . self::escapeQuoted($vless['public_key']) . '"';
                    }
                    if ($vless['short_id'] !== '') {
                        $parts[] = 'short-id="' . self::escapeQuoted($vless['short_id']) . '"';
                    }
                } elseif ($vless['security'] === 'tls') {
                    $parts[] = 'skip-cert-verify=' . ($vless['allow_insecure'] ? 'true' : 'false');
                }
                if ($network === 'ws') {
                    $parts[] = 'path=' . ($vless['path'] !== '' ? $vless['path'] : '/');
                    if ($vless['host'] !== '') {
                        $parts[] = 'host=' . $vless['host'];
                    }
                } elseif ($network === 'grpc' && $vless['service_name'] !== '') {
                    $parts[] = 'grpc-service-name=' . $vless['service_name'];
                }

                return $name . ' = ' . implode(', ', $parts);

            default:
                return '';
        }
    }

    /**
     * Format Clash-style proxy group definitions into Loon [Proxy Group] lines.
     *
     * @param list<array<string, mixed>> $groups
     *
     * @return list<string>
     */
    public static function buildGroupLines(array $groups): array
    {
        $lines = [];
        foreach ($groups as $group) {
            $name = self::sanitizeName((string) ($group['name'] ?? ''));
            $type = strtolower((string) ($group['type'] ?? 'select'));
            $proxies = is_array($group['proxies'] ?? null) ? $group['proxies'] : [];
            if ($name === '' || $proxies === []) {
                continue;
            }

            $members = [];
            foreach ($proxies as $member) {
                $safeMember = self::sanitizeName((string) $member);
                if ($safeMember !== '') {
                    $members[] = $safeMember;
                }
            }
            if ($members === []) {
                continue;
            }

            $parts = [$type, implode(', ', $members)];
            if ($type === 'url-test' || $type === 'fallback' || $type === 'load-balance') {
                $url = (string) ($group['url'] ?? 'http://cp.cloudflare.com/generate_204');
                $interval = (int) ($group['interval'] ?? 300);
                $parts[] = 'url = ' . $url;
                $parts[] = 'interval = ' . $interval;
            }

            $lines[] = $name . ' = ' . implode(', ', $parts);
        }

        return $lines;
    }

    /**
     * Convert Clash-style rules into Loon [Rule] lines.
     *
     * @param list<string> $rules
     *
     * @return list<string>
     */
    public static function convertRules(array $rules): array
    {
        $converted = [];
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

            if ($type === 'MATCH') {
                $policy = self::sanitizeName((string) ($parts[1] ?? 'DIRECT'));
                $converted[] = 'FINAL,' . $policy;
                continue;
            }

            if ($type === 'GEOIP') {
                $country = strtoupper(trim($parts[1] ?? ''));
                if (preg_match('/^[A-Z]{2}$/', $country) !== 1) {
                    continue;
                }
                $parts[1] = $country;
            }

            $converted[] = implode(',', $parts);
        }

        return array_values($converted);
    }

    public static function sanitizeName(string $name): string
    {
        $cleaned = str_replace([',', '=', "\r", "\n"], [' ', ' ', '', ''], $name);
        while (str_contains($cleaned, '  ')) {
            $cleaned = str_replace('  ', ' ', $cleaned);
        }

        return trim($cleaned);
    }

    private static function escapeQuoted(string $value): string
    {
        $value = str_replace(["\r", "\n"], '', $value);

        return str_replace(['\\', '"'], ['\\\\', '\\"'], $value);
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

    /**
     * @param list<string> $lines
     *
     * @return list<string>
     */
    private static function prefixHeader(string $header, array $lines): array
    {
        $out = [$header];
        foreach ($lines as $line) {
            $out[] = $line;
        }

        return $out;
    }
}
