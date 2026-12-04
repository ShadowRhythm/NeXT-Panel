<?php

declare(strict_types=1);

namespace Tests\Unit\Controllers\Admin;

use App\Controllers\Admin\DetectLogController;
use App\Models\DetectLog;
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
        $schema->create('detect_log', static function ($table): void {
            $table->increments('id');
            $table->integer('user_id')->default(0);
            $table->integer('list_id')->default(0);
            $table->integer('datetime')->default(0);
            $table->integer('node_id')->default(0);
            $table->integer('status')->default(0);
        });

        DetectLog::query()->create(['user_id' => 10, 'list_id' => 5, 'datetime' => 1700000001, 'node_id' => 2]);
        DetectLog::query()->create(['user_id' => 20, 'list_id' => 5, 'datetime' => 1700000002, 'node_id' => 3]);
        DetectLog::query()->create(['user_id' => 10, 'list_id' => 8, 'datetime' => 1700000003, 'node_id' => 2]);
    }

    public function testFilterByRuleIdIsolatesMatchingRule(): void
    {
        $all = DetectLogController::buildFilteredQuery('', '')->count();
        self::assertSame(3, $all);

        $ruleFive = DetectLogController::buildFilteredQuery('', '5')->pluck('id')->all();
        self::assertSame([1, 2], $ruleFive);

        $withHashPrefix = DetectLogController::buildFilteredQuery('', '#8')->pluck('id')->all();
        self::assertSame([3], $withHashPrefix);
    }

    public function testFilterByRuleIdAndSearchPreservesBooleanPrecedence(): void
    {
        $matched = DetectLogController::buildFilteredQuery('10', '5')->pluck('id')->all();
        self::assertSame([1], $matched);

        $nodeMatched = DetectLogController::buildFilteredQuery('2', '8')->pluck('id')->all();
        self::assertSame([3], $nodeMatched);
    }

    public function testInvalidRuleIdReturnsEmptyResultSafely(): void
    {
        $invalid = DetectLogController::buildFilteredQuery('', 'not-a-number')->count();
        self::assertSame(0, $invalid);
    }
}
