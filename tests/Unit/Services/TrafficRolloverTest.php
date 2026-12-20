<?php

declare(strict_types=1);

use App\Models\User;
use App\Services\TrafficRollover;

require_once __DIR__ . '/../../../app/predefine.php';

describe('TrafficRollover core calculations', function () {
    it('consumes rolled-over traffic first and excludes unused rollover from next eligible base', function () {
        $gb = TrafficRollover::BYTES_PER_GB;

        // Cycle 2: base 100GB + rollover 30GB = 130GB total; user used only 20GB (< 30GB)
        $unusedRollover = TrafficRollover::calculateUnusedRolloverBytes(130 * $gb, 20 * $gb, 30 * $gb);
        $eligibleNext = TrafficRollover::calculateEligibleOwnBytes(130 * $gb, 20 * $gb, 30 * $gb, 100 * $gb);

        expect($unusedRollover)->toBe(10 * $gb)
            ->and($eligibleNext)->toBe(100 * $gb);

        // User used 50GB (> 30GB rollover): 30GB rollover gone, 20GB eaten from base => 80GB eligible
        $unusedRollover2 = TrafficRollover::calculateUnusedRolloverBytes(130 * $gb, 50 * $gb, 30 * $gb);
        $eligibleNext2 = TrafficRollover::calculateEligibleOwnBytes(130 * $gb, 50 * $gb, 30 * $gb, 100 * $gb);

        expect($unusedRollover2)->toBe(0)
            ->and($eligibleNext2)->toBe(80 * $gb);
    });

    it('includes bandwidth packs in rollover base and consumes check-in traffic before paid base', function () {
        $gb = TrafficRollover::BYTES_PER_GB;

        // Package 100GB + bandwidth pack 50GB = 150GB rollover_base_traffic;
        // plus 30GB prior rollover + 5GB check-in = 185GB transfer_enable; user used 50GB.
        // Order: 30GB rollover consumed first -> 5GB check-in consumed second -> 15GB paid base consumed => 135GB eligible.
        $eligible = TrafficRollover::calculateEligibleOwnBytes(185 * $gb, 50 * $gb, 30 * $gb, 150 * $gb);

        expect($eligible)->toBe(135 * $gb);

        // If user used 33GB (30GB rollover + 3GB check-in), paid base 150GB stays intact.
        $eligibleMidUsage = TrafficRollover::calculateEligibleOwnBytes(185 * $gb, 33 * $gb, 30 * $gb, 150 * $gb);

        expect($eligibleMidUsage)->toBe(150 * $gb);

        // Even if user used only 10GB (< 30GB rollover), check-in 5GB is still excluded from rollover base.
        $eligibleLowUsage = TrafficRollover::calculateEligibleOwnBytes(185 * $gb, 10 * $gb, 30 * $gb, 150 * $gb);

        expect($eligibleLowUsage)->toBe(150 * $gb);

        // When rollover_base_traffic is 0, nothing is eligible.
        expect(TrafficRollover::calculateEligibleOwnBytes(10 * $gb, 2 * $gb, 0, 0))->toBe(0);
    });

    it('calculates gift/non-package traffic breakdown in priority order after rollover', function () {
        $gb = TrafficRollover::BYTES_PER_GB;

        // 100GB base + 30GB rollover + 5GB gift = 135GB total
        expect(TrafficRollover::calculateGiftTrafficBreakdown(135 * $gb, 20 * $gb, 30 * $gb, 100 * $gb))
            ->toBe(['total' => 5 * $gb, 'used' => 0, 'remaining' => 5 * $gb, 'used_percent' => 0.0]);

        expect(TrafficRollover::calculateGiftTrafficBreakdown(135 * $gb, 33 * $gb, 30 * $gb, 100 * $gb))
            ->toBe(['total' => 5 * $gb, 'used' => 3 * $gb, 'remaining' => 2 * $gb, 'used_percent' => 60.0]);

        expect(TrafficRollover::calculateGiftTrafficBreakdown(135 * $gb, 50 * $gb, 30 * $gb, 100 * $gb))
            ->toBe(['total' => 5 * $gb, 'used' => 5 * $gb, 'remaining' => 0, 'used_percent' => 100.0]);

        // Without active package base (0), gift breakdown stays empty
        expect(TrafficRollover::calculateGiftTrafficBreakdown(10 * $gb, 2 * $gb, 0, 0))
            ->toBe(['total' => 0, 'used' => 0, 'remaining' => 0, 'used_percent' => 0.0]);

        // No extra traffic beyond rollover + base
        expect(TrafficRollover::calculateGiftTrafficBreakdown(130 * $gb, 20 * $gb, 30 * $gb, 100 * $gb))
            ->toBe(['total' => 0, 'used' => 0, 'remaining' => 0, 'used_percent' => 0.0]);
    });

    it('applies rate multiplier and max GB cap accurately across multi-cycle chaining', function () {
        $gb = TrafficRollover::BYTES_PER_GB;

        // Cycle 1: 100GB base, 40GB used => 60GB * 0.5 = 30GB rollover
        $grant1 = TrafficRollover::calculateRolloverGrant(60 * $gb, 0.5, 0);
        expect($grant1)->toBe(30 * $gb);

        // Cycle 2: 100GB base + 30GB rollover, 80GB used => 50GB base remaining * 0.5 = 25GB
        $eligible2 = TrafficRollover::calculateEligibleOwnBytes(130 * $gb, 80 * $gb, $grant1, 100 * $gb);
        $grant2 = TrafficRollover::calculateRolloverGrant($eligible2, 0.5, 0);
        expect($grant2)->toBe(25 * $gb);

        // Capped at max_gb = 20GB
        expect(TrafficRollover::calculateRolloverGrant($eligible2, 0.5, 20))->toBe(20 * $gb)
            ->and(TrafficRollover::calculateRolloverGrant($eligible2, 0.0, 20))->toBe(0);
    });
});

describe('TrafficRollover grace period and expiry stripping', function () {
    it('evaluates pending rollover validity for grace_days = -1, 0, and N', function () {
        $gb = TrafficRollover::BYTES_PER_GB;
        $now = 1700000000;

        // -1: unlimited
        expect(TrafficRollover::isPendingRolloverValid(50 * $gb, 0, -1, $now + 86400 * 365))->toBeTrue();

        // 0: seamless only (only valid within brief transition window)
        expect(TrafficRollover::isPendingRolloverValid(50 * $gb, 0, 0, $now))->toBeFalse()
            ->and(TrafficRollover::isPendingRolloverValid(50 * $gb, $now + 100, 0, $now))->toBeTrue();

        // N > 0: expires after deadline
        expect(TrafficRollover::isPendingRolloverValid(50 * $gb, $now + 3600, 7, $now))->toBeTrue()
            ->and(TrafficRollover::isPendingRolloverValid(50 * $gb, $now - 1, 7, $now))->toBeFalse();
    });

    it('strips unused prior rollover traffic on package expiry without touching paid base', function () {
        $gb = TrafficRollover::BYTES_PER_GB;
        $user = new User();
        $user->transfer_enable = 130 * $gb;
        $user->rollover_traffic = 30 * $gb;
        $user->u = 10 * $gb;
        $user->d = 0;

        TrafficRollover::stripUnusedRollover($user);

        expect($user->rollover_traffic)->toBe(0)
            ->and($user->transfer_enable)->toBe(110 * $gb); // 10GB used + 100GB own remaining
    });
});
