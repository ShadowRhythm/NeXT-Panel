<?php

declare(strict_types=1);

namespace Tests\Unit\Services;

use App\Controllers\ServerAPI\UserController as ServerApiUserController;
use App\Controllers\WebAPI\UserController as WebApiUserController;
use App\Models\HourlyUsage;
use App\Models\Node;
use App\Models\User;
use App\Services\NodeTrafficService;
use GuzzleHttp\Psr7\HttpFactory;
use Illuminate\Database\Capsule\Manager;
use PHPUnit\Framework\TestCase;
use Slim\Http\Factory\DecoratedResponseFactory;
use Slim\Http\Factory\DecoratedServerRequestFactory;
use function array_fill;
use function date;
use function json_decode;
use function json_encode;

final class NodeTrafficBatchTest extends TestCase
{
    private Manager $database;

    protected function setUp(): void
    {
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
        $this->database->table('config')->insert([
            ['item' => 'traffic_log', 'value' => '1', 'type' => 'bool'],
            ['item' => 'keep_connect', 'value' => '0', 'type' => 'bool'],
        ]);

        $schema->create('user', static function ($table): void {
            $table->increments('id');
            $table->integer('class')->default(0);
            $table->integer('node_group')->default(0);
            $table->integer('is_banned')->default(0);
            $table->integer('is_admin')->default(0);
            $table->integer('is_inactive')->default(1);
            $table->integer('u')->default(0);
            $table->integer('d')->default(0);
            $table->integer('transfer_total')->default(0);
            $table->integer('transfer_today')->default(0);
            $table->integer('transfer_enable')->default(100000);
            $table->integer('last_use_time')->default(0);
            $table->integer('node_speedlimit')->default(0);
            $table->integer('node_iplimit')->default(0);
            $table->string('method')->default('aes-128-gcm');
            $table->integer('port')->default(10000);
            $table->string('passwd')->default('pass');
            $table->string('uuid')->default('uuid-1');
        });

        $schema->create('node', static function ($table): void {
            $table->increments('id');
            $table->integer('type')->default(1);
            $table->integer('sort')->default(14);
            $table->integer('node_class')->default(0);
            $table->integer('node_group')->default(0);
            $table->integer('node_bandwidth')->default(0);
            $table->integer('node_bandwidth_limit')->default(0);
            $table->float('traffic_rate')->default(1.0);
            $table->integer('is_dynamic_rate')->default(0);
            $table->text('dynamic_rate_config')->nullable();
            $table->integer('dynamic_rate_type')->default(0);
            $table->text('custom_config')->nullable();
            $table->integer('node_heartbeat')->default(0);
            $table->integer('online_user')->default(0);
        });

        $schema->create('hourly_usage', static function ($table): void {
            $table->increments('id');
            $table->integer('user_id')->default(0);
            $table->string('date');
            $table->text('usage');
            $table->text('billed_usage')->nullable();
        });
    }

    public function testBatchUserAndHourlyTrafficUpdatesWorkAcrossMultipleUsers(): void
    {
        $today = date('Y-m-d');
        $curHour = (int) date('H');

        User::query()->insert([
            ['id' => 5, 'u' => 100, 'd' => 200, 'transfer_total' => 300, 'transfer_today' => 300, 'is_inactive' => 1],
            ['id' => 2, 'u' => 10, 'd' => 20, 'transfer_total' => 30, 'transfer_today' => 30, 'is_inactive' => 1],
        ]);

        $seedHours = array_fill(0, 24, 0);
        $seedHours[$curHour] = 500;
        HourlyUsage::query()->create([
            'user_id' => 5,
            'date' => $today,
            'usage' => json_encode($seedHours),
            'billed_usage' => json_encode($seedHours),
        ]);

        Node::query()->insert([
            'id' => 1,
            'traffic_rate' => 2.0,
            'node_bandwidth' => 1000,
        ]);

        /** @var Node $node */
        $node = Node::findOrFail(1);
        $now = 1_700_000_000;

        $sum = NodeTrafficService::recordNodeTraffic($node, [
            (object) ['user_id' => 5, 'u' => 100, 'd' => 400],
            (object) ['user_id' => 5, 'u' => 50, 'd' => 50],
            (object) ['user_id' => 2, 'u' => 300, 'd' => 700],
        ], null, $now);

        self::assertSame(1600, $sum);

        $u5 = User::findOrFail(5);
        self::assertSame(400, (int) $u5->u); // 100 + (100+50)*2
        self::assertSame(1100, (int) $u5->d); // 200 + (400+50)*2
        self::assertSame(900, (int) $u5->transfer_total); // 300 + 600 raw
        self::assertSame(1500, (int) $u5->transfer_today); // 300 + 1200 billed
        self::assertSame($now, (int) $u5->last_use_time);
        self::assertSame(0, (int) $u5->is_inactive);

        $u2 = User::findOrFail(2);
        self::assertSame(610, (int) $u2->u);
        self::assertSame(1420, (int) $u2->d);
        self::assertSame(1030, (int) $u2->transfer_total);
        self::assertSame(2030, (int) $u2->transfer_today);
        self::assertSame($now, (int) $u2->last_use_time);

        $n1 = Node::findOrFail(1);
        self::assertSame(2600, (int) $n1->node_bandwidth);

        $h5 = HourlyUsage::where('user_id', 5)->where('date', $today)->firstOrFail();
        $h5Raw = json_decode((string) $h5->usage, true);
        $h5Billed = json_decode((string) $h5->billed_usage, true);
        self::assertSame(1100, $h5Raw[$curHour]);
        self::assertSame(1700, $h5Billed[$curHour]);

        $h2 = HourlyUsage::where('user_id', 2)->where('date', $today)->firstOrFail();
        $h2Raw = json_decode((string) $h2->usage, true);
        $h2Billed = json_decode((string) $h2->billed_usage, true);
        self::assertSame(1000, $h2Raw[$curHour]);
        self::assertSame(2000, $h2Billed[$curHour]);
    }

    public function testServerApiAndWebApiUsersReturnConsistentPayload(): void
    {
        User::query()->insert([
            'id' => 11,
            'class' => 1,
            'node_group' => 0,
            'is_banned' => 0,
            'is_admin' => 0,
            'transfer_enable' => 10000,
            'node_speedlimit' => 20,
            'node_iplimit' => 0,
            'uuid' => 'uuid-11',
            'passwd' => 'pass-11',
        ]);

        Node::query()->insert([
            'id' => 7,
            'type' => 1,
            'sort' => 14,
            'node_class' => 1,
            'node_group' => 0,
        ]);

        /** @var Node $node */
        $node = Node::findOrFail(7);
        $httpFactory = new HttpFactory();

        $serverReq = (new DecoratedServerRequestFactory($httpFactory, $httpFactory))
            ->createServerRequest('GET', '/api/server/v1/users')
            ->withAttribute('node', $node);
        $serverRes = (new ServerApiUserController())->index(
            $serverReq,
            (new DecoratedResponseFactory($httpFactory, $httpFactory))->createResponse(),
            []
        );
        $serverPayload = json_decode((string) $serverRes->getBody(), true);

        self::assertSame(200, $serverRes->getStatusCode());
        self::assertTrue($serverRes->hasHeader('ETag'));
        self::assertSame(11, $serverPayload['data'][0]['id']);

        $etagReq = $serverReq->withHeader('If-None-Match', $serverRes->getHeaderLine('ETag'));
        $etagRes = (new ServerApiUserController())->index(
            $etagReq,
            (new DecoratedResponseFactory($httpFactory, $httpFactory))->createResponse(),
            []
        );
        self::assertSame(304, $etagRes->getStatusCode());

        $webReq = (new DecoratedServerRequestFactory($httpFactory, $httpFactory))
            ->createServerRequest('GET', '/mod_mu/users?node_id=7');
        $webRes = (new WebApiUserController())->index(
            $webReq,
            (new DecoratedResponseFactory($httpFactory, $httpFactory))->createResponse(),
            []
        );
        $webPayload = json_decode((string) $webRes->getBody(), true);

        self::assertSame(200, $webRes->getStatusCode());
        self::assertSame(11, $webPayload['data'][0]['id']);
        self::assertArrayNotHasKey('u', $webPayload['data'][0]);
        self::assertArrayNotHasKey('passwd', $webPayload['data'][0]);
    }
}
