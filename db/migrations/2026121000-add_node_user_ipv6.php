<?php

declare(strict_types=1);

use App\Interfaces\MigrationInterface;
use App\Services\DB;

return new class() implements MigrationInterface {
    public function up(): int
    {
        $pdo = DB::getPdo();

        if (! $pdo->query("SHOW COLUMNS FROM `node` LIKE 'user_ipv6_prefix'")->fetch()) {
            $pdo->exec("
                ALTER TABLE `node`
                ADD COLUMN `user_ipv6_prefix` VARCHAR(64) NULL DEFAULT NULL
                COMMENT '节点心跳上报的独立IPv6前缀'
                AFTER `ipv6`;
            ");
        }

        $pdo->exec("
            CREATE TABLE IF NOT EXISTS `node_user_ipv6_allocations` (
                `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
                `node_id` INT UNSIGNED NOT NULL,
                `user_id` INT UNSIGNED NOT NULL,
                `ipv6_epoch` INT UNSIGNED NOT NULL DEFAULT 0,
                `ip` VARCHAR(45) NOT NULL DEFAULT '',
                `active` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '1=当前有效 0=已失效/历史记录',
                `rotated_at` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '用户主动更换IP时间戳(0=自动同步/初始分配)',
                `created_at` INT UNSIGNED NOT NULL DEFAULT 0,
                `updated_at` INT UNSIGNED NOT NULL DEFAULT 0,
                PRIMARY KEY (`id`),
                KEY `idx_ip` (`ip`),
                KEY `idx_node_user_active` (`node_id`, `user_id`, `active`),
                KEY `idx_node_user_epoch` (`node_id`, `user_id`, `ipv6_epoch`),
                KEY `idx_user_active` (`user_id`, `active`),
                KEY `idx_node_active` (`node_id`, `active`),
                KEY `idx_user_node_rotated` (`user_id`, `node_id`, `rotated_at`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        ");

        $settings = [
            [
                'item' => 'user_ipv6_rotate_cooldown',
                'value' => '60',
                'class' => 'feature',
                'is_public' => 0,
                'type' => 'int',
                'default' => '60',
                'mark' => '用户单节点更换独立IPv6冷却时间(秒，0不限制)',
            ],
            [
                'item' => 'user_ipv6_rotate_daily_limit',
                'value' => '5',
                'class' => 'feature',
                'is_public' => 0,
                'type' => 'int',
                'default' => '5',
                'mark' => '用户单节点每日更换独立IPv6次数上限(0不限制)',
            ],
        ];

        $checkStmt = $pdo->prepare('SELECT COUNT(*) FROM `config` WHERE `item` = :item');
        $insertStmt = $pdo->prepare('
            INSERT INTO `config` (`item`, `value`, `class`, `is_public`, `type`, `default`, `mark`)
            VALUES (:item, :value, :class, :is_public, :type, :default, :mark)
        ');

        foreach ($settings as $setting) {
            $checkStmt->execute(['item' => $setting['item']]);
            if ((int) $checkStmt->fetchColumn() === 0) {
                $insertStmt->execute($setting);
            }
        }

        return 2026121000;
    }

    public function down(): int
    {
        $pdo = DB::getPdo();

        $pdo->exec('DROP TABLE IF EXISTS `node_user_ipv6_allocations`;');

        if ($pdo->query("SHOW COLUMNS FROM `node` LIKE 'user_ipv6_prefix'")->fetch()) {
            $pdo->exec('ALTER TABLE `node` DROP COLUMN `user_ipv6_prefix`;');
        }

        $pdo->exec("
            DELETE FROM `config` WHERE `item` IN (
                'user_ipv6_rotate_cooldown',
                'user_ipv6_rotate_daily_limit'
            );
        ");

        return 2026120900;
    }
};
