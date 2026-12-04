<?php

declare(strict_types=1);

use App\Interfaces\MigrationInterface;
use App\Services\DB;

return new class() implements MigrationInterface {
    public function up(): int
    {
        $pdo = DB::getPdo();

        if (! $pdo->query("SHOW COLUMNS FROM `node` LIKE 'remark'")->fetch()) {
            $pdo->exec("ALTER TABLE `node` ADD COLUMN `remark` varchar(1000) NOT NULL DEFAULT '' COMMENT '备注' AFTER `node_group`;");
        }

        return 2026120400;
    }

    public function down(): int
    {
        $pdo = DB::getPdo();

        if ($pdo->query("SHOW COLUMNS FROM `node` LIKE 'remark'")->fetch()) {
            $pdo->exec('ALTER TABLE `node` DROP COLUMN `remark`;');
        }

        return 2026112800;
    }
};
