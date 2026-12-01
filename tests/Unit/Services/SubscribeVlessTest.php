<?php

declare(strict_types=1);

namespace Tests\Unit\Services;

use App\Services\Subscribe\VLESS;
use PHPUnit\Framework\TestCase;
use function parse_str;
use function parse_url;
use function trim;

final class SubscribeVlessTest extends TestCase
{
    public function testBuildsVlessXtlsVisionUriWithoutDefaultFingerprint(): void
    {
        $user = (object) ['uuid' => 'b831381d-6324-4d53-ad4f-8cda48b30811'];
        $node = (object) ['server' => 'node.example.com', 'name' => 'US Vision'];

        $uri = trim(VLESS::buildUri($user, $node, [
            'offset_port_node' => 443,
            'host' => 'node.example.com',
            'network' => 'tcp',
            'security' => 'tls',
            'flow' => 'xtls-rprx-vision',
        ]));

        self::assertStringStartsWith('vless://b831381d-6324-4d53-ad4f-8cda48b30811@node.example.com:443?', $uri);
        self::assertStringEndsWith('#US%20Vision', $uri);

        $parts = parse_url($uri);
        parse_str($parts['query'] ?? '', $query);

        self::assertSame('none', $query['encryption'] ?? null);
        self::assertSame('tls', $query['security'] ?? null);
        self::assertSame('tcp', $query['type'] ?? null);
        self::assertSame('xtls-rprx-vision', $query['flow'] ?? null);
        self::assertSame('node.example.com', $query['sni'] ?? null);
        self::assertArrayNotHasKey('fp', $query);
        self::assertArrayNotHasKey('pbk', $query);
    }

    public function testBuildsVlessRealityVisionUriWithDefaultChromeAndFpOverride(): void
    {
        $user = (object) ['uuid' => 'b831381d-6324-4d53-ad4f-8cda48b30811'];
        $node = (object) ['server' => '2001:db8::1', 'name' => 'JP Reality'];

        $uriDefaultFp = trim(VLESS::buildUri($user, $node, [
            'offset_port_node' => 443,
            'host' => 'www.microsoft.com',
            'network' => 'tcp',
            'security' => 'reality',
            'flow' => 'xtls-rprx-vision',
            'public_key' => 'test-public-key',
            'short_id' => '6ba85179e30d4fc2',
        ]));

        self::assertStringStartsWith('vless://b831381d-6324-4d53-ad4f-8cda48b30811@[2001:db8::1]:443?', $uriDefaultFp);

        $parts = parse_url($uriDefaultFp);
        parse_str($parts['query'] ?? '', $query);

        self::assertSame('reality', $query['security'] ?? null);
        self::assertSame('xtls-rprx-vision', $query['flow'] ?? null);
        self::assertSame('www.microsoft.com', $query['sni'] ?? null);
        self::assertSame('chrome', $query['fp'] ?? null);
        self::assertSame('test-public-key', $query['pbk'] ?? null);
        self::assertSame('6ba85179e30d4fc2', $query['sid'] ?? null);
        self::assertArrayNotHasKey('allowInsecure', $query);

        $uriOverrideFp = trim(VLESS::buildUri($user, $node, [
            'offset_port_node' => 443,
            'host' => 'www.microsoft.com',
            'security' => 'reality',
            'flow' => 'xtls-rprx-vision',
            'fp' => 'firefox',
            'reality_opts' => [
                'public_key' => 'nested-pbk',
                'short_id' => 'abcd',
            ],
        ]));

        $overrideParts = parse_url($uriOverrideFp);
        parse_str($overrideParts['query'] ?? '', $overrideQuery);

        self::assertSame('firefox', $overrideQuery['fp'] ?? null);
        self::assertSame('nested-pbk', $overrideQuery['pbk'] ?? null);
        self::assertSame('abcd', $overrideQuery['sid'] ?? null);
    }
}
