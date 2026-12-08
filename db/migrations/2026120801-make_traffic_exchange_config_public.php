<?php

declare(strict_types=1);

use App\Interfaces\MigrationInterface;
use App\Services\DB;

return new class() implements MigrationInterface {
    public function up(): int
    {
        $pdo = DB::getPdo();
        $pdo->exec("UPDATE `config` SET `is_public` = 1 WHERE `item` = 'enable_traffic_exchange_class';");

        return 2026120801;
    }

    public function down(): int
    {
        $pdo = DB::getPdo();
        $pdo->exec("UPDATE `config` SET `is_public` = 0 WHERE `item` = 'enable_traffic_exchange_class';");

        return 2026120800;
    }
};
