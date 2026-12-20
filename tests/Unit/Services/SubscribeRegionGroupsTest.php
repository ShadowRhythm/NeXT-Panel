<?php

declare(strict_types=1);

use App\Services\Subscribe\Clash;
use App\Services\Subscribe\SingBox;

require_once __DIR__ . '/../../../app/predefine.php';

describe('Clash::applyRegionGroups', function () {
    it('adds non-empty US/JP/SG/HK selector and url-test groups and inserts them after Auto', function () {
        $nodeNames = [
            'US🇺🇸IA LAX|ISIF⭐|CUII|IPv6|1x',
            'US🇺🇸XB BUF|ColoCrossing|0.1x',
            'JP🇯🇵AB TYO|StoneHD⭐|1x',
            'HK🇭🇰A HKG|Test|1x',
            'VN🇻🇳A HCM|Onidel⭐|FPT|0.3x',
        ];

        $groups = [
            [
                'name' => '🔰 Select',
                'type' => 'select',
                'proxies' => array_merge(['♻️ Auto', '🎯 Direct'], $nodeNames),
            ],
            [
                'name' => '♻️ Auto',
                'type' => 'url-test',
                'url' => 'http://cp.cloudflare.com/generate_204',
                'interval' => 300,
                'proxies' => $nodeNames,
            ],
            [
                'name' => '♾️ AI',
                'type' => 'select',
                'proxies' => array_merge(['🔰 Select', '♻️ Auto', '🎯 Direct'], $nodeNames),
            ],
            [
                'name' => '⛔️ AdBlock',
                'type' => 'select',
                'proxies' => ['🛑 Block', '🎯 Direct', '🔰 Select'],
            ],
        ];

        $result = Clash::applyRegionGroups($groups, $nodeNames);
        $byName = [];
        foreach ($result as $g) {
            $byName[$g['name']] = $g;
        }

        // SG has no nodes so it must be omitted
        expect(isset($byName['🇺🇸 US']))->toBeTrue()
            ->and(isset($byName['🇯🇵 JP']))->toBeTrue()
            ->and(isset($byName['🇭🇰 HK']))->toBeTrue()
            ->and(isset($byName['🇸🇬 SG']))->toBeFalse()
            ->and(isset($byName['🇸🇬 SG Auto']))->toBeFalse();

        expect($byName['🇺🇸 US']['proxies'])->toBe([
            '🇺🇸 US Auto',
            'US🇺🇸IA LAX|ISIF⭐|CUII|IPv6|1x',
            'US🇺🇸XB BUF|ColoCrossing|0.1x',
        ])->and($byName['🇺🇸 US Auto']['type'])->toBe('url-test')
            ->and($byName['🇺🇸 US Auto']['proxies'])->toBe([
                'US🇺🇸IA LAX|ISIF⭐|CUII|IPv6|1x',
                'US🇺🇸XB BUF|ColoCrossing|0.1x',
            ]);

        expect($byName['🔰 Select']['proxies'])->toBe(array_merge([
            '♻️ Auto',
            '🇺🇸 US',
            '🇯🇵 JP',
            '🇭🇰 HK',
            '🎯 Direct',
        ], $nodeNames));

        expect($byName['♾️ AI']['proxies'])->toBe(array_merge([
            '🔰 Select',
            '♻️ Auto',
            '🇺🇸 US',
            '🇯🇵 JP',
            '🇭🇰 HK',
            '🎯 Direct',
        ], $nodeNames));

        expect($byName['⛔️ AdBlock']['proxies'])->toBe(['🛑 Block', '🎯 Direct', '🔰 Select'])
            ->and($byName['♻️ Auto']['proxies'])->toBe($nodeNames);
    });
});

describe('SingBox::applyRegionGroups', function () {
    it('adds non-empty US/JP/SG/HK selector and urltest outbounds and inserts them after Auto', function () {
        $nodeNames = [
            'US🇺🇸M SJC|GreenCloud⭐|0.1x',
            'JP🇯🇵B TYO|YxVM|0.6x',
            'SG🇸🇬A SIN|Test|1x',
            'HK🇭🇰A HKG|Test|1x',
            'FR🇫🇷A MRS|OuiHeberg|0.1x',
        ];

        $outbounds = [
            [
                'tag' => '🔰 Select',
                'type' => 'selector',
                'outbounds' => array_merge(['♻️ Auto', '🎯 Direct'], $nodeNames),
                'default' => '♻️ Auto',
            ],
            [
                'type' => 'urltest',
                'tag' => '♻️ Auto',
                'outbounds' => $nodeNames,
                'url' => 'https://cp.cloudflare.com/generate_204',
                'interval' => '3m',
                'tolerance' => 50,
                'idle_timeout' => '30m',
                'interrupt_exist_connections' => true,
            ],
            [
                'tag' => '🎮 Gaming',
                'type' => 'selector',
                'outbounds' => array_merge(['🎯 Direct', '🔰 Select', '♻️ Auto'], $nodeNames),
                'default' => '🎯 Direct',
            ],
            [
                'type' => 'direct',
                'tag' => '🎯 Direct',
            ],
        ];

        $result = SingBox::applyRegionGroups($outbounds, $nodeNames);
        $byTag = [];
        foreach ($result as $o) {
            $byTag[$o['tag']] = $o;
        }

        expect($byTag['🔰 Select']['outbounds'])->toBe(array_merge([
            '♻️ Auto',
            '🇺🇸 US',
            '🇯🇵 JP',
            '🇸🇬 SG',
            '🇭🇰 HK',
            '🎯 Direct',
        ], $nodeNames));

        expect($byTag['🎮 Gaming']['outbounds'])->toBe(array_merge([
            '🎯 Direct',
            '🔰 Select',
            '♻️ Auto',
            '🇺🇸 US',
            '🇯🇵 JP',
            '🇸🇬 SG',
            '🇭🇰 HK',
        ], $nodeNames));

        expect($byTag['🇯🇵 JP']['default'])->toBe('🇯🇵 JP Auto')
            ->and($byTag['🇯🇵 JP']['outbounds'])->toBe(['🇯🇵 JP Auto', 'JP🇯🇵B TYO|YxVM|0.6x'])
            ->and($byTag['🇯🇵 JP Auto']['type'])->toBe('urltest')
            ->and($byTag['🇯🇵 JP Auto']['outbounds'])->toBe(['JP🇯🇵B TYO|YxVM|0.6x'])
            ->and($byTag['♻️ Auto']['outbounds'])->toBe($nodeNames);
    });
});
