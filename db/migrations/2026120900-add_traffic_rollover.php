<?php

declare(strict_types=1);

use App\Interfaces\MigrationInterface;
use App\Services\DB;

return new class() implements MigrationInterface {
    public function up(): int
    {
        $pdo = DB::getPdo();

        $addCol = static function (string $table, string $column, string $definition) use ($pdo): void {
            if (! $pdo->query("SHOW COLUMNS FROM `{$table}` LIKE '{$column}'")->fetch()) {
                $pdo->exec("ALTER TABLE `{$table}` ADD COLUMN `{$column}` {$definition};");
            }
        };

        $addCol('user', 'rollover_traffic', 'BIGINT UNSIGNED NOT NULL DEFAULT 0 AFTER `transfer_enable`');
        $addCol('user', 'rollover_base_traffic', 'BIGINT UNSIGNED NOT NULL DEFAULT 0 AFTER `rollover_traffic`');
        $addCol('user', 'pending_rollover_traffic', 'BIGINT UNSIGNED NOT NULL DEFAULT 0 AFTER `rollover_base_traffic`');
        $addCol('user', 'pending_rollover_expire_at', 'INT UNSIGNED NOT NULL DEFAULT 0 AFTER `pending_rollover_traffic`');

        // Backfill rollover_base_traffic for already-active TABP subscribers (plus post-activation bandwidth packs)
        $activeTabpStmt = $pdo->query("
            SELECT o.`user_id`, o.`product_content`, o.`update_time`
            FROM `order` o
            INNER JOIN (
                SELECT `user_id`, MAX(`id`) AS max_id
                FROM `order`
                WHERE `product_type` = 'tabp' AND `status` = 'activated'
                GROUP BY `user_id`
            ) latest ON latest.`max_id` = o.`id`
        ");
        if ($activeTabpStmt !== false) {
            $bwStmt = $pdo->prepare("
                SELECT `product_content`
                FROM `order`
                WHERE `user_id` = :user_id
                  AND `product_type` = 'bandwidth'
                  AND `status` = 'activated'
                  AND `update_time` >= :since
            ");
            $updStmt = $pdo->prepare('
                UPDATE `user`
                SET `rollover_base_traffic` = :base_bytes
                WHERE `id` = :user_id AND `rollover_base_traffic` = 0
            ');

            foreach ($activeTabpStmt->fetchAll(PDO::FETCH_ASSOC) as $row) {
                $content = json_decode((string) ($row['product_content'] ?? ''), true);
                $baseGb = is_array($content) ? (float) ($content['bandwidth'] ?? 0) : 0.0;
                if ($baseGb <= 0) {
                    continue;
                }

                $baseBytes = (int) round($baseGb * 1073741824);
                $bwStmt->execute([
                    'user_id' => (int) $row['user_id'],
                    'since' => (int) ($row['update_time'] ?? 0),
                ]);
                foreach ($bwStmt->fetchAll(PDO::FETCH_ASSOC) as $bwRow) {
                    $bwContent = json_decode((string) ($bwRow['product_content'] ?? ''), true);
                    $bwGb = is_array($bwContent) ? (float) ($bwContent['bandwidth'] ?? 0) : 0.0;
                    if ($bwGb > 0) {
                        $baseBytes += (int) round($bwGb * 1073741824);
                    }
                }

                $updStmt->execute([
                    'base_bytes' => $baseBytes,
                    'user_id' => (int) $row['user_id'],
                ]);
            }
        }

        $pdo->exec("
            CREATE TABLE IF NOT EXISTS `user_traffic_rollover_log` (
                `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
                `user_id` INT UNSIGNED NOT NULL,
                `from_order_id` INT UNSIGNED NOT NULL DEFAULT 0,
                `to_order_id` INT UNSIGNED NOT NULL DEFAULT 0,
                `eligible_bytes` BIGINT UNSIGNED NOT NULL DEFAULT 0,
                `rate` DECIMAL(8,4) NOT NULL DEFAULT 0.0000,
                `rollover_bytes` BIGINT UNSIGNED NOT NULL DEFAULT 0,
                `created_at` INT UNSIGNED NOT NULL DEFAULT 0,
                PRIMARY KEY (`id`),
                KEY `idx_rollover_user_time` (`user_id`, `created_at`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        ");

        $settings = [
            [
                'item' => 'enable_traffic_rollover',
                'value' => '0',
                'class' => 'billing',
                'is_public' => 1,
                'type' => 'bool',
                'default' => '0',
                'mark' => '启用套餐流量结转',
            ],
            [
                'item' => 'traffic_rollover_rate',
                'value' => '0.5',
                'class' => 'billing',
                'is_public' => 0,
                'type' => 'string',
                'default' => '0.5',
                'mark' => '套餐剩余流量结转倍率(如 0.5 表示 50%)',
            ],
            [
                'item' => 'traffic_rollover_max_gb',
                'value' => '0',
                'class' => 'billing',
                'is_public' => 0,
                'type' => 'int',
                'default' => '0',
                'mark' => '单次结转上限(GB，0不限制)',
            ],
            [
                'item' => 'traffic_rollover_grace_days',
                'value' => '-1',
                'class' => 'billing',
                'is_public' => 0,
                'type' => 'int',
                'default' => '-1',
                'mark' => '套餐过期后保留结转天数(-1不限制，0仅无缝续费)',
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

        return 2026120900;
    }

    public function down(): int
    {
        $pdo = DB::getPdo();

        $dropCol = static function (string $table, string $column) use ($pdo): void {
            if ($pdo->query("SHOW COLUMNS FROM `{$table}` LIKE '{$column}'")->fetch()) {
                $pdo->exec("ALTER TABLE `{$table}` DROP COLUMN `{$column}`;");
            }
        };

        $pdo->exec('DROP TABLE IF EXISTS `user_traffic_rollover_log`;');
        $dropCol('user', 'pending_rollover_expire_at');
        $dropCol('user', 'pending_rollover_traffic');
        $dropCol('user', 'rollover_base_traffic');
        $dropCol('user', 'rollover_traffic');
        $pdo->exec("
            DELETE FROM `config` WHERE `item` IN (
                'enable_traffic_rollover',
                'traffic_rollover_rate',
                'traffic_rollover_max_gb',
                'traffic_rollover_grace_days'
            );
        ");

        return 2026120801;
    }
};
