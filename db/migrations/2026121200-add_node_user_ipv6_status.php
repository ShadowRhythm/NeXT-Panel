<?php

declare(strict_types=1);

use App\Interfaces\MigrationInterface;
use App\Services\DB;

return new class() implements MigrationInterface {
    public function up(): int
    {
        $pdo = DB::getPdo();

        $statusCol = $pdo->query("SHOW COLUMNS FROM `node` LIKE 'user_ipv6_status'")->fetch(PDO::FETCH_ASSOC);
        if (! $statusCol) {
            $pdo->exec("
                ALTER TABLE `node`
                ADD COLUMN `user_ipv6_status` TINYINT NOT NULL DEFAULT 0
                COMMENT '独立IPv6健康状态: 0=未上报/未开启 1=正常 -1=异常回退'
                AFTER `user_ipv6_prefix`;
            ");
        } elseif (stripos((string) ($statusCol['Type'] ?? ''), 'varchar') !== false) {
            $pdo->exec("
                UPDATE `node`
                SET `user_ipv6_status` = CASE LOWER(COALESCE(`user_ipv6_status`, ''))
                    WHEN 'ok' THEN '1'
                    WHEN 'fallback' THEN '-1'
                    ELSE '0'
                END;
            ");
            $pdo->exec("
                ALTER TABLE `node`
                MODIFY COLUMN `user_ipv6_status` TINYINT NOT NULL DEFAULT 0
                COMMENT '独立IPv6健康状态: 0=未上报/未开启 1=正常 -1=异常回退';
            ");
        }

        if (! $pdo->query("SHOW COLUMNS FROM `node` LIKE 'user_ipv6_status_updated_at'")->fetch()) {
            $pdo->exec("
                ALTER TABLE `node`
                ADD COLUMN `user_ipv6_status_updated_at` INT UNSIGNED NOT NULL DEFAULT 0
                COMMENT '独立IPv6状态最后变更时间'
                AFTER `user_ipv6_status`;
            ");
        }

        return 2026121200;
    }

    public function down(): int
    {
        $pdo = DB::getPdo();

        if ($pdo->query("SHOW COLUMNS FROM `node` LIKE 'user_ipv6_status_updated_at'")->fetch()) {
            $pdo->exec('ALTER TABLE `node` DROP COLUMN `user_ipv6_status_updated_at`;');
        }

        if ($pdo->query("SHOW COLUMNS FROM `node` LIKE 'user_ipv6_status'")->fetch()) {
            $pdo->exec('ALTER TABLE `node` DROP COLUMN `user_ipv6_status`;');
        }

        return 2026121000;
    }
};
