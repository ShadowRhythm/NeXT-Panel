<?php

declare(strict_types=1);

use App\Interfaces\MigrationInterface;
use App\Services\DB;

return new class() implements MigrationInterface {
    public function up(): int
    {
        $pdo = DB::getPdo();

        $pdo->exec("
            CREATE TABLE IF NOT EXISTS `email_template` (
                `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
                `name` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '模板名称',
                `subject` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '邮件主题',
                `content` MEDIUMTEXT NOT NULL COMMENT '邮件HTML内容',
                `created_at` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '创建时间',
                `updated_at` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '更新时间',
                PRIMARY KEY (`id`),
                KEY `idx_updated_at` (`updated_at`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        ");

        return 2026122900;
    }

    public function down(): int
    {
        $pdo = DB::getPdo();

        $pdo->exec('DROP TABLE IF EXISTS `email_template`;');

        return 2026122200;
    }
};
