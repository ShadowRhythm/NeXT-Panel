<?php

declare(strict_types=1);

use App\Controllers\User\ServerController;

require_once __DIR__ . '/../../../app/predefine.php';

describe('ServerController::resolveNodeCountry', function () {
    it('resolves ISO-prefixed flag node names from the updated naming format', function () {
        $cases = [
            'IN🇮🇳D MB|WebHorizon|0.5x' => 'IN',
            'US🇺🇸XB BUF|ColoCrossing|0.1x' => 'US',
            'CH🇨🇭A BRN|FranTech⭐|0.1x' => 'CH',
            'FR🇫🇷A MRS|OuiHeberg|0.1x' => 'FR',
            'JP🇯🇵AB TYO|StoneHD⭐|1x' => 'JP',
            'JP🇯🇵F TYO|Virmach|IIJ|0.3x' => 'JP',
            'JP🇯🇵B TYO|YxVM|0.6x' => 'JP',
            'VN🇻🇳A HCM|Onidel⭐|FPT|0.3x' => 'VN',
            'US🇺🇸M SJC|GreenCloud⭐|0.1x' => 'US',
            'US🇺🇸S PHX|1GServers⭐|0.1x' => 'US',
            'US🇺🇸IA LAX|ISIF⭐|CUII|IPv6|1x' => 'US',
        ];

        foreach ($cases as $nodeName => $expectedCode) {
            $res = ServerController::resolveNodeCountry($nodeName);
            expect($res['key'])->toBe($expectedCode)
                ->and($res['code'])->toBe($expectedCode)
                ->and($res['label'])->toBe($expectedCode)
                ->and($res['coords'])->not->toBeNull();
        }
    });

    it('preserves compatibility with legacy node naming formats and flag fallbacks', function () {
        $legacyCn = ServerController::resolveNodeCountry('🇺🇸 美国 01');
        expect($legacyCn['key'])->toBe('US')
            ->and($legacyCn['code'])->toBe('US')
            ->and($legacyCn['label'])->toBe('美国');

        $legacyTwoWord = ServerController::resolveNodeCountry('United States 01');
        expect($legacyTwoWord['key'])->toBe('US')
            ->and($legacyTwoWord['label'])->toBe('United States');

        $numericSuffix = ServerController::resolveNodeCountry('HK01 | BGP');
        expect($numericSuffix['key'])->toBe('HK')
            ->and($numericSuffix['code'])->toBe('HK');

        $flagOnlyPrefix = ServerController::resolveNodeCountry('🇯🇵Tokyo-01');
        expect($flagOnlyPrefix['key'])->toBe('JP')
            ->and($flagOnlyPrefix['code'])->toBe('JP');
    });
});
