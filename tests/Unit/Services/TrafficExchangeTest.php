<?php

declare(strict_types=1);

use App\Models\User;
use App\Services\TrafficExchange;

require_once __DIR__ . '/../../../app/predefine.php';

function makeExchangeUser(array $attrs = []): User
{
    $user = new User();
    $user->id = 1;
    $user->class = $attrs['class'] ?? 0;
    $user->class_expire = $attrs['class_expire'] ?? '2020-01-01 00:00:00';
    $user->transfer_enable = $attrs['transfer_enable'] ?? 50 * TrafficExchange::BYTES_PER_GB;
    $user->u = $attrs['u'] ?? 0;
    $user->d = $attrs['d'] ?? 0;
    $user->is_banned = $attrs['is_banned'] ?? 0;
    $user->is_shadow_banned = $attrs['is_shadow_banned'] ?? 0;

    return $user;
}

describe('TrafficExchange::parseRatesConfig', function () {
    it('parses associative object config, shorthand map, and list config', function () {
        $objRates = TrafficExchange::parseRatesConfig('{"2":{"gb_per_day":20,"speed_limit":200,"ip_limit":5,"node_group":1},"1":{"gb_per_day":10}}');
        expect(array_keys($objRates))->toBe([1, 2])
            ->and($objRates[1]['gb_per_day'])->toBe(10.0)
            ->and($objRates[2]['speed_limit'])->toBe(200)
            ->and($objRates[2]['ip_limit'])->toBe(5)
            ->and($objRates[2]['node_group'])->toBe(1);

        $shortRates = TrafficExchange::parseRatesConfig('{"1": 12.5}');
        expect($shortRates[1]['gb_per_day'])->toBe(12.5)
            ->and($shortRates[1]['speed_limit'])->toBe(0);

        $listRates = TrafficExchange::parseRatesConfig('[{"class":3,"gb_per_day":30,"speed_limit":500}]');
        expect($listRates[3]['gb_per_day'])->toBe(30.0)
            ->and($listRates[3]['speed_limit'])->toBe(500);
    });

    it('filters invalid class levels and non-positive rates', function () {
        $rates = TrafficExchange::parseRatesConfig('{"0":{"gb_per_day":10},"1":{"gb_per_day":0},"2":{"gb_per_day":15}}');
        expect(array_keys($rates))->toBe([2]);
    });
});

describe('TrafficExchange::calculateCostBytes', function () {
    it('calculates exact bytes from gb_per_day and days', function () {
        expect(TrafficExchange::calculateCostBytes(10.0, 7))->toBe(70 * TrafficExchange::BYTES_PER_GB)
            ->and(TrafficExchange::calculateCostBytes(2.5, 2))->toBe(5 * TrafficExchange::BYTES_PER_GB)
            ->and(TrafficExchange::calculateCostBytes(10.0, 0))->toBe(0);
    });
});

describe('TrafficExchange::isUserClassExpired', function () {
    it('returns true for class 0 or expired timestamp and false for active class', function () {
        $now = 1700000000;

        $freeUser = makeExchangeUser(['class' => 0, 'class_expire' => date('Y-m-d H:i:s', $now + 86400)]);
        $expiredUser = makeExchangeUser(['class' => 1, 'class_expire' => date('Y-m-d H:i:s', $now - 10)]);
        $activeUser = makeExchangeUser(['class' => 1, 'class_expire' => date('Y-m-d H:i:s', $now + 86400)]);

        expect(TrafficExchange::isUserClassExpired($freeUser, $now))->toBeTrue()
            ->and(TrafficExchange::isUserClassExpired($expiredUser, $now))->toBeTrue()
            ->and(TrafficExchange::isUserClassExpired($activeUser, $now))->toBeFalse();
    });
});

describe('TrafficExchange::evaluateEligibility', function () {
    it('allows eligible free/expired user and computes exchangeable quota', function () {
        $now = 1700000000;
        $user = makeExchangeUser([
            'class' => 0,
            'transfer_enable' => 50 * TrafficExchange::BYTES_PER_GB,
            'u' => 5 * TrafficExchange::BYTES_PER_GB,
            'd' => 5 * TrafficExchange::BYTES_PER_GB,
        ]);

        $config = [
            'enabled' => true,
            'rates' => [1 => ['class' => 1, 'gb_per_day' => 10.0, 'speed_limit' => 0, 'ip_limit' => 0, 'node_group' => 0]],
            'min_days' => 1,
            'max_days' => 30,
            'min_remain_gb' => 1,
            'cooldown_days' => 0,
        ];

        $res = TrafficExchange::evaluateEligibility($user, $now, false, null, $config);

        expect($res['eligible'])->toBeTrue()
            ->and($res['unused_gb'])->toBe(40.0)
            ->and($res['exchangeable_gb'])->toBe(39.0);
    });

    it('rejects active class users, active/queued package users, and users in cooldown', function () {
        $now = 1700000000;
        $config = [
            'enabled' => true,
            'rates' => [1 => ['class' => 1, 'gb_per_day' => 10.0, 'speed_limit' => 0, 'ip_limit' => 0, 'node_group' => 0]],
            'min_days' => 1,
            'max_days' => 30,
            'min_remain_gb' => 1,
            'cooldown_days' => 7,
        ];

        $activeUser = makeExchangeUser(['class' => 1, 'class_expire' => date('Y-m-d H:i:s', $now + 3600)]);
        expect(TrafficExchange::evaluateEligibility($activeUser, $now, false, null, $config)['reason_key'])
            ->toBe('user.traffic_exchange_only_expired_or_free');

        $freeUser = makeExchangeUser(['class' => 0]);
        expect(TrafficExchange::evaluateEligibility($freeUser, $now, true, null, $config)['reason_key'])
            ->toBe('user.traffic_exchange_has_active_package');

        expect(TrafficExchange::evaluateEligibility($freeUser, $now, false, $now - 86400, $config)['reason_key'])
            ->toBe('user.traffic_exchange_in_cooldown');
    });
});
