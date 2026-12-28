<?php

declare(strict_types=1);

namespace Tests\Unit\Services;

use App\Services\Subscribe\Loon;
use App\Services\Subscribe\Stash;
use PHPUnit\Framework\TestCase;

final class SubscribeStashLoonTest extends TestCase
{
    public function testStashHysteria2UsesAuthAndSpeedFields(): void
    {
        $user = (object) ['passwd' => 'hy2-secret', 'uuid' => 'u-1', 'port' => 8388, 'method' => 'aes-128-gcm'];
        $node = (object) ['sort' => 4, 'server' => 'hy2.example.com', 'name' => 'JP HY2'];

        $proxy = Stash::buildProxy($user, $node, [
            'offset_port_node' => 443,
            'host' => 'hy2.example.com',
            'up' => '50 Mbps',
            'down' => '200 Mbps',
            'obfs' => 'salamander',
            'obfs-password' => 'obfs-pass',
        ]);

        self::assertSame('hysteria2', $proxy['type']);
        self::assertSame('hy2-secret', $proxy['auth']);
        self::assertArrayNotHasKey('password', $proxy);
        self::assertSame(50, $proxy['up-speed']);
        self::assertSame(200, $proxy['down-speed']);
        self::assertArrayNotHasKey('up', $proxy);
        self::assertArrayNotHasKey('down', $proxy);
        self::assertSame('salamander', $proxy['obfs']);
        self::assertSame('obfs-pass', $proxy['obfs-password']);
    }

    public function testStashFiltersUnsupportedRulesAndPreservesIsoGeoip(): void
    {
        $rules = [
            'GEOSITE,cn,🎯 Direct',
            'GEOIP,netflix,🎥 Netflix',
            'PROCESS-NAME,com.tencent.ibg.joox,🇭🇰 HK Media',
            'DOMAIN-SUFFIX,openai.com,♾️ AI',
            'GEOIP,cn,🎯 Direct,no-resolve',
            'MATCH,🐟 Final',
        ];

        self::assertSame([
            'DOMAIN-SUFFIX,openai.com,♾️ AI',
            'GEOIP,CN,🎯 Direct,no-resolve',
            'MATCH,🐟 Final',
        ], Stash::filterRules($rules));
    }

    public function testStashSs2022UsesHyphenatedUdpOverTcp(): void
    {
        $user = (object) ['passwd' => 'dGVzdHBhc3N3ZA==', 'uuid' => 'u-1', 'port' => 8388, 'method' => 'aes-128-gcm'];
        $node = (object) ['sort' => 1, 'server' => 'ss.example.com', 'name' => 'US SS2022'];

        $proxy = Stash::buildProxy($user, $node, [
            'offset_port_node' => 8443,
            'method' => '2022-blake3-aes-128-gcm',
            'uot' => true,
        ]);

        self::assertSame('ss', $proxy['type']);
        self::assertTrue($proxy['udp-over-tcp']);
        self::assertArrayNotHasKey('udp_over_tcp', $proxy);
    }

    public function testLoonBuildsProxyLinesAndSanitizesNames(): void
    {
        $user = (object) ['passwd' => 'secret-pass', 'uuid' => 'b831381d-6324-4d53-ad4f-8cda48b30811', 'port' => 8388, 'method' => 'aes-128-gcm'];

        $hy2 = Loon::buildProxyLine(
            $user,
            (object) ['sort' => 4, 'server' => 'hy2.example.com', 'name' => 'US, HY2=1'],
            ['offset_port_node' => 443, 'host' => 'hy2.example.com', 'down' => 200]
        );
        self::assertStringStartsWith('US HY2 1 = Hysteria2, hy2.example.com, 443, "secret-pass"', $hy2);
        self::assertStringContainsString('download-bandwidth=200', $hy2);

        $vless = Loon::buildProxyLine(
            $user,
            (object) ['sort' => 15, 'server' => 'vless.example.com', 'name' => 'JP Reality'],
            [
                'offset_port_node' => 443,
                'host' => 'www.microsoft.com',
                'security' => 'reality',
                'flow' => 'xtls-rprx-vision',
                'public_key' => 'pubkey123',
                'short_id' => 'abcd',
            ]
        );
        self::assertStringStartsWith('JP Reality = VLESS, vless.example.com, 443,', $vless);
        self::assertStringContainsString('flow=xtls-rprx-vision', $vless);
        self::assertStringContainsString('public-key="pubkey123"', $vless);
        self::assertStringContainsString('short-id="abcd"', $vless);
    }

    public function testLoonConvertsRulesToFinalAndDropsGeosite(): void
    {
        $rules = [
            'GEOSITE,netflix,🎥 Netflix',
            'GEOIP,netflix,🎥 Netflix',
            'PROCESS-NAME,foo,DIRECT',
            'DOMAIN-SUFFIX,google.com,🔰 Select',
            'GEOIP,cn,🎯 Direct,no-resolve',
            'MATCH,🐟 Final',
        ];

        self::assertSame([
            'DOMAIN-SUFFIX,google.com,🔰 Select',
            'GEOIP,CN,🎯 Direct,no-resolve',
            'FINAL,🐟 Final',
        ], Loon::convertRules($rules));
    }

    public function testLoonBuildsGroupLines(): void
    {
        $lines = Loon::buildGroupLines([
            ['name' => '🔰 Select', 'type' => 'select', 'proxies' => ['♻️ Auto', 'US, 1']],
            ['name' => '♻️ Auto', 'type' => 'url-test', 'url' => 'http://cp.cloudflare.com/generate_204', 'interval' => 300, 'proxies' => ['US, 1']],
        ]);

        self::assertSame([
            '🔰 Select = select, ♻️ Auto, US 1',
            '♻️ Auto = url-test, US 1, url = http://cp.cloudflare.com/generate_204, interval = 300',
        ], $lines);
    }
}
