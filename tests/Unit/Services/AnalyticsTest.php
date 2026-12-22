<?php

declare(strict_types=1);

namespace Tests\Unit\Services;

use App\Models\Config;
use App\Models\DetectBanLog;
use App\Models\DetectLog;
use App\Models\DetectRule;
use App\Models\EmailQueue;
use App\Models\GiftCard;
use App\Models\HourlyUsage;
use App\Models\Invoice;
use App\Models\LoginIp;
use App\Models\Node;
use App\Models\NodeUserIPv6Allocation;
use App\Models\OnlineLog;
use App\Models\Order;
use App\Models\Payback;
use App\Models\Paylist;
use App\Models\Product;
use App\Models\SiteDailyStat;
use App\Models\SubscribeLog;
use App\Models\Ticket;
use App\Models\User;
use App\Models\UserMoneyLog;
use App\Models\UserSession;
use App\Models\UserTrafficExchangeLog;
use App\Models\UserTrafficRolloverLog;
use App\Services\Analytics;
use App\Services\Cron;
use App\Services\UserIPv6;
use Illuminate\Database\Capsule\Manager;
use PHPUnit\Framework\TestCase;
use function array_fill;
use function array_filter;
use function array_sum;
use function array_values;
use function date;
use function json_decode;
use function json_encode;
use function strtotime;
use function substr;
use function time;

final class AnalyticsTest extends TestCase
{
    private Manager $database;

    protected function setUp(): void
    {
        $this->database = new Manager();
        $this->database->addConnection([
            'driver'   => 'sqlite',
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
            $table->string('user_name')->default('');
            $table->string('email')->default('');
            $table->decimal('money', 12, 2)->default(0);
            $table->integer('class')->default(0);
            $table->string('class_expire')->default('1989-06-04 00:05:00');
            $table->string('reg_date')->default('1989-06-04 00:05:00');
            $table->integer('last_check_in_time')->default(0);
            $table->integer('last_use_time')->default(0);
            $table->integer('is_inactive')->default(0);
            $table->string('google_id')->nullable();
            $table->string('github_id')->nullable();
            $table->bigInteger('u')->default(0);
            $table->bigInteger('d')->default(0);
            $table->bigInteger('transfer_enable')->default(0);
            $table->bigInteger('rollover_traffic')->default(0);
            $table->bigInteger('pending_rollover_traffic')->default(0);
            $table->integer('pending_rollover_expire_at')->default(0);
        });

        $schema->create('paylist', static function ($table): void {
            $table->increments('id');
            $table->integer('userid')->default(0);
            $table->decimal('total', 12, 2)->default(0);
            $table->integer('status')->default(0);
            $table->integer('invoice_id')->default(0);
            $table->string('tradeno')->default('');
            $table->string('gateway')->default('');
            $table->integer('datetime')->default(0);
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

        $schema->create('invoice', static function ($table): void {
            $table->increments('id');
            $table->string('type')->default('product');
            $table->integer('user_id')->default(0);
            $table->integer('order_id')->default(0);
            $table->text('content')->nullable();
            $table->decimal('price', 12, 2)->default(0);
            $table->string('status')->default('');
            $table->integer('create_time')->default(0);
            $table->integer('update_time')->default(0);
            $table->integer('pay_time')->default(0);
        });

        $schema->create('hourly_usage', static function ($table): void {
            $table->increments('id');
            $table->integer('user_id')->default(0);
            $table->string('date');
            $table->text('usage');
            $table->text('billed_usage')->nullable();
        });

        $schema->create('subscribe_log', static function ($table): void {
            $table->increments('id');
            $table->integer('user_id')->default(0);
            $table->string('type')->default('');
            $table->string('request_ip')->default('127.0.0.1');
            $table->integer('request_time')->default(0);
            $table->string('request_user_agent')->default('');
        });

        $schema->create('node', static function ($table): void {
            $table->increments('id');
            $table->string('name')->default('');
            $table->integer('type')->default(1);
            $table->integer('sort')->default(14);
            $table->decimal('traffic_rate', 5, 2)->default(1);
            $table->integer('node_class')->default(0);
            $table->bigInteger('node_bandwidth')->default(0);
            $table->bigInteger('node_bandwidth_limit')->default(0);
            $table->integer('node_heartbeat')->default(0);
            $table->integer('online_user')->default(0);
            $table->integer('node_group')->default(0);
            $table->integer('gfw_block')->default(0);
            $table->string('user_ipv6_prefix')->nullable();
            $table->integer('user_ipv6_status')->default(0);
            $table->integer('user_ipv6_status_updated_at')->default(0);
            $table->string('backend_version')->default('');
            $table->string('remark')->default('');
        });

        $schema->create('payback', static function ($table): void {
            $table->increments('id');
            $table->decimal('total', 12, 2)->default(0);
            $table->integer('userid')->default(0);
            $table->integer('ref_by')->default(0);
            $table->decimal('ref_get', 12, 2)->default(0);
            $table->integer('invoice_id')->default(0);
            $table->integer('datetime')->default(0);
        });

        $schema->create('site_daily_stat', static function ($table): void {
            $table->increments('id');
            $table->string('date')->unique();
            $table->decimal('income', 10, 2)->default(0);
            $table->decimal('refund_amount', 10, 2)->default(0);
            $table->integer('new_users')->default(0);
            $table->integer('active_users')->default(0);
            $table->integer('active_traffic_users')->default(0);
            $table->bigInteger('traffic')->default(0);
            $table->bigInteger('billed_traffic')->default(0);
            $table->text('class_snapshot')->nullable();
            $table->text('hourly_traffic')->nullable();
            $table->text('client_snapshot')->nullable();
            $table->text('os_snapshot')->nullable();
            $table->integer('checkin_users')->default(0);
            $table->integer('kick_count')->default(0);
            $table->integer('detect_hits')->default(0);
        });

        $schema->create('online_log', static function ($table): void {
            $table->increments('id');
            $table->integer('user_id')->default(0);
            $table->string('ip')->default('');
            $table->integer('node_id')->default(0);
            $table->integer('first_time')->default(0);
            $table->integer('session_time')->default(0);
            $table->integer('last_time')->default(0);
            $table->integer('kicked_at')->default(0);
        });

        $schema->create('detect_log', static function ($table): void {
            $table->increments('id');
            $table->integer('user_id')->default(0);
            $table->integer('list_id')->default(0);
            $table->integer('datetime')->default(0);
            $table->integer('node_id')->default(0);
            $table->integer('status')->default(0);
        });

        $schema->create('detect_list', static function ($table): void {
            $table->increments('id');
            $table->string('name')->default('');
            $table->text('text');
            $table->text('regex');
            $table->integer('type')->default(1);
        });

        $schema->create('detect_ban_log', static function ($table): void {
            $table->increments('id');
            $table->integer('user_id')->default(0);
            $table->integer('detect_number')->default(0);
            $table->integer('ban_time')->default(0);
            $table->integer('start_time')->default(0);
            $table->integer('end_time')->default(0);
            $table->integer('all_detect_number')->default(0);
        });

        $schema->create('login_ip', static function ($table): void {
            $table->increments('id');
            $table->integer('userid')->default(0);
            $table->string('ip')->default('');
            $table->integer('datetime')->default(0);
            $table->integer('type')->default(0);
        });

        $schema->create('user_session', static function ($table): void {
            $table->increments('id');
            $table->integer('user_id')->default(0);
            $table->string('token_hash')->default('');
            $table->string('device_name')->default('');
            $table->string('os')->default('');
            $table->string('browser')->default('');
            $table->string('device_type')->default('');
            $table->string('ip')->default('');
            $table->text('user_agent');
            $table->integer('last_active_at')->default(0);
            $table->integer('expires_at')->default(0);
            $table->integer('created_at')->default(0);
        });

        $schema->create('ticket', static function ($table): void {
            $table->increments('id');
            $table->string('title')->default('');
            $table->text('content');
            $table->integer('userid')->default(0);
            $table->string('status')->default('open_wait_admin');
            $table->string('type')->default('HowTo');
            $table->integer('datetime')->default(0);
        });

        $schema->create('gift_card', static function ($table): void {
            $table->increments('id');
            $table->string('card')->default('');
            $table->integer('balance')->default(0);
            $table->integer('create_time')->default(0);
            $table->integer('status')->default(0);
            $table->integer('use_time')->default(0);
            $table->integer('use_user')->default(0);
        });

        $schema->create('user_money_log', static function ($table): void {
            $table->increments('id');
            $table->integer('user_id')->default(0);
            $table->decimal('before', 12, 2)->default(0);
            $table->decimal('after', 12, 2)->default(0);
            $table->decimal('amount', 12, 2)->default(0);
            $table->string('remark')->default('');
            $table->integer('create_time')->default(0);
        });

        $schema->create('product', static function ($table): void {
            $table->increments('id');
            $table->string('type')->default('tabp');
            $table->string('name')->default('');
            $table->decimal('price', 12, 2)->default(0);
            $table->text('content');
            $table->text('limit');
            $table->integer('status')->default(1);
            $table->integer('create_time')->default(0);
            $table->integer('update_time')->default(0);
            $table->integer('sale_count')->default(0);
            $table->integer('stock')->default(-1);
        });

        $schema->create('email_queue', static function ($table): void {
            $table->increments('id');
            $table->string('to_email')->default('');
            $table->string('subject')->default('');
            $table->string('template')->default('');
            $table->text('array');
            $table->integer('time')->default(0);
            $table->integer('attempts')->default(0);
            $table->integer('next_attempt_at')->default(0);
            $table->text('last_error')->nullable();
        });

        $schema->create('user_traffic_rollover_log', static function ($table): void {
            $table->increments('id');
            $table->integer('user_id')->default(0);
            $table->integer('from_order_id')->default(0);
            $table->integer('to_order_id')->default(0);
            $table->bigInteger('eligible_bytes')->default(0);
            $table->decimal('rate', 8, 4)->default(0);
            $table->bigInteger('rollover_bytes')->default(0);
            $table->integer('created_at')->default(0);
        });

        $schema->create('user_traffic_exchange_log', static function ($table): void {
            $table->increments('id');
            $table->integer('user_id')->default(0);
            $table->integer('target_class')->default(1);
            $table->integer('days')->default(1);
            $table->bigInteger('cost_bytes')->default(0);
            $table->integer('from_class')->default(0);
            $table->string('from_expire')->nullable();
            $table->string('to_expire')->default('2026-12-31 00:00:00');
            $table->bigInteger('transfer_before')->default(0);
            $table->bigInteger('transfer_after')->default(0);
            $table->integer('created_at')->default(0);
        });

        $schema->create('node_user_ipv6_allocations', static function ($table): void {
            $table->increments('id');
            $table->integer('node_id')->default(0);
            $table->integer('user_id')->default(0);
            $table->integer('ipv6_epoch')->default(0);
            $table->string('ip')->default('');
            $table->integer('active')->default(1);
            $table->integer('rotated_at')->default(0);
            $table->integer('created_at')->default(0);
            $table->integer('updated_at')->default(0);
        });

        Config::query()->create(['item' => 'traffic_log_retention_days', 'value' => '7', 'type' => 'int']);
        Config::query()->create(['item' => 'subscribe_log_retention_days', 'value' => '7', 'type' => 'int']);
        Config::query()->create(['item' => 'last_daily_job_status', 'value' => 'success', 'type' => 'string']);
        Config::query()->create(['item' => 'last_daily_job_time', 'value' => '0', 'type' => 'string']);
        Config::query()->create(['item' => 'enable_detect_gfw', 'value' => '0', 'type' => 'bool']);
        Config::clearCache();
    }

    public function testDetectClientNameNormalizesCommonClients(): void
    {
        $this->assertSame('Clash Verge', Analytics::detectClientName('clash-verge/v1.7.7', 'clash'));
        $this->assertSame('Shadowrocket', Analytics::detectClientName('Shadowrocket/2150 CFNetwork/1490', 'ss'));
        $this->assertSame('sing-box', Analytics::detectClientName('SFI/1.9.3 (sing-box)', 'singbox'));
        $this->assertSame('Mihomo / Meta', Analytics::detectClientName('mihomo/1.18.0', 'clash'));
        $this->assertSame('Clash 订阅', Analytics::detectClientName('', 'clash'));

        $openClash = Analytics::detectClientAndOs('openclash/v0.46.0', 'clash');
        $this->assertSame('OpenClash', $openClash['client']);
        $this->assertSame('Router', $openClash['os']);
        $this->assertTrue($openClash['isKnown']);

        $unknown = Analytics::detectClientAndOs('WeirdAgent/1.0', 'clash');
        $this->assertSame('Clash 订阅', $unknown['client']);
        $this->assertFalse($unknown['isKnown']);

        $qx = Analytics::detectClientAndOs('', 'qx');
        $this->assertSame('Quantumult X', $qx['client']);
        $this->assertSame('iOS', $qx['os']);
        $this->assertTrue($qx['isKnown']);
    }

    public function testAggregateDailyStatPopulatesHourlyClientsAndCheckins(): void
    {
        $yesterday = date('Y-m-d', strtotime('-1 day'));
        $yTs = strtotime($yesterday . ' 12:00:00');

        User::query()->create([
            'user_name'          => 'alice',
            'email'              => 'alice@example.com',
            'class'              => 1,
            'reg_date'           => $yesterday . ' 09:00:00',
            'last_check_in_time' => $yTs,
            'is_inactive'        => 0,
        ]);

        Paylist::query()->create([
            'userid'   => 1,
            'total'    => 99.50,
            'status'   => 1,
            'gateway'  => 'alipay',
            'tradeno'  => 'T1',
            'datetime' => $yTs,
        ]);
        Invoice::query()->create([
            'user_id'     => 1,
            'order_id'    => 1,
            'price'       => 12.50,
            'status'      => 'refunded_balance',
            'update_time' => $yTs,
        ]);

        $hours = array_fill(0, 24, 0);
        $hours[21] = 1024 ** 3; // 1 GB raw at 21:00
        $billedHours = array_fill(0, 24, 0);
        $billedHours[21] = 2 * (1024 ** 3); // 2 GB billed (2x node)
        HourlyUsage::query()->create([
            'user_id'      => 1,
            'date'         => $yesterday,
            'usage'        => json_encode($hours),
            'billed_usage' => json_encode($billedHours),
        ]);

        SubscribeLog::query()->create([
            'user_id'            => 1,
            'type'               => 'clash',
            'request_time'       => $yTs,
            'request_user_agent' => 'clash-verge/1.6.0',
        ]);
        SubscribeLog::query()->create([
            'user_id'            => 1,
            'type'               => 'clash',
            'request_time'       => $yTs + 600,
            'request_user_agent' => 'clash-verge/1.6.0',
        ]);
        OnlineLog::query()->create([
            'user_id'   => 1,
            'ip'        => '::ffff:1.2.3.4',
            'node_id'   => 1,
            'kicked_at' => $yTs,
        ]);
        DetectLog::query()->create([
            'user_id'  => 1,
            'list_id'  => 1,
            'datetime' => $yTs,
            'node_id'  => 1,
        ]);

        (new Cron())->aggregateDailyStat();

        $stat = SiteDailyStat::where('date', $yesterday)->first();
        $this->assertNotNull($stat);
        $this->assertSame(1, (int) $stat->checkin_users);
        $this->assertSame(1, (int) $stat->active_traffic_users);
        $this->assertSame(1024 ** 3, (int) $stat->traffic);
        $this->assertSame(2 * (1024 ** 3), (int) $stat->billed_traffic);
        $this->assertSame(12.5, (float) $stat->refund_amount);
        $this->assertSame(1, (int) $stat->kick_count);
        $this->assertSame(1, (int) $stat->detect_hits);

        $decodedHours = json_decode((string) $stat->hourly_traffic, true);
        $this->assertCount(24, $decodedHours);
        $this->assertSame(1024 ** 3, (int) $decodedHours[21]);

        $decodedClients = json_decode((string) $stat->client_snapshot, true);
        $this->assertSame(['Clash Verge' => 1], $decodedClients);

        $decodedOs = json_decode((string) $stat->os_snapshot, true);
        $this->assertIsArray($decodedOs);
        $this->assertNotEmpty($decodedOs);
    }

    public function testRevenueAnalysisDistinguishesNewAndRenewalOrders(): void
    {
        $month = date('Y-m');
        $ts = strtotime($month . '-05 10:00:00');
        $oldTs = strtotime($month . '-01 00:00:00 -10 days');

        User::query()->create([
            'user_name' => 'newbuyer',
            'email'     => 'new@example.com',
            'money'     => 50.00,
            'reg_date'  => $month . '-02 08:00:00',
        ]);
        User::query()->create([
            'user_name' => 'oldbuyer',
            'email'     => 'old@example.com',
            'money'     => 10.00,
            'reg_date'  => date('Y-m-d H:i:s', $oldTs),
        ]);
        User::query()->create([
            'user_name' => 'googleuser',
            'email'     => 'g@example.com',
            'google_id' => 'g-12345',
            'reg_date'  => $month . '-03 12:00:00',
        ]);

        Product::query()->create([
            'id'      => 1,
            'type'    => 'tabp',
            'name'    => 'Pro - 月付',
            'price'   => 20.00,
            'content' => json_encode(['class' => 2, 'time' => 30, 'class_time' => 30, 'plan_group' => 'Pro', 'cycle_label' => 'monthly']),
            'limit'   => '{}',
        ]);

        // Old buyer had prior order before period
        Order::query()->create([
            'user_id'      => 2,
            'product_id'   => 1,
            'product_type' => 'tabp',
            'product_name' => 'Pro',
            'price'        => 30.00,
            'status'       => 'expired',
            'create_time'  => $oldTs,
        ]);

        // In-period orders: new buyer's 1st order ($20) + 2nd order ($20), old buyer's renewal ($50), plus topup ($100), cancelled ($15), pending ($10)
        Order::query()->create([
            'user_id'      => 1,
            'product_id'   => 1,
            'product_type' => 'tabp',
            'product_name' => 'Pro - 月付',
            'coupon'       => 'WELCOME',
            'price'        => 20.00,
            'status'       => 'activated',
            'auto_renew'   => 2,
            'create_time'  => $ts,
        ]);
        Order::query()->create([
            'user_id'      => 1,
            'product_id'   => 2,
            'product_type' => 'bandwidth',
            'product_name' => 'Pack',
            'price'        => 20.00,
            'status'       => 'activated',
            'create_time'  => $ts + 60,
        ]);
        Order::query()->create([
            'user_id'      => 2,
            'product_id'   => 1,
            'product_type' => 'tabp',
            'product_name' => 'Pro - 月付',
            'price'        => 50.00,
            'status'       => 'activated',
            'auto_renew'   => 1,
            'create_time'  => $ts + 120,
        ]);
        // Balance topup order should be tracked separately and NOT double-counted into plan revenue
        Order::query()->create([
            'user_id'      => 1,
            'product_id'   => 0,
            'product_type' => 'topup',
            'product_name' => '余额充值',
            'price'        => 100.00,
            'status'       => 'activated',
            'create_time'  => $ts + 150,
        ]);
        Order::query()->create([
            'user_id'      => 3,
            'product_id'   => 1,
            'product_type' => 'tabp',
            'product_name' => 'Pro - 月付',
            'price'        => 15.00,
            'status'       => 'cancelled',
            'create_time'  => $ts + 180,
        ]);
        Order::query()->create([
            'user_id'      => 3,
            'product_id'   => 1,
            'product_type' => 'tabp',
            'product_name' => 'Pro - 月付',
            'price'        => 10.00,
            'status'       => 'pending_payment',
            'create_time'  => $ts + 210,
        ]);

        Paylist::query()->create([
            'userid'   => 1,
            'total'    => 40.00,
            'status'   => 1,
            'gateway'  => 'stripe',
            'tradeno'  => 'S1',
            'datetime' => $ts,
        ]);
        Invoice::query()->create([
            'user_id'  => 1,
            'order_id' => 2,
            'price'    => 40.00,
            'status'   => 'paid_gateway',
            'pay_time' => $ts,
        ]);
        Invoice::query()->create([
            'user_id'     => 1,
            'order_id'    => 3,
            'price'       => 10.00,
            'status'      => 'refunded_balance',
            'update_time' => $ts,
        ]);

        UserMoneyLog::query()->create([
            'user_id'     => 1,
            'before'      => 0,
            'after'       => 100,
            'amount'      => 100.00,
            'remark'      => '支付宝充值',
            'create_time' => $ts,
        ]);
        UserMoneyLog::query()->create([
            'user_id'     => 1,
            'before'      => 100,
            'after'       => 80,
            'amount'      => -20.00,
            'remark'      => '购买套餐',
            'create_time' => $ts + 30,
        ]);

        $res = Analytics::getRevenueAnalysis('month', $month, date('Y'));
        $this->assertSame(1, $res['purchaseMix']['newCount']);
        $this->assertSame(20.0, $res['purchaseMix']['newRevenue']);
        $this->assertSame(2, $res['purchaseMix']['renewalCount']);
        $this->assertSame(70.0, $res['purchaseMix']['renewalRevenue']);
        $this->assertSame(90.0, $res['summary']['totalRevenue']);
        $this->assertSame(1, $res['summary']['topupOrders']);
        $this->assertSame(100.0, $res['summary']['topupRevenue']);
        $this->assertSame(10.0, $res['summary']['refundAmount']);
        $this->assertSame(30.0, $res['summary']['netCashIncome']);
        $this->assertSame(1, $res['autoRenew']['failedCount']);
        $this->assertSame(1, $res['autoRenew']['enabledCount']);
        $this->assertSame('WELCOME', $res['topCoupons'][0]['code']);
        $this->assertSame(6, $res['orderFunnel']['createdOrders']);
        $this->assertSame(4, $res['orderFunnel']['paidOrders']);
        $this->assertSame(1, $res['orderFunnel']['cancelledOrders']);
        $this->assertSame(1, $res['orderFunnel']['pendingOrders']);
        $this->assertNotEmpty($res['planGroups']);
        $this->assertNotEmpty($res['planCycles']);
        $this->assertSame(60.0, $res['balanceHealth']['totalUserBalance']);
        $this->assertSame(100.0, $res['balanceHealth']['topupIn']);
        $this->assertSame(20.0, $res['balanceHealth']['periodOutflow']);
        $googleChannel = array_values(array_filter($res['regChannels'], static fn (array $c): bool => $c['channel'] === 'Google OAuth'));
        $this->assertCount(1, $googleChannel);
        $this->assertSame(1, $googleChannel[0]['registered']);
    }

    public function testTrafficAndClientFallbackDoesNotDoubleCountAggregatedDays(): void
    {
        $yesterday = date('Y-m-d', strtotime('-1 day'));
        $today = date('Y-m-d');
        $month = date('Y-m');

        $yHours = array_fill(0, 24, 0);
        $yHours[0] = 2 * (1024 ** 3);
        SiteDailyStat::query()->create([
            'date'            => $yesterday,
            'income'          => 0,
            'new_users'       => 0,
            'active_users'    => 1,
            'traffic'         => 2 * (1024 ** 3),
            'class_snapshot'  => '{}',
            'hourly_traffic'  => json_encode($yHours),
            'client_snapshot' => json_encode(['Shadowrocket' => 5]),
            'checkin_users'   => 1,
        ]);

        // Duplicate raw hourly row for yesterday (should be skipped) + fresh row for today (should be included)
        HourlyUsage::query()->create(['user_id' => 1, 'date' => $yesterday, 'usage' => json_encode($yHours)]);
        $tHours = array_fill(0, 24, 0);
        $tHours[0] = 1024 ** 3;
        HourlyUsage::query()->create(['user_id' => 1, 'date' => $today, 'usage' => json_encode($tHours)]);

        $res = Analytics::getTrafficAndClientStats('month', $month, date('Y'));
        if (substr($yesterday, 0, 7) === $month) {
            $this->assertSame(0, $res['peakHour']);
            $this->assertSame(2, $res['daysCount']);
            $this->assertSame(1.5, $res['peakAvgGb']);
            $this->assertSame(3.0, $res['peakGb']);
            $this->assertSame('Shadowrocket', $res['clients'][0]['name']);
            $this->assertSame(5, $res['clients'][0]['count']);
        } else {
            $this->assertSame(1.0, $res['peakGb']);
        }
    }

    public function testNodeRetentionAndReferrals(): void
    {
        $month = date('Y-m');
        $now = time();

        User::query()->create([
            'user_name'     => 'expiringUser',
            'email'         => 'exp@example.com',
            'class'         => 1,
            'class_expire'  => date('Y-m-d H:i:s', $now + 2 * 86400),
            'last_use_time' => $now - 10 * 86400,
        ]);
        User::query()->create([
            'user_name' => 'kol',
            'email'     => 'kol@example.com',
        ]);

        Node::query()->create([
            'name'                 => 'HK-01',
            'type'                 => 1,
            'sort'                 => 14,
            'node_bandwidth'       => 85 * (1024 ** 3),
            'node_bandwidth_limit' => 100 * (1024 ** 3),
            'node_heartbeat'       => $now,
            'online_user'          => 12,
        ]);

        Payback::query()->create([
            'total'      => 100.00,
            'userid'     => 1,
            'ref_by'     => 2,
            'ref_get'    => 15.00,
            'invoice_id' => 1,
            'datetime'   => $now,
        ]);

        $res = Analytics::getNodeAndRetentionStats('month', $month, date('Y'));
        $this->assertSame(1, $res['nodeStats']['summary']['nearLimitCount']);
        $this->assertSame(85.0, $res['nodeStats']['nodes'][0]['usage_percent']);
        $this->assertSame(1, $res['retention']['expiring7DaysCount']);
        $this->assertSame(1, $res['retention']['expiringNoAutoRenewCount']);
        $this->assertSame(1, $res['retention']['silentPaidCount']);
        $this->assertSame(100.0, $res['referrals']['summary']['totalSales']);
        $this->assertSame('kol', $res['referrals']['topReferrers'][0]['user_name']);
    }

    public function testDayModeReturnsHourlyBreakdownAndLiveTodayStats(): void
    {
        $today = date('Y-m-d');
        $yesterday = date('Y-m-d', strtotime('-1 day'));
        $now = time();
        $curHour = (int) date('H', $now);
        $yNoon = strtotime($yesterday . ' 12:00:00');

        $yHours = array_fill(0, 24, 0);
        $yHours[10] = 2 * (1024 ** 3);
        SiteDailyStat::query()->create([
            'date'            => $yesterday,
            'income'          => 50.00,
            'new_users'       => 3,
            'active_users'    => 10,
            'traffic'         => 2 * (1024 ** 3),
            'class_snapshot'  => json_encode(['1' => 10]),
            'hourly_traffic'  => json_encode($yHours),
            'client_snapshot' => json_encode(['Shadowrocket' => 2]),
            'checkin_users'   => 4,
        ]);

        User::query()->create([
            'user_name'          => 'todayUser',
            'email'              => 'today@example.com',
            'class'              => 2,
            'reg_date'           => $today . ' ' . date('H:i:s', $now),
            'last_check_in_time' => $now,
            'is_inactive'        => 0,
        ]);

        Paylist::query()->create([
            'userid'   => 1,
            'total'    => 88.50,
            'status'   => 1,
            'gateway'  => 'alipay',
            'tradeno'  => 'TODAY1',
            'datetime' => $now,
        ]);

        Order::query()->create([
            'user_id'      => 1,
            'product_id'   => 1,
            'product_type' => 'tabp',
            'product_name' => 'Today Plan',
            'price'        => 88.50,
            'status'       => 'activated',
            'create_time'  => $now,
        ]);
        Order::query()->create([
            'user_id'      => 2,
            'product_id'   => 2,
            'product_type' => 'tabp',
            'product_name' => 'Yesterday Plan',
            'price'        => 50.00,
            'status'       => 'activated',
            'create_time'  => $yNoon,
        ]);

        $tHours = array_fill(0, 24, 0);
        $tHours[$curHour] = 3 * (1024 ** 3);
        HourlyUsage::query()->create([
            'user_id' => 1,
            'date'    => $today,
            'usage'   => json_encode($tHours),
        ]);

        $todayStats = Analytics::getSiteDailyStats($today);
        $this->assertCount(24, $todayStats['hours']);
        $this->assertTrue($todayStats['isLive']);
        $this->assertSame(88.5, $todayStats['income'][$curHour]);
        $this->assertSame(1, $todayStats['newUsers'][$curHour]);
        $this->assertSame(3.0, $todayStats['trafficGb'][$curHour]);
        $this->assertSame(88.5, $todayStats['summary']['income']);
        $this->assertSame(1, $todayStats['summary']['newUsers']);
        $this->assertSame(1, $todayStats['summary']['activeUsers']);
        $this->assertSame(1, $todayStats['summary']['checkinUsers']);

        $yesterdayStats = Analytics::getSiteDailyStats($yesterday);
        $this->assertFalse($yesterdayStats['isLive']);
        $this->assertSame(2.0, $yesterdayStats['trafficGb'][10]);
        $this->assertSame(50.0, $yesterdayStats['summary']['income']);
        $this->assertSame(10, $yesterdayStats['summary']['activeUsers']);
        $this->assertSame(4, $yesterdayStats['summary']['checkinUsers']);

        $todaySales = Analytics::getProductSalesRankingByDate($today);
        $this->assertCount(1, $todaySales);
        $this->assertSame('Today Plan', $todaySales[0]['product_name']);

        $todayRev = Analytics::getRevenueAnalysis('day', date('Y-m'), date('Y'), $today);
        $this->assertSame(88.5, $todayRev['summary']['totalRevenue']);

        $monthly = Analytics::getSiteDailyByMonth(date('Y-m'));
        $this->assertContains($today, $monthly['dates']);
        $expectedMonthlyIncome = substr($yesterday, 0, 7) === date('Y-m') ? 138.5 : 88.5;
        $this->assertSame($expectedMonthlyIncome, array_sum($monthly['income']));
    }

    public function testInvalidMonthAndYearFallBackSafely(): void
    {
        $day = Analytics::getSiteDailyStats('2026-99-99');
        $this->assertSame(date('Y-m-d'), $day['date']);
        $this->assertCount(24, $day['hours']);

        $daily = Analytics::getSiteDailyByMonth('2026-99');
        $this->assertArrayHasKey('dates', $daily);
        $this->assertArrayHasKey('incomeComparison', $daily);

        $salesByDate = Analytics::getProductSalesRankingByDate('not-a-date');
        $this->assertIsArray($salesByDate);

        $sales = Analytics::getProductSalesRanking('2026-99');
        $this->assertIsArray($sales);

        $yearly = Analytics::getProductSalesRankingByYear('invalid');
        $this->assertIsArray($yearly);
    }

    public function testTrafficBilledEfficiencyTopUsersAndUnknownUas(): void
    {
        $today = date('Y-m-d');
        $now = time();

        User::query()->create([
            'user_name'       => 'heavy',
            'email'           => 'heavy@example.com',
            'class'           => 2,
            'u'               => 1024 ** 3,
            'd'               => 2 * (1024 ** 3),
            'transfer_enable' => 10 * (1024 ** 3),
        ]);

        $rawHours = array_fill(0, 24, 0);
        $rawHours[14] = 1024 ** 3;
        $billedHours = array_fill(0, 24, 0);
        $billedHours[14] = 2 * (1024 ** 3);
        HourlyUsage::query()->create([
            'user_id'      => 1,
            'date'         => $today,
            'usage'        => json_encode($rawHours),
            'billed_usage' => json_encode($billedHours),
        ]);

        SubscribeLog::query()->create([
            'user_id'            => 1,
            'type'               => 'clash',
            'request_time'       => $now,
            'request_user_agent' => 'WeirdProxy/0.9',
        ]);
        Order::query()->create([
            'user_id'         => 1,
            'product_id'      => 1,
            'product_type'    => 'tabp',
            'product_name'    => 'VIP2',
            'product_content' => json_encode(['class' => 2]),
            'price'           => 60.00,
            'status'          => 'activated',
            'create_time'     => $now,
        ]);

        $res = Analytics::getTrafficAndClientStats('day', date('Y-m'), date('Y'), $today);
        $this->assertSame(1024 ** 3, $res['totalBytes']);
        $this->assertSame(2 * (1024 ** 3), $res['totalBilledBytes']);
        $this->assertSame(2.0, $res['avgTrafficRate']);
        $this->assertSame('heavy', $res['topTrafficUsers'][0]['user_name']);
        $this->assertSame(2 * (1024 ** 3), $res['topTrafficUsers'][0]['billed_bytes']);
        $this->assertSame('WeirdProxy/0.9', $res['unknownUas'][0]['ua']);
        $this->assertSame(1, $res['unknownUas'][0]['users']);
        $this->assertNotEmpty($res['classTrafficEfficiency']);
        $this->assertSame('2', $res['classTrafficEfficiency'][0]['class']);
        $this->assertSame(60.0, $res['classTrafficEfficiency'][0]['revenue']);
    }

    public function testCohortsGiftCardsExpiredSubscribersAndPaidNeverUsed(): void
    {
        $now = time();
        $month = date('Y-m');

        User::query()->create([
            'user_name'     => 'neverUsed',
            'email'         => 'never@example.com',
            'class'         => 1,
            'class_expire'  => date('Y-m-d H:i:s', $now + 10 * 86400),
            'reg_date'      => $month . '-01 10:00:00',
            'last_use_time' => 0,
        ]);
        User::query()->create([
            'user_name'     => 'expiredSub',
            'email'         => 'expsub@example.com',
            'class'         => 0,
            'class_expire'  => date('Y-m-d H:i:s', $now - 3600),
            'reg_date'      => $month . '-02 10:00:00',
            'last_use_time' => $now - 86400,
        ]);

        Order::query()->create([
            'user_id'      => 1,
            'product_id'   => 1,
            'product_type' => 'tabp',
            'product_name' => 'Pro',
            'price'        => 30.00,
            'status'       => 'activated',
            'create_time'  => $now,
        ]);
        Order::query()->create([
            'user_id'      => 1,
            'product_id'   => 1,
            'product_type' => 'tabp',
            'product_name' => 'Pro',
            'price'        => 30.00,
            'status'       => 'activated',
            'create_time'  => $now + 60,
        ]);

        SubscribeLog::query()->create([
            'user_id'            => 2,
            'type'               => 'clash',
            'request_time'       => $now,
            'request_user_agent' => 'clash-verge/v1.7.7',
        ]);

        Node::query()->create([
            'name'           => 'JP-01',
            'type'           => 1,
            'sort'           => 14,
            'node_group'     => 2,
            'gfw_block'      => 1,
            'node_heartbeat' => $now,
            'online_user'    => 3,
        ]);

        GiftCard::query()->create([
            'card'        => 'GC-USED',
            'balance'     => 50,
            'create_time' => $now - 3600,
            'status'      => 1,
            'use_time'    => $now,
            'use_user'    => 1,
        ]);
        GiftCard::query()->create([
            'card'        => 'GC-UNUSED',
            'balance'     => 25,
            'create_time' => $now - 3600,
            'status'      => 0,
        ]);

        $resDisabled = Analytics::getNodeAndRetentionStats('month', $month, date('Y'));
        $this->assertFalse($resDisabled['nodeStats']['summary']['gfwDetectEnabled']);
        $this->assertSame(0, $resDisabled['nodeStats']['summary']['blockedNodes']);
        $this->assertFalse($resDisabled['nodeStats']['nodes'][0]['gfw_block']);

        Config::set('enable_detect_gfw', '1');
        Config::clearCache();
        $res = Analytics::getNodeAndRetentionStats('month', $month, date('Y'));
        Config::set('enable_detect_gfw', '0');
        Config::clearCache();

        $this->assertTrue($res['nodeStats']['summary']['gfwDetectEnabled']);
        $this->assertSame(1, $res['nodeStats']['summary']['blockedNodes']);
        $this->assertSame(2, $res['nodeStats']['nodeGroups'][0]['group']);
        $this->assertSame(1, $res['retention']['paidNeverUsedCount']);
        $this->assertSame('neverUsed', $res['retention']['paidNeverUsedUsers'][0]['user_name']);
        $this->assertSame(1, $res['retention']['expiredSubCount']);
        $this->assertSame('expiredSub', $res['retention']['expiredSubUsers'][0]['user_name']);
        $this->assertSame(1, $res['giftCards']['usedCount']);
        $this->assertSame(50.0, $res['giftCards']['usedAmount']);
        $this->assertSame(1, $res['giftCards']['unusedCount']);
        $this->assertSame(25.0, $res['giftCards']['unusedAmount']);
        $this->assertCount(6, $res['cohorts']);
        $currentCohort = $res['cohorts'][5];
        $this->assertSame($month, $currentCohort['month']);
        $this->assertSame(2, $currentCohort['regUsers']);
        $this->assertSame(1, $currentCohort['paidUsers']);
        $this->assertSame(1, $currentCohort['repeatBuyers']);
        $this->assertSame(60.0, $currentCohort['totalLtv']);
    }

    public function testSecurityAndTicketStatsAndHealthAlert(): void
    {
        $today = date('Y-m-d');
        $now = time();

        User::query()->create([
            'user_name' => 'secuser',
            'email'     => 'sec@example.com',
        ]);
        Node::query()->create([
            'name'             => 'US-01',
            'type'             => 1,
            'user_ipv6_prefix' => '2001:db8::/64',
            'user_ipv6_status' => UserIPv6::STATUS_FALLBACK,
        ]);

        OnlineLog::query()->create([
            'user_id'   => 1,
            'ip'        => '::ffff:1.2.3.4',
            'node_id'   => 1,
            'last_time' => $now,
            'kicked_at' => $now,
        ]);
        OnlineLog::query()->create([
            'user_id'   => 1,
            'ip'        => '5.6.7.8',
            'node_id'   => 1,
            'last_time' => $now,
            'kicked_at' => 0,
        ]);

        DetectRule::query()->create([
            'name'  => 'No BT',
            'text'  => 'BT',
            'regex' => 'BitTorrent',
            'type'  => 1,
        ]);
        DetectLog::query()->create([
            'user_id'  => 1,
            'list_id'  => 1,
            'datetime' => $now,
            'node_id'  => 1,
        ]);
        DetectBanLog::query()->create([
            'user_id'           => 1,
            'detect_number'     => 3,
            'ban_time'          => 30,
            'start_time'        => $now - 60,
            'end_time'          => $now,
            'all_detect_number' => 5,
        ]);

        LoginIp::query()->create(['userid' => 1, 'ip' => '9.9.9.9', 'datetime' => $now, 'type' => 1]);
        LoginIp::query()->create(['userid' => 1, 'ip' => '8.8.8.8', 'datetime' => $now, 'type' => 0]);

        UserSession::query()->create([
            'user_id'     => 1,
            'token_hash'  => 'hash1',
            'device_type' => 'desktop',
            'user_agent'  => 'Mozilla/5.0',
            'expires_at'  => $now + 3600,
        ]);

        Ticket::query()->create([
            'title'    => 'Cannot connect',
            'content'  => 'help',
            'userid'   => 1,
            'status'   => 'open_wait_admin',
            'type'     => 'HowTo',
            'datetime' => $now,
        ]);
        Ticket::query()->create([
            'title'    => 'Refund',
            'content'  => 'done',
            'userid'   => 1,
            'status'   => 'closed',
            'type'     => 'billing',
            'datetime' => $now,
        ]);

        EmailQueue::query()->create([
            'to_email'   => 'sec@example.com',
            'subject'    => 'Test',
            'template'   => 'test.tpl',
            'array'      => '{}',
            'time'       => $now - 900,
            'attempts'   => 1,
            'last_error' => 'SMTP timeout',
        ]);
        Config::set('last_daily_job_status', 'error');
        Config::set('last_daily_job_time', (string) ($now - 27 * 3600));
        Config::clearCache();

        $sec = Analytics::getSecurityAndTicketStats('day', date('Y-m'), date('Y'), $today);
        $this->assertSame(1, $sec['ipSecurity']['kickCountPeriod']);
        $this->assertSame(1, $sec['ipSecurity']['activeOnlineNow']);
        $this->assertSame('1.2.3.4', $sec['ipSecurity']['recentKicks'][0]['ip']);
        $this->assertSame(1, $sec['ipSecurity']['recentKicks'][0]['node_id']);
        $this->assertSame(1, $sec['detect']['hitsCount']);
        $this->assertSame(1, $sec['detect']['bansCount']);
        $this->assertSame('No BT', $sec['detect']['topRules'][0]['name']);
        $this->assertSame(2, $sec['loginSecurity']['totalLogins']);
        $this->assertSame(1, $sec['loginSecurity']['failedLogins']);
        $this->assertSame(50.0, $sec['loginSecurity']['failureRate']);
        $this->assertSame(1, $sec['webSessions']['totalActive']);
        $this->assertSame(1, $sec['tickets']['backlogAdmin']);
        $this->assertSame(2, $sec['tickets']['periodTotal']);
        $this->assertSame(1, $sec['tickets']['closedInPeriod']);
        $this->assertSame('使用疑问', $sec['tickets']['waitingList'][0]['type']);

        $health = Analytics::getSystemHealthAlert();
        Config::set('last_daily_job_status', 'success');
        Config::set('last_daily_job_time', '0');
        Config::clearCache();
        $this->assertFalse($health['dailyJobOk']);
        $this->assertTrue($health['dailyJobStale']);
        $this->assertGreaterThanOrEqual(27, $health['dailyJobAgeHours']);
        $this->assertSame(1, $health['ipv6FallbackCount']);
        $this->assertSame(1, $health['emailFailedCount']);
        $this->assertSame(0, $health['emailPendingCount']);
        $this->assertTrue($health['hasIssue']);
    }

    public function testAggregateDailyStatFallsBackToRawWhenBilledUsageEmptyAndScalesHistoricalDay(): void
    {
        $yesterday = date('Y-m-d', strtotime('-1 day'));
        $rawHours = array_fill(0, 24, 0);
        $rawHours[8] = 2 * (1024 ** 3);
        HourlyUsage::query()->create([
            'user_id'      => 1,
            'date'         => $yesterday,
            'usage'        => json_encode($rawHours),
            'billed_usage' => '{}',
        ]);

        (new Cron())->aggregateDailyStat();

        $stat = SiteDailyStat::where('date', $yesterday)->first();
        $this->assertNotNull($stat);
        $this->assertSame(2 * (1024 ** 3), (int) $stat->traffic);
        $this->assertSame(2 * (1024 ** 3), (int) $stat->billed_traffic);

        // Older date beyond hourly_usage retention still scales hourly billed curve proportionally
        $oldDate = date('Y-m-d', strtotime('-15 days'));
        $oldHours = array_fill(0, 24, 0);
        $oldHours[12] = 1024 ** 3;
        SiteDailyStat::query()->create([
            'date'            => $oldDate,
            'traffic'         => 1024 ** 3,
            'billed_traffic'  => 2 * (1024 ** 3),
            'hourly_traffic'  => json_encode($oldHours),
            'class_snapshot'  => '{}',
            'client_snapshot' => '{}',
        ]);

        $day = Analytics::getSiteDailyStats($oldDate);
        $this->assertSame(1.0, $day['trafficGb'][12]);
        $this->assertSame(2.0, $day['billedTrafficGb'][12]);
        $this->assertSame(2.0, $day['summary']['billedTrafficGb']);
    }

    public function testUncappedNodesDecemberFeatureMetricsAndSinglePassHourlyScan(): void
    {
        $now = time();
        $today = date('Y-m-d', $now);
        $month = date('Y-m', $now);
        $gib = 1024 ** 3;

        $u1 = User::query()->create([
            'user_name'                  => 'rollover_u1',
            'email'                      => 'u1@example.com',
            'class'                      => 1,
            'transfer_enable'            => 100 * $gib,
            'rollover_traffic'           => 20 * $gib,
            'pending_rollover_traffic'   => 10 * $gib,
            'pending_rollover_expire_at' => $now + 3600,
        ]);
        User::query()->create([
            'user_name'                  => 'expired_pending_u2',
            'email'                      => 'u2@example.com',
            'class'                      => 1,
            'pending_rollover_traffic'   => 15 * $gib,
            'pending_rollover_expire_at' => $now - 60,
        ]);

        for ($i = 1; $i <= 105; $i++) {
            Node::query()->create([
                'name'             => 'Node-' . $i,
                'type'             => 1,
                'sort'             => 14,
                'node_group'       => 1,
                'node_heartbeat'   => $now,
                'user_ipv6_prefix' => $i === 1 ? '2001:db8:1::/64' : ($i === 2 ? '2001:db8:2::/64' : null),
                'user_ipv6_status' => $i === 1 ? UserIPv6::STATUS_OK : ($i === 2 ? UserIPv6::STATUS_FALLBACK : UserIPv6::STATUS_UNKNOWN),
            ]);
        }

        UserTrafficRolloverLog::query()->create([
            'user_id'        => $u1->id,
            'from_order_id'  => 1,
            'to_order_id'    => 2,
            'eligible_bytes' => 40 * $gib,
            'rate'           => 0.5,
            'rollover_bytes' => 20 * $gib,
            'created_at'     => $now,
        ]);

        UserTrafficExchangeLog::query()->create([
            'user_id'         => $u1->id,
            'target_class'    => 2,
            'days'            => 3,
            'cost_bytes'      => 30 * $gib,
            'from_class'      => 1,
            'to_expire'       => date('Y-m-d H:i:s', $now + 3 * 86400),
            'transfer_before' => 100 * $gib,
            'transfer_after'  => 70 * $gib,
            'created_at'      => $now,
        ]);

        NodeUserIPv6Allocation::query()->create([
            'node_id'    => 1,
            'user_id'    => $u1->id,
            'ipv6_epoch' => 1,
            'ip'         => '2001:db8:1::10',
            'active'     => 1,
            'rotated_at' => $now,
            'created_at' => $now,
            'updated_at' => $now,
        ]);
        NodeUserIPv6Allocation::query()->create([
            'node_id'    => 1,
            'user_id'    => $u1->id,
            'ipv6_epoch' => 0,
            'ip'         => '2001:db8:1::9',
            'active'     => 0,
            'rotated_at' => 0,
            'created_at' => $now - 600,
            'updated_at' => $now,
        ]);

        $hours = array_fill(0, 24, 0);
        $hours[9] = 3 * $gib;
        $billedHours = array_fill(0, 24, 0);
        $billedHours[9] = 6 * $gib;
        HourlyUsage::query()->create([
            'user_id'      => $u1->id,
            'date'         => $today,
            'usage'        => json_encode($hours),
            'billed_usage' => json_encode($billedHours),
        ]);

        $nodeRes = Analytics::getNodeAndRetentionStats('month', $month, date('Y'), $today);
        $this->assertSame(105, $nodeRes['nodeStats']['summary']['totalNodes']);
        $this->assertCount(105, $nodeRes['nodeStats']['nodes']);
        $this->assertSame(2, $nodeRes['nodeStats']['summary']['ipv6EnabledNodes']);
        $this->assertSame(1, $nodeRes['nodeStats']['summary']['ipv6HealthyNodes']);
        $this->assertSame(1, $nodeRes['nodeStats']['summary']['ipv6FallbackNodes']);
        $this->assertSame(1, $nodeRes['nodeStats']['nodeGroups'][0]['ipv6FallbackNodes']);

        $this->assertSame(1, $nodeRes['rollover']['periodCount']);
        $this->assertSame(20 * $gib, $nodeRes['rollover']['periodRolloverBytes']);
        $this->assertSame(20 * $gib, $nodeRes['rollover']['activeRolloverBytes']);
        $this->assertSame(1, $nodeRes['rollover']['pendingUsers']);
        $this->assertSame(10 * $gib, $nodeRes['rollover']['pendingBytes']);

        $this->assertSame(1, $nodeRes['exchange']['periodCount']);
        $this->assertSame(3, $nodeRes['exchange']['periodDays']);
        $this->assertSame(30 * $gib, $nodeRes['exchange']['periodCostBytes']);
        $this->assertSame(2, $nodeRes['exchange']['byClass'][0]['class']);

        $this->assertSame(1, $nodeRes['ipv6Stats']['activeAllocations']);
        $this->assertSame(1, $nodeRes['ipv6Stats']['periodRotations']);
        $this->assertSame(1, $nodeRes['ipv6Stats']['periodRotatedUsers']);

        $trafficRes = Analytics::getTrafficAndClientStats('day', $month, date('Y'), $today);
        $this->assertTrue($trafficRes['hasFallback']);
        $this->assertSame(3.0, $trafficRes['hourlyGb'][9]);
        $this->assertSame(6 * $gib, $trafficRes['hourlyBilledBytes'][9]);
        $this->assertSame('rollover_u1', $trafficRes['topTrafficUsers'][0]['user_name']);
        $this->assertSame(3 * $gib, $trafficRes['topTrafficUsers'][0]['raw_bytes']);
        $this->assertSame(6 * $gib, $trafficRes['topTrafficUsers'][0]['billed_bytes']);
    }
}
