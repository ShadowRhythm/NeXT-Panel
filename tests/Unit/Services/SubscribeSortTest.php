<?php

declare(strict_types=1);

use App\Services\Subscribe;
use Illuminate\Support\Collection;

require_once __DIR__ . '/../../../app/predefine.php';

describe('Subscribe::sortNodesByRegionPriority', function () {
    it('places US, JP, SG, HK first in order and sorts remaining nodes alphabetically', function () {
        $names = [
            'VN🇻🇳A HCM|Onidel⭐|FPT|0.3x',
            'FR🇫🇷A MRS|OuiHeberg|0.1x',
            'HK🇭🇰B HKG|Test|1x',
            'IN🇮🇳D MB|WebHorizon|0.5x',
            'US🇺🇸XB BUF|ColoCrossing|0.1x',
            'SG🇸🇬A SIN|Test|1x',
            'JP🇯🇵F TYO|Virmach|IIJ|0.3x',
            'CH🇨🇭A BRN|FranTech⭐|0.1x',
            'US🇺🇸IA LAX|ISIF⭐|CUII|IPv6|1x',
            'JP🇯🇵AB TYO|StoneHD⭐|1x',
            'HK🇭🇰A HKG|Test|1x',
            'DE🇩🇪A FRA|Test|1x',
        ];

        $nodes = new Collection(array_map(static fn (string $name): object => (object) ['name' => $name], $names));
        $sorted = Subscribe::sortNodesByRegionPriority($nodes)->pluck('name')->all();

        expect($sorted)->toBe([
            'US🇺🇸IA LAX|ISIF⭐|CUII|IPv6|1x',
            'US🇺🇸XB BUF|ColoCrossing|0.1x',
            'JP🇯🇵AB TYO|StoneHD⭐|1x',
            'JP🇯🇵F TYO|Virmach|IIJ|0.3x',
            'SG🇸🇬A SIN|Test|1x',
            'HK🇭🇰A HKG|Test|1x',
            'HK🇭🇰B HKG|Test|1x',
            'CH🇨🇭A BRN|FranTech⭐|0.1x',
            'DE🇩🇪A FRA|Test|1x',
            'FR🇫🇷A MRS|OuiHeberg|0.1x',
            'IN🇮🇳D MB|WebHorizon|0.5x',
            'VN🇻🇳A HCM|Onidel⭐|FPT|0.3x',
        ]);
    });

    it('appends grade labels F..A for node_class 0..5 without altering unmapped classes', function () {
        expect(Subscribe::appendNodeClassLabel('US🇺🇸017 LAS|FranTech⭐|0.1x', 0))->toBe('US🇺🇸017 LAS|FranTech⭐|0.1x|F')
            ->and(Subscribe::appendNodeClassLabel('US🇺🇸017 LAS|FranTech⭐|0.1x', 1))->toBe('US🇺🇸017 LAS|FranTech⭐|0.1x|E')
            ->and(Subscribe::appendNodeClassLabel('US🇺🇸017 LAS|FranTech⭐|0.1x', 2))->toBe('US🇺🇸017 LAS|FranTech⭐|0.1x|D')
            ->and(Subscribe::appendNodeClassLabel('US🇺🇸017 LAS|FranTech⭐|0.1x', 3))->toBe('US🇺🇸017 LAS|FranTech⭐|0.1x|C')
            ->and(Subscribe::appendNodeClassLabel('US🇺🇸017 LAS|FranTech⭐|0.1x', 4))->toBe('US🇺🇸017 LAS|FranTech⭐|0.1x|B')
            ->and(Subscribe::appendNodeClassLabel('US🇺🇸017 LAS|FranTech⭐|0.1x', 5))->toBe('US🇺🇸017 LAS|FranTech⭐|0.1x|A')
            ->and(Subscribe::appendNodeClassLabel('US🇺🇸017 LAS|FranTech⭐|0.1x', 9))->toBe('US🇺🇸017 LAS|FranTech⭐|0.1x');
    });
});
