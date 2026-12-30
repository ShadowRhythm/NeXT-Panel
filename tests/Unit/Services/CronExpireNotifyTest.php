<?php

declare(strict_types=1);

use App\Services\Cron;

require_once __DIR__ . '/../../../app/predefine.php';

describe('Cron::resolveExpireNotificationStage', function () {
    it('does not notify when expired or more than 3 days remain', function () {
        expect(Cron::resolveExpireNotificationStage(0, 0))->toBeNull()
            ->and(Cron::resolveExpireNotificationStage(-60, 0))->toBeNull()
            ->and(Cron::resolveExpireNotificationStage(3 * 86400 + 1, 0))->toBeNull();
    });

    it('sends 3-day reminder once between 1 and 3 days remaining', function () {
        expect(Cron::resolveExpireNotificationStage(3 * 86400, 0))->toBe([
            'days' => 3,
            'new_flag' => Cron::EXPIRE_NOTIFY_3D,
        ])->and(Cron::resolveExpireNotificationStage(2 * 86400, Cron::EXPIRE_NOTIFY_3D))->toBeNull();
    });

    it('sends 1-day reminder once within 24 hours and skips stale 3-day flag', function () {
        expect(Cron::resolveExpireNotificationStage(86400, Cron::EXPIRE_NOTIFY_3D))->toBe([
            'days' => 1,
            'new_flag' => Cron::EXPIRE_NOTIFY_ALL,
        ])->and(Cron::resolveExpireNotificationStage(3600, 0))->toBe([
            'days' => 1,
            'new_flag' => Cron::EXPIRE_NOTIFY_ALL,
        ])->and(Cron::resolveExpireNotificationStage(3600, Cron::EXPIRE_NOTIFY_ALL))->toBeNull()
            ->and(Cron::resolveExpireNotificationStage(3600, Cron::EXPIRE_NOTIFY_1D))->toBeNull();
    });

    it('selects distinct message keys based on auto-renewal state', function () {
        expect(Cron::resolveExpireNotificationBodyKey(false))->toBe('email.class_expire_soon_body')
            ->and(Cron::resolveExpireNotificationBodyKey(true))->toBe('email.class_expire_soon_auto_renew_body');
    });
});
