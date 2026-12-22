<?php

declare(strict_types=1);

namespace Tests\Unit\Services;

use App\Models\Config;
use App\Models\Order;
use App\Models\User;
use App\Models\UserTrafficRolloverLog;
use App\Services\Cache;
use App\Services\Cron;
use App\Services\TrafficRollover;
use Illuminate\Database\Capsule\Manager;
use PHPUnit\Framework\TestCase;
use function json_encode;
use function ob_end_clean;
use function ob_start;
use function time;

final class ForceActivateOrderTest extends TestCase
{
    private Manager $database;

    protected function setUp(): void
    {
        Config::clearCache();
        $this->database = new Manager();
        $this->database->addConnection([
            'driver' => 'sqlite',
            'database' => ':memory:',
        ]);
        $this->database->setAsGlobal();
        $this->database->bootEloquent();

        $schema = $this->database->schema();

        $schema->create('config', static function ($table): void {
            $table->increments('id');
            $table->string('item');
            $table->text('value');
            $table->string('type')->default('string');
        });

        $schema->create('user', static function ($table): void {
            $table->increments('id');
            $table->bigInteger('u')->default(0);
            $table->bigInteger('d')->default(0);
            $table->bigInteger('transfer_today')->default(0);
            $table->bigInteger('transfer_enable')->default(0);
            $table->bigInteger('rollover_traffic')->default(0);
            $table->bigInteger('rollover_base_traffic')->default(0);
            $table->bigInteger('pending_rollover_traffic')->default(0);
            $table->integer('pending_rollover_expire_at')->default(0);
            $table->integer('class')->default(0);
            $table->string('class_expire')->nullable();
            $table->integer('node_group')->default(0);
            $table->integer('node_speedlimit')->default(0);
            $table->integer('node_iplimit')->default(0);
        });

        $schema->create('order', static function ($table): void {
            $table->increments('id');
            $table->integer('user_id')->default(0);
            $table->integer('product_id')->default(0);
            $table->string('product_type')->default('');
            $table->string('product_name')->default('');
            $table->text('product_content')->nullable();
            $table->string('coupon')->default('');
            $table->decimal('price', 12, 2)->default(0);
            $table->string('status')->default('');
            $table->integer('auto_renew')->default(0);
            $table->integer('create_time')->default(0);
            $table->integer('update_time')->default(0);
        });

        $schema->create('user_traffic_rollover_log', static function ($table): void {
            $table->increments('id');
            $table->integer('user_id')->default(0);
            $table->integer('from_order_id')->default(0);
            $table->integer('to_order_id')->default(0);
            $table->bigInteger('eligible_bytes')->default(0);
            $table->double('rate')->default(0);
            $table->bigInteger('rollover_bytes')->default(0);
            $table->integer('created_at')->default(0);
        });
    }

    private function seedRolloverConfig(bool $enabled, float $rate = 0.5, int $maxGb = 0, int $graceDays = 7): void
    {
        Config::clearCache();
        $items = [
            ['item' => 'enable_traffic_rollover', 'value' => $enabled ? '1' : '0', 'type' => 'bool'],
            ['item' => 'traffic_rollover_rate', 'value' => (string) $rate, 'type' => 'string'],
            ['item' => 'traffic_rollover_max_gb', 'value' => (string) $maxGb, 'type' => 'int'],
            ['item' => 'traffic_rollover_grace_days', 'value' => (string) $graceDays, 'type' => 'int'],
        ];
        foreach ($items as $row) {
            Config::query()->create($row);
            Cache::forget('config_' . $row['item']);
        }
    }

    private function activateQuietly(Order $order, bool $force = false): bool
    {
        ob_start();
        try {
            return Cron::activateOrder($order, $force);
        } finally {
            ob_end_clean();
        }
    }

    public function testKeepsPendingTabpQueuedWithoutForceWhenActiveTabpExists(): void
    {
        $this->seedRolloverConfig(false);
        $now = time();
        $gb = TrafficRollover::BYTES_PER_GB;

        $user = User::query()->create([
            'transfer_enable' => 100 * $gb,
            'rollover_base_traffic' => 100 * $gb,
            'class' => 1,
        ]);

        $activeOrder = Order::query()->create([
            'user_id' => $user->id,
            'product_id' => 1,
            'product_type' => 'tabp',
            'product_name' => 'Plan A',
            'product_content' => json_encode([
                'bandwidth' => 100,
                'time' => 30,
                'class_time' => 30,
                'class' => 1,
                'node_group' => 1,
                'speed_limit' => 100,
                'ip_limit' => 3,
            ]),
            'status' => 'activated',
            'auto_renew' => 1,
            'create_time' => $now - 86400,
            'update_time' => $now - 86400,
        ]);

        $pendingOrder = Order::query()->create([
            'user_id' => $user->id,
            'product_id' => 2,
            'product_type' => 'tabp',
            'product_name' => 'Plan B',
            'product_content' => json_encode([
                'bandwidth' => 200,
                'time' => 30,
                'class_time' => 30,
                'class' => 2,
                'node_group' => 2,
                'speed_limit' => 200,
                'ip_limit' => 5,
            ]),
            'status' => 'pending_activation',
            'auto_renew' => 0,
            'create_time' => $now,
            'update_time' => $now,
        ]);

        $this->assertFalse($this->activateQuietly($pendingOrder));
        $this->assertSame('activated', $activeOrder->fresh()->status);
        $this->assertSame(1, (int) $activeOrder->fresh()->auto_renew);
        $this->assertSame('pending_activation', $pendingOrder->fresh()->status);
    }

    public function testForceActivateSupersedesActiveTabpDisablesAutoRenewAndAppliesRollover(): void
    {
        $this->seedRolloverConfig(true, 0.5, 0, 7);
        $now = time();
        $gb = TrafficRollover::BYTES_PER_GB;

        $user = User::query()->create([
            'u' => 20 * $gb,
            'd' => 20 * $gb,
            'transfer_today' => 5 * $gb,
            'transfer_enable' => 100 * $gb,
            'rollover_base_traffic' => 100 * $gb,
            'class' => 1,
            'node_group' => 1,
            'node_speedlimit' => 100,
            'node_iplimit' => 3,
        ]);

        $activeOrder = Order::query()->create([
            'user_id' => $user->id,
            'product_id' => 1,
            'product_type' => 'tabp',
            'product_name' => 'Plan A',
            'product_content' => json_encode([
                'bandwidth' => 100,
                'time' => 30,
                'class_time' => 30,
                'class' => 1,
                'node_group' => 1,
                'speed_limit' => 100,
                'ip_limit' => 3,
            ]),
            'status' => 'activated',
            'auto_renew' => 1,
            'create_time' => $now - 86400,
            'update_time' => $now - 86400,
        ]);

        $pendingOrder = Order::query()->create([
            'user_id' => $user->id,
            'product_id' => 2,
            'product_type' => 'tabp',
            'product_name' => 'Plan B',
            'product_content' => json_encode([
                'bandwidth' => 200,
                'time' => 30,
                'class_time' => 30,
                'class' => 2,
                'node_group' => 2,
                'speed_limit' => 200,
                'ip_limit' => 5,
            ]),
            'status' => 'pending_activation',
            'auto_renew' => 0,
            'create_time' => $now,
            'update_time' => $now,
        ]);

        $this->assertTrue($this->activateQuietly($pendingOrder, true));

        $refreshedOld = $activeOrder->fresh();
        $refreshedNew = $pendingOrder->fresh();
        $refreshedUser = $user->fresh();

        $this->assertSame('superseded', $refreshedOld->status);
        $this->assertSame(0, (int) $refreshedOld->auto_renew);
        $this->assertSame('activated', $refreshedNew->status);

        // 60GB remaining * 0.5 = 30GB rollover + 200GB base = 230GB
        $this->assertSame(0, (int) $refreshedUser->u);
        $this->assertSame(0, (int) $refreshedUser->d);
        $this->assertSame(0, (int) $refreshedUser->transfer_today);
        $this->assertSame(200 * $gb, (int) $refreshedUser->rollover_base_traffic);
        $this->assertSame(30 * $gb, (int) $refreshedUser->rollover_traffic);
        $this->assertSame(230 * $gb, (int) $refreshedUser->transfer_enable);
        $this->assertSame(2, (int) $refreshedUser->class);
        $this->assertSame(2, (int) $refreshedUser->node_group);
        $this->assertSame(200, (int) $refreshedUser->node_speedlimit);
        $this->assertSame(5, (int) $refreshedUser->node_iplimit);

        $log = UserTrafficRolloverLog::query()->first();
        $this->assertNotNull($log);
        $this->assertSame((int) $activeOrder->id, (int) $log->from_order_id);
        $this->assertSame((int) $pendingOrder->id, (int) $log->to_order_id);
        $this->assertSame(30 * $gb, (int) $log->rollover_bytes);
    }

    public function testForceActivateSupersedesMismatchedActiveTabpForUpgradeOrderWithoutRollover(): void
    {
        $this->seedRolloverConfig(true, 0.5, 0, 7);
        $now = time();
        $gb = TrafficRollover::BYTES_PER_GB;

        $user = User::query()->create([
            'transfer_enable' => 100 * $gb,
            'rollover_base_traffic' => 100 * $gb,
            'class' => 1,
        ]);

        $activeOrder = Order::query()->create([
            'user_id' => $user->id,
            'product_id' => 1,
            'product_type' => 'tabp',
            'product_name' => 'Plan A',
            'product_content' => json_encode([
                'bandwidth' => 100,
                'time' => 30,
                'class_time' => 30,
                'class' => 1,
                'node_group' => 1,
                'speed_limit' => 100,
                'ip_limit' => 3,
            ]),
            'status' => 'activated',
            'auto_renew' => 1,
            'create_time' => $now - 86400,
            'update_time' => $now - 86400,
        ]);

        $upgradeOrder = Order::query()->create([
            'user_id' => $user->id,
            'product_id' => 3,
            'product_type' => 'tabp',
            'product_name' => 'Plan C Upgrade',
            'product_content' => json_encode([
                'bandwidth' => 300,
                'time' => 30,
                'class_time' => 30,
                'class' => 3,
                'node_group' => 3,
                'speed_limit' => 300,
                'ip_limit' => 10,
                'is_upgrade' => true,
                'supersedes_order_id' => 999,
            ]),
            'status' => 'pending_activation',
            'auto_renew' => 0,
            'create_time' => $now,
            'update_time' => $now,
        ]);

        $this->assertFalse($this->activateQuietly($upgradeOrder, false));
        $this->assertTrue($this->activateQuietly($upgradeOrder, true));

        $this->assertSame('superseded', $activeOrder->fresh()->status);
        $this->assertSame(0, (int) $activeOrder->fresh()->auto_renew);
        $this->assertSame('activated', $upgradeOrder->fresh()->status);
        $this->assertSame(300 * $gb, (int) $user->fresh()->transfer_enable);
        $this->assertSame(0, (int) $user->fresh()->rollover_traffic);
        $this->assertSame(0, UserTrafficRolloverLog::query()->count());
    }

    public function testForceActivateDoesNotActivateNonPendingOrders(): void
    {
        $this->seedRolloverConfig(false);
        $user = User::query()->create(['class' => 0]);

        $cancelledOrder = Order::query()->create([
            'user_id' => $user->id,
            'product_id' => 1,
            'product_type' => 'tabp',
            'product_content' => json_encode(['bandwidth' => 100, 'time' => 30, 'class_time' => 30, 'class' => 1, 'node_group' => 1, 'speed_limit' => 0, 'ip_limit' => 0]),
            'status' => 'cancelled',
        ]);

        $this->assertFalse($this->activateQuietly($cancelledOrder, true));
        $this->assertSame('cancelled', $cancelledOrder->fresh()->status);
    }
}
