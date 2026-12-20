<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use App\Controllers\User\ServerController;
use function array_filter;
use function array_map;
use function array_merge;
use function array_search;
use function array_splice;
use function array_values;
use function explode;
use function filter_var;
use function in_array;
use function is_array;
use function is_string;
use function trim;
use const FILTER_FLAG_IPV6;
use const FILTER_VALIDATE_IP;

abstract class Base
{
    /**
     * Priority regions that get dedicated selector + url-test groups (in display order).
     *
     * @var array<string, string>
     */
    protected const PRIORITY_REGION_GROUPS = [
        'US' => '🇺🇸 US',
        'JP' => '🇯🇵 JP',
        'SG' => '🇸🇬 SG',
        'HK' => '🇭🇰 HK',
    ];

    abstract public function getContent($user): string;

    /**
     * Group proxy node names by priority region (US, JP, SG, HK), omitting empty regions.
     *
     * @param list<string> $nodeNames
     *
     * @return array<string, list<string>>
     */
    protected static function collectRegionNodeNames(array $nodeNames): array
    {
        $grouped = [];
        foreach (self::PRIORITY_REGION_GROUPS as $code => $_label) {
            $grouped[$code] = [];
        }

        foreach ($nodeNames as $name) {
            $code = ServerController::resolveNodeCountry($name)['code'];
            if (isset($grouped[$code])) {
                $grouped[$code][] = $name;
            }
        }

        return array_filter($grouped, static fn (array $names): bool => $names !== []);
    }

    /**
     * Insert region group names immediately after the auto url-test entry in a selector group.
     *
     * @param list<string> $members
     * @param list<string> $regionTags
     *
     * @return list<string>
     */
    protected static function insertAfterAutoTag(array $members, string $autoTag, array $regionTags): array
    {
        $pos = array_search($autoTag, $members, true);
        if ($pos === false || $regionTags === []) {
            return $members;
        }

        $toInsert = [];
        foreach ($regionTags as $tag) {
            if (! in_array($tag, $members, true)) {
                $toInsert[] = $tag;
            }
        }

        if ($toInsert !== []) {
            array_splice($members, $pos + 1, 0, $toInsert);
        }

        return $members;
    }

    /**
     * Format a server address for RFC 3986 URI authority (wrapping IPv6 in brackets).
     */
    protected static function formatUriHost(string $server): string
    {
        $raw_server = trim($server);
        $unbracketed = trim($raw_server, '[]');

        return filter_var($unbracketed, FILTER_VALIDATE_IP, FILTER_FLAG_IPV6)
            ? '[' . $unbracketed . ']'
            : $raw_server;
    }

    /**
     * Normalize custom_config ALPN values (array or comma-separated string) into a list.
     *
     * @return list<string>
     */
    protected static function parseAlpn(mixed $alpn): array
    {
        if (is_array($alpn)) {
            $list = array_map(static fn ($item): string => trim((string) $item), $alpn);

            return array_values(array_filter($list, static fn (string $item): bool => $item !== ''));
        }

        if (is_string($alpn) && $alpn !== '') {
            $list = array_map('trim', explode(',', $alpn));

            return array_values(array_filter($list, static fn (string $item): bool => $item !== ''));
        }

        return [];
    }

    /**
     * Parse VLESS (sort=15) custom_config fields once for all subscription formats.
     *
     * @param array<string, mixed> $config
     *
     * @return array<string, mixed>
     */
    protected static function parseVlessConfig(array $config): array
    {
        $port = (int) ($config['offset_port_user'] ?? ($config['offset_port_node'] ?? 443));
        $network = (string) ($config['network'] ?? 'tcp');
        if ($network === '') {
            $network = 'tcp';
        }
        $flow = (string) ($config['flow'] ?? '');
        $reality_opts = is_array($config['reality_opts'] ?? null)
            ? $config['reality_opts']
            : (is_array($config['reality-opts'] ?? null) ? $config['reality-opts'] : []);
        $public_key = (string) ($reality_opts['public_key'] ?? ($reality_opts['public-key'] ?? ($config['public_key'] ?? ($config['pbk'] ?? ''))));
        $short_id = (string) ($reality_opts['short_id'] ?? ($reality_opts['short-id'] ?? ($config['short_id'] ?? ($config['sid'] ?? ''))));

        $ws_opts = is_array($config['ws-opts'] ?? null)
            ? $config['ws-opts']
            : (is_array($config['ws_opts'] ?? null) ? $config['ws_opts'] : []);
        $ws_headers = is_array($ws_opts['headers'] ?? null) ? $ws_opts['headers'] : [];
        $grpc_opts = is_array($config['grpc-opts'] ?? null)
            ? $config['grpc-opts']
            : (is_array($config['grpc_opts'] ?? null) ? $config['grpc_opts'] : []);

        $host = (string) ($config['header']['request']['headers']['Host'][0] ??
            ($ws_headers['Host'] ??
            ($ws_headers['host'] ??
            ($config['host'] ??
            ($config['sni'] ??
            ($config['servername'] ?? ''))))));
        $path = (string) ($config['header']['request']['path'][0] ?? ($ws_opts['path'] ?? ($config['path'] ?? '')));
        $service_name = (string) ($config['servicename'] ?? ($grpc_opts['grpc-service-name'] ?? ($grpc_opts['grpc_service_name'] ?? '')));

        $security = (string) ($config['security'] ?? '');
        if ($security === '') {
            if ($public_key !== '') {
                $security = 'reality';
            } elseif ($flow !== '' || ! empty($config['tls']) || $host !== '') {
                $security = 'tls';
            } else {
                $security = 'none';
            }
        }

        $fp = (string) ($config['client_fingerprint'] ?? ($config['client-fingerprint'] ?? ($config['fp'] ?? '')));
        if ($security === 'reality' && $fp === '') {
            $fp = 'chrome';
        }

        $headers = $config['header']['request']['headers'] ?? $ws_headers;
        if (! is_array($headers)) {
            $headers = [];
        }
        if ($host !== '' && ! isset($headers['Host']) && ! isset($headers['host'])) {
            $headers['Host'] = $host;
        }
        $clean_headers = [];
        foreach ($headers as $hk => $hv) {
            $clean_headers[(string) $hk] = is_array($hv) ? (string) ($hv[0] ?? '') : (string) $hv;
        }

        return [
            'port' => $port,
            'network' => $network,
            'flow' => $flow,
            'security' => $security,
            'host' => $host,
            'fp' => $fp,
            'alpn' => self::parseAlpn($config['alpn'] ?? null),
            'allow_insecure' => $security !== 'reality' && (bool) ($config['allow_insecure'] ?? false),
            'udp' => (bool) ($config['udp'] ?? true),
            'public_key' => $public_key,
            'short_id' => $short_id,
            'path' => $path,
            'service_name' => $service_name,
            'headers' => $clean_headers,
            'ws_opts' => $ws_opts,
            'grpc_opts' => $grpc_opts,
        ];
    }
}
