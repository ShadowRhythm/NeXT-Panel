<?php

declare(strict_types=1);

use App\Interfaces\MigrationInterface;
use App\Services\DB;

return new class() implements MigrationInterface {
    public function up(): int
    {
        $pdo = DB::getPdo();

        $pdo->exec("
            CREATE TABLE IF NOT EXISTS `user_traffic_exchange_log` (
                `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
                `user_id` INT UNSIGNED NOT NULL,
                `target_class` INT UNSIGNED NOT NULL DEFAULT 1,
                `days` INT UNSIGNED NOT NULL DEFAULT 1,
                `cost_bytes` BIGINT UNSIGNED NOT NULL DEFAULT 0,
                `from_class` INT UNSIGNED NOT NULL DEFAULT 0,
                `from_expire` DATETIME NULL DEFAULT NULL,
                `to_expire` DATETIME NOT NULL,
                `transfer_before` BIGINT UNSIGNED NOT NULL DEFAULT 0,
                `transfer_after` BIGINT UNSIGNED NOT NULL DEFAULT 0,
                `created_at` INT UNSIGNED NOT NULL DEFAULT 0,
                PRIMARY KEY (`id`),
                KEY `idx_exchange_user_time` (`user_id`, `created_at`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        ");

        $settings = [
            [
                'item' => 'enable_traffic_exchange_class',
                'value' => '0',
                'class' => 'feature',
                'is_public' => 1,
                'type' => 'bool',
                'default' => '0',
                'mark' => '启用流量兑换等级',
            ],
            [
                'item' => 'traffic_exchange_class_rates',
                'value' => '{"1":{"gb_per_day":10,"speed_limit":0,"ip_limit":0,"node_group":0}}',
                'class' => 'feature',
                'is_public' => 0,
                'type' => 'string',
                'default' => '{"1":{"gb_per_day":10,"speed_limit":0,"ip_limit":0,"node_group":0}}',
                'mark' => '流量兑换等级规则(JSON)',
            ],
            [
                'item' => 'traffic_exchange_min_days',
                'value' => '1',
                'class' => 'feature',
                'is_public' => 0,
                'type' => 'int',
                'default' => '1',
                'mark' => '单次流量兑换最少天数',
            ],
            [
                'item' => 'traffic_exchange_max_days',
                'value' => '30',
                'class' => 'feature',
                'is_public' => 0,
                'type' => 'int',
                'default' => '30',
                'mark' => '单次流量兑换最多天数',
            ],
            [
                'item' => 'traffic_exchange_min_remain_gb',
                'value' => '1',
                'class' => 'feature',
                'is_public' => 0,
                'type' => 'int',
                'default' => '1',
                'mark' => '流量兑换后保底保留流量(GB)',
            ],
            [
                'item' => 'traffic_exchange_cooldown_days',
                'value' => '0',
                'class' => 'feature',
                'is_public' => 0,
                'type' => 'int',
                'default' => '0',
                'mark' => '两次流量兑换冷却天数(0不限制)',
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

        return 2026120800;
    }

    public function down(): int
    {
        $pdo = DB::getPdo();
        $pdo->exec('DROP TABLE IF EXISTS `user_traffic_exchange_log`;');
        $pdo->exec("
            DELETE FROM `config` WHERE `item` IN (
                'enable_traffic_exchange_class',
                'traffic_exchange_class_rates',
                'traffic_exchange_min_days',
                'traffic_exchange_max_days',
                'traffic_exchange_min_remain_gb',
                'traffic_exchange_cooldown_days'
            );
        ");

        return 2026120401;
    }
};
