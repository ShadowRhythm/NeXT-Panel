<?php

declare(strict_types=1);

namespace Tests\Unit\Services;

use App\Controllers\ServerAPI\NodeController as ServerApiNodeController;
use App\Controllers\ServerAPI\UserController as ServerApiUserController;
use App\Models\Config;
use App\Models\Node;
use App\Models\NodeUserIPv6Allocation;
use App\Models\User;
use App\Services\Cache;
use App\Services\NodeTrafficService;
use App\Services\UserIPv6;
use GuzzleHttp\Psr7\HttpFactory;
use Illuminate\Database\Capsule\Manager;
use PHPUnit\Framework\TestCase;
use Slim\Http\Factory\DecoratedResponseFactory;
use Slim\Http\Factory\DecoratedServerRequestFactory;
use function json_decode;
use function json_encode;

final class UserIPv6Test extends TestCase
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
            ['item' => 'keep_connect', 'value' => '0', 'type' => 'bool'],
            ['item' => 'user_ipv6_rotate_cooldown', 'value' => '60', 'type' => 'int'],
            ['item' => 'user_ipv6_rotate_daily_limit', 'value' => '3', 'type' => 'int'],
        ]);

        $schema->create('user', static function ($table): void {
            $table->increments('id');
            $table->string('user_name')->default('user');
            $table->string('email')->default('user@example.com');
            $table->integer('class')->default(1);
            $table->integer('node_group')->default(0);
            $table->integer('is_banned')->default(0);
            $table->integer('is_admin')->default(0);
            $table->integer('u')->default(0);
            $table->integer('d')->default(0);
            $table->integer('transfer_enable')->default(100000);
            $table->integer('node_speedlimit')->default(0);
            $table->integer('node_iplimit')->default(0);
            $table->string('passwd')->default('pass');
            $table->string('uuid')->default('uuid-1');
        });

        $schema->create('node', static function ($table): void {
            $table->increments('id');
            $table->string('name')->default('Node-1');
            $table->integer('type')->default(1);
            $table->integer('sort')->default(14);
            $table->integer('node_class')->default(1);
            $table->integer('node_group')->default(0);
            $table->integer('node_bandwidth')->default(0);
            $table->integer('node_bandwidth_limit')->default(0);
            $table->text('custom_config')->nullable();
            $table->string('password')->default('node-key');
            $table->string('user_ipv6_prefix')->nullable();
            $table->integer('user_ipv6_status')->default(0);
            $table->integer('user_ipv6_status_updated_at')->default(0);
            $table->string('backend_version')->default('');
            $table->integer('node_heartbeat')->default(0);
            $table->integer('online_user')->default(0);
            $table->integer('upgrade_pending')->default(0);
            $table->integer('restart_pending')->default(0);
        });

        $schema->create('node_user_ipv6_allocations', static function ($table): void {
            $table->increments('id');
            $table->integer('node_id');
            $table->integer('user_id');
            $table->integer('ipv6_epoch')->default(0);
            $table->string('ip')->default('');
            $table->integer('active')->default(1);
            $table->integer('rotated_at')->default(0);
            $table->integer('created_at')->default(0);
            $table->integer('updated_at')->default(0);
        });

        $this->resetCaches();
    }

    protected function tearDown(): void
    {
        $this->resetCaches();
        parent::tearDown();
    }

    private function resetCaches(): void
    {
        Config::clearCache();
        Cache::forget('config_keep_connect');
        Cache::forget('config_user_ipv6_rotate_cooldown');
        Cache::forget('config_user_ipv6_rotate_daily_limit');
        NodeTrafficService::invalidateNodeUsersCache();
    }

    public function testDeriveUserIPv6MatchesReferenceTestVectors(): void
    {
        self::assertSame(
            '2a13:edc0:1:7:c431:35d3:a913:3944',
            UserIPv6::deriveUserIPv6('2a13:edc0:1:7:8000::/65', 'node-key', 101, 0)
        );
        self::assertSame(
            '2a13:edc0:1:7:e6d2:2138:8a51:ed09',
            UserIPv6::deriveUserIPv6('2a13:edc0:1:7:8000::/65', 'node-key', 101, 1)
        );
        self::assertSame(
            '2a13:edc0:1:7:c1c9:d008:1138:28b7',
            UserIPv6::deriveUserIPv6('2a13:edc0:1:7:8000::/65', 'node-key', 101, 2)
        );
        self::assertSame(
            '2a13:edc0:1:7:a7e2:6524:ccde:b0de',
            UserIPv6::deriveUserIPv6('2a13:edc0:1:7::/64', 'node-key', 1, 0)
        );
    }

    public function testPrefixNormalizationAndValidation(): void
    {
        self::assertSame(
            '2a13:edc0:1:7:8000::/65',
            UserIPv6::normalizePrefix(' 2a13:edc0:0001:0007:8000::1234/65 ')
        );
        self::assertNull(UserIPv6::normalizePrefix('2a13:edc0:1:7::1/128'));
        self::assertNull(UserIPv6::normalizePrefix('192.0.2.0/24'));
        self::assertNull(UserIPv6::normalizePrefix('::ffff:192.0.2.0/96'));
        self::assertNull(UserIPv6::normalizePrefix('invalid-prefix'));
        self::assertTrue(UserIPv6::ipMatchesPrefix('2a13:edc0:1:7:c431:35d3:a913:3944', '2a13:edc0:1:7:8000::/65'));
        self::assertFalse(UserIPv6::ipMatchesPrefix('2a13:edc0:1:7:1000::1', '2a13:edc0:1:7:8000::/65'));
    }

    public function testSyncRotationRateLimitsAndKeyResetLifecycle(): void
    {
        $node = new Node();
        $node->name = 'HK-IPv6';
        $node->password = 'node-key';
        $node->user_ipv6_prefix = '2a13:edc0:1:7:8000::/65';
        $node->save();

        $user = new User();
        $user->id = 101;
        $user->user_name = 'alice';
        $user->email = 'alice@example.com';
        $user->class = 1;
        $user->save();

        $initial = UserIPv6::syncUserAllocation($node, 101, 1700000000);
        self::assertNotNull($initial);
        self::assertSame(0, (int) $initial->ipv6_epoch);
        self::assertSame('2a13:edc0:1:7:c431:35d3:a913:3944', $initial->ip);
        self::assertSame(0, (int) $initial->rotated_at);

        // Repeat sync is idempotent and does not insert duplicate rows.
        $again = UserIPv6::syncUserAllocation($node, 101, 1700000010);
        self::assertNotNull($again);
        self::assertSame((int) $initial->id, (int) $again->id);
        self::assertSame(1, NodeUserIPv6Allocation::count());

        // First user rotation increments epoch to 1.
        $rot1 = UserIPv6::rotateUserIp($node, $user, 1700000100);
        self::assertTrue($rot1['ok']);
        self::assertSame(1, $rot1['epoch']);
        self::assertSame(1, $rot1['today_used']);
        self::assertSame('2a13:edc0:1:7:e6d2:2138:8a51:ed09', $rot1['ip']);
        self::assertSame(0, (int) NodeUserIPv6Allocation::find($initial->id)->active);
        self::assertSame(
            [(int) $node->id => 1],
            UserIPv6::getUserTodayRotateCounts(101, 1700000100)
        );

        // Cooldown blocks immediate second rotation.
        $blocked = UserIPv6::rotateUserIp($node, $user, 1700000120);
        self::assertFalse($blocked['ok']);
        self::assertSame('cooldown', $blocked['code']);
        self::assertSame(40, $blocked['retry_after']);

        // Second & third rotations after cooldown succeed; fourth hits daily limit (3).
        $rot2 = UserIPv6::rotateUserIp($node, $user, 1700000200);
        self::assertTrue($rot2['ok']);
        self::assertSame(2, $rot2['epoch']);
        self::assertSame('2a13:edc0:1:7:c1c9:d008:1138:28b7', $rot2['ip']);

        $rot3 = UserIPv6::rotateUserIp($node, $user, 1700000300);
        self::assertTrue($rot3['ok']);
        self::assertSame(3, $rot3['epoch']);

        $limitHit = UserIPv6::rotateUserIp($node, $user, 1700000400);
        self::assertFalse($limitHit['ok']);
        self::assertSame('daily_limit', $limitHit['code']);

        // Resetting node key deactivates active allocations, preserves epoch, and re-syncs new IP.
        UserIPv6::deactivateNodeAllocations((int) $node->id, 1700000500);
        $node->password = 'new-node-key';
        $node->save();

        $resynced = UserIPv6::syncUserAllocation($node, 101, 1700000510);
        self::assertNotNull($resynced);
        self::assertSame(3, (int) $resynced->ipv6_epoch);
        self::assertSame(
            UserIPv6::deriveUserIPv6('2a13:edc0:1:7:8000::/65', 'new-node-key', 101, 3),
            $resynced->ip
        );
    }

    public function testHeartbeatPrefixUpdatesAndUsersEndpointIncludesIpv6Epoch(): void
    {
        $node = new Node();
        $node->name = 'JP-IPv6';
        $node->password = 'node-key';
        $node->save();

        $user = new User();
        $user->id = 101;
        $user->user_name = 'bob';
        $user->email = 'bob@example.com';
        $user->class = 1;
        $user->save();

        $psr17 = new HttpFactory();
        $reqFactory = new DecoratedServerRequestFactory($psr17, $psr17);
        $resFactory = new DecoratedResponseFactory($psr17, $psr17);

        // Heartbeat sets user_ipv6_prefix.
        $hbReq = $reqFactory->createServerRequest('PUT', '/api/server/v1/heartbeat')
            ->withAttribute('node', $node);
        $hbReq->getBody()->write((string) json_encode([
            'online_user' => 1,
            'version' => 'v1.4.0',
            'user_ipv6_prefix' => '2a13:edc0:1:7:8000::/65',
            'user_ipv6_status' => 'ok',
        ]));
        $hbReq->getBody()->rewind();

        $nodeCtrl = new ServerApiNodeController();
        $hbRes = $nodeCtrl->heartbeat($hbReq, $resFactory->createResponse(), []);
        self::assertSame(200, $hbRes->getStatusCode());

        $node->refresh();
        self::assertSame('2a13:edc0:1:7:8000::/65', $node->user_ipv6_prefix);
        self::assertSame(UserIPv6::STATUS_OK, (int) $node->user_ipv6_status);
        self::assertGreaterThan(0, (int) $node->user_ipv6_status_updated_at);
        // Heartbeat enabling/changing prefix proactively populates active allocations for eligible users.
        $autoAllocated = NodeUserIPv6Allocation::where('node_id', $node->id)
            ->where('user_id', $user->id)
            ->where('active', 1)
            ->first();
        self::assertNotNull($autoAllocated);
        self::assertSame('2a13:edc0:1:7:c431:35d3:a913:3944', $autoAllocated->ip);
        self::assertSame(0, (int) $autoAllocated->ipv6_epoch);

        // Users endpoint omits ipv6_epoch when epoch is 0, then emits epoch 1 and new ETag after rotation.
        $userCtrl = new ServerApiUserController();
        $usersReq1 = $reqFactory->createServerRequest('GET', '/api/server/v1/users')->withAttribute('node', $node);
        $usersRes1 = $userCtrl->index($usersReq1, $resFactory->createResponse(), []);
        $etag1 = $usersRes1->getHeaderLine('ETag');
        $payload1 = json_decode((string) $usersRes1->getBody(), true);
        self::assertArrayNotHasKey('ipv6_epoch', $payload1['data'][0]);

        $rot = UserIPv6::rotateUserIp($node, $user, 1700001000);
        self::assertTrue($rot['ok']);

        $usersReq2 = $reqFactory->createServerRequest('GET', '/api/server/v1/users')
            ->withAttribute('node', $node)
            ->withHeader('If-None-Match', $etag1);
        $usersRes2 = $userCtrl->index($usersReq2, $resFactory->createResponse(), []);
        self::assertSame(200, $usersRes2->getStatusCode());
        self::assertNotSame($etag1, $usersRes2->getHeaderLine('ETag'));
        $payload2 = json_decode((string) $usersRes2->getBody(), true);
        self::assertSame(1, $payload2['data'][0]['ipv6_epoch']);

        // Changing prefix via heartbeat marks old active row inactive and immediately creates new active row keeping epoch=1.
        $hbReqRotatePrefix = $reqFactory->createServerRequest('PUT', '/api/server/v1/heartbeat')
            ->withAttribute('node', $node);
        $hbReqRotatePrefix->getBody()->write((string) json_encode([
            'online_user' => 1,
            'version' => 'v1.4.0',
            'user_ipv6_prefix' => '2a13:edc0:1:8::/64',
            'user_ipv6_status' => 'fallback',
        ]));
        $hbReqRotatePrefix->getBody()->rewind();
        $nodeCtrl->heartbeat($hbReqRotatePrefix, $resFactory->createResponse(), []);
        $node->refresh();
        self::assertSame('2a13:edc0:1:8::/64', $node->user_ipv6_prefix);
        self::assertSame(UserIPv6::STATUS_FALLBACK, (int) $node->user_ipv6_status);
        $newPrefixRow = NodeUserIPv6Allocation::where('node_id', $node->id)
            ->where('user_id', $user->id)
            ->where('active', 1)
            ->first();
        self::assertNotNull($newPrefixRow);
        self::assertSame(1, (int) $newPrefixRow->ipv6_epoch);
        self::assertSame(UserIPv6::deriveUserIPv6('2a13:edc0:1:8::/64', 'node-key', 101, 1), $newPrefixRow->ip);
        self::assertSame(1, NodeUserIPv6Allocation::where('node_id', $node->id)->where('active', 1)->count());

        // Heartbeat with user_ipv6_status=fallback keeps active allocations intact.
        $hbReqFallback = $reqFactory->createServerRequest('PUT', '/api/server/v1/heartbeat')
            ->withAttribute('node', $node);
        $hbReqFallback->getBody()->write((string) json_encode([
            'online_user' => 1,
            'version' => 'v1.4.0',
            'user_ipv6_prefix' => '2a13:edc0:1:8::/64',
            'user_ipv6_status' => 'fallback',
        ]));
        $hbReqFallback->getBody()->rewind();
        $hbFallbackRes = $nodeCtrl->heartbeat($hbReqFallback, $resFactory->createResponse(), []);
        self::assertSame(200, $hbFallbackRes->getStatusCode());
        self::assertSame(1, NodeUserIPv6Allocation::where('node_id', $node->id)->where('active', 1)->count());

        // Partial heartbeat omitting prefix/status preserves current DB state and active allocations.
        $hbReqPartial = $reqFactory->createServerRequest('PUT', '/api/server/v1/heartbeat')
            ->withAttribute('node', $node);
        $hbReqPartial->getBody()->write((string) json_encode(['online_user' => 1]));
        $hbReqPartial->getBody()->rewind();
        $nodeCtrl->heartbeat($hbReqPartial, $resFactory->createResponse(), []);
        $node->refresh();
        self::assertSame('2a13:edc0:1:8::/64', $node->user_ipv6_prefix);
        self::assertSame(UserIPv6::STATUS_FALLBACK, (int) $node->user_ipv6_status);
        self::assertSame(1, NodeUserIPv6Allocation::where('node_id', $node->id)->where('active', 1)->count());

        // Heartbeat explicitly clearing prefix deactivates active allocations.
        $hbReqClear = $reqFactory->createServerRequest('PUT', '/api/server/v1/heartbeat')
            ->withAttribute('node', $node);
        $hbReqClear->getBody()->write((string) json_encode([
            'online_user' => 0,
            'user_ipv6_prefix' => '',
        ]));
        $hbReqClear->getBody()->rewind();
        $nodeCtrl->heartbeat($hbReqClear, $resFactory->createResponse(), []);
        $node->refresh();
        self::assertNull($node->user_ipv6_prefix);
        self::assertSame(UserIPv6::STATUS_UNKNOWN, (int) $node->user_ipv6_status);
        self::assertSame(0, (int) $node->user_ipv6_status_updated_at);
        self::assertSame(0, NodeUserIPv6Allocation::where('node_id', $node->id)->where('active', 1)->count());
    }

    public function testReverseLookupMatchesDbHistoryAndUnrecordedDerivedFallback(): void
    {
        $node = new Node();
        $node->name = 'SG-IPv6';
        $node->password = 'node-key';
        $node->user_ipv6_prefix = '2a13:edc0:1:7:8000::/65';
        $node->save();

        $user = new User();
        $user->id = 101;
        $user->user_name = 'charlie';
        $user->email = 'charlie@example.com';
        $user->class = 1;
        $user->save();

        // No DB rows yet: fallback live derivation finds user 101.
        $fallback = UserIPv6::reverseLookupIp('2a13:edc0:1:7:c431:35d3:a913:3944');
        self::assertTrue($fallback['valid']);
        self::assertCount(0, $fallback['db_matches']);
        self::assertCount(1, $fallback['derived_matches']);
        self::assertSame(101, $fallback['derived_matches'][0]['user_id']);

        // After rotation, historical epoch=0 IP is still found in db_matches (active=0).
        UserIPv6::syncUserAllocation($node, 101, 1700000000);
        UserIPv6::rotateUserIp($node, $user, 1700000100);

        $historical = UserIPv6::reverseLookupIp('2a13:edc0:1:7:c431:35d3:a913:3944');
        self::assertTrue($historical['valid']);
        self::assertCount(1, $historical['db_matches']);
        self::assertSame(0, $historical['db_matches'][0]['active']);
        self::assertSame(101, $historical['db_matches'][0]['user_id']);
    }
}
