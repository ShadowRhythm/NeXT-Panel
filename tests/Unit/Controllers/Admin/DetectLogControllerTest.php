<?php

declare(strict_types=1);

namespace Tests\Unit\Controllers\Admin;

use App\Controllers\Admin\DetectLogController;
use App\Models\DetectLog;
use App\Models\Node;
use Illuminate\Database\Capsule\Manager;
use PHPUnit\Framework\TestCase;

final class DetectLogControllerTest extends TestCase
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
        $schema->create('node', static function ($table): void {
            $table->increments('id');
            $table->string('name')->default('');
        });
        $schema->create('detect_log', static function ($table): void {
            $table->increments('id');
            $table->integer('user_id')->default(0);
            $table->integer('list_id')->default(0);
            $table->integer('datetime')->default(0);
            $table->integer('node_id')->default(0);
            $table->integer('status')->default(0);
        });

        Node::query()->create(['id' => 2, 'name' => 'HK-01']);
        Node::query()->create(['id' => 3, 'name' => 'JP-01']);

        DetectLog::query()->create(['user_id' => 10, 'list_id' => 5, 'datetime' => 1700000001, 'node_id' => 2]);
        DetectLog::query()->create(['user_id' => 20, 'list_id' => 5, 'datetime' => 1700000002, 'node_id' => 3]);
        DetectLog::query()->create(['user_id' => 10, 'list_id' => 8, 'datetime' => 1700000003, 'node_id' => 2]);
    }

    public function testFilterByRuleIdIsolatesMatchingRule(): void
    {
        $all = DetectLogController::buildFilteredQuery('')->count();
        self::assertSame(3, $all);

        $ruleFive = DetectLogController::buildFilteredQuery('', '5')->pluck('id')->all();
        self::assertSame([1, 2], $ruleFive);

        $withHashPrefix = DetectLogController::buildFilteredQuery('', '#8')->pluck('id')->all();
        self::assertSame([3], $withHashPrefix);
    }

    public function testFilterByNodeSupportsIdDatalistOptionAndName(): void
    {
        self::assertSame([2], DetectLogController::buildFilteredQuery('', '', '3')->pluck('id')->all());
        self::assertSame([1, 3], DetectLogController::buildFilteredQuery('', '', '#2 - HK-01')->pluck('id')->all());
        self::assertSame([1, 3], DetectLogController::buildFilteredQuery('', '', 'HK')->pluck('id')->all());
        self::assertSame(0, DetectLogController::buildFilteredQuery('', '', 'NonExistent')->count());
    }

    public function testFilterByUserIdAndCombinedFilters(): void
    {
        self::assertSame([1, 3], DetectLogController::buildFilteredQuery('', '', '', '10')->pluck('id')->all());
        self::assertSame([3], DetectLogController::buildFilteredQuery('', '8', 'HK', '#10')->pluck('id')->all());
        self::assertSame([1], DetectLogController::buildFilteredQuery('10', '5')->pluck('id')->all());
    }

    public function testInvalidRuleOrUserIdReturnsEmptyResultSafely(): void
    {
        self::assertSame(0, DetectLogController::buildFilteredQuery('', 'not-a-number')->count());
        self::assertSame(0, DetectLogController::buildFilteredQuery('', '', '', 'bad-user')->count());
    }
}
