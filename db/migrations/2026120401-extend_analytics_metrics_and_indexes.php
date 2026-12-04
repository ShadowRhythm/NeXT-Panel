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

        $addIdx = static function (string $table, string $indexName, string $columns) use ($pdo): void {
            if (! $pdo->query("SHOW INDEX FROM `{$table}` WHERE Key_name = '{$indexName}'")->fetch()) {
                $pdo->exec("ALTER TABLE `{$table}` ADD KEY `{$indexName}` ({$columns});");
            }
        };

        $addCol('site_daily_stat', 'refund_amount', "decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT '当日退款金额' AFTER `income`");
        $addCol('site_daily_stat', 'active_traffic_users', "int(10) unsigned NOT NULL DEFAULT 0 COMMENT '当日产生流量的去重用户数(DAU)' AFTER `active_users`");
        $addCol('site_daily_stat', 'billed_traffic', "bigint(20) unsigned NOT NULL DEFAULT 0 COMMENT '当日全站计费流量 bytes' AFTER `traffic`");
        $addCol('site_daily_stat', 'os_snapshot', "longtext NULL DEFAULT NULL COMMENT '当日订阅客户端OS分布快照(JSON对象)' AFTER `client_snapshot`");
        $addCol('site_daily_stat', 'kick_count', "int(10) unsigned NOT NULL DEFAULT 0 COMMENT '当日超IP被踢连接次数' AFTER `checkin_users`");
        $addCol('site_daily_stat', 'detect_hits', "int(10) unsigned NOT NULL DEFAULT 0 COMMENT '当日审计规则触发次数' AFTER `kick_count`");

        $addIdx('detect_log', 'idx_datetime', '`datetime`');
        $addIdx('detect_ban_log', 'idx_end_time', '`end_time`');
        $addIdx('login_ip', 'idx_datetime', '`datetime`');
        $addIdx('ticket', 'idx_datetime', '`datetime`');
        $addIdx('gift_card', 'idx_status_use_time', '`status`, `use_time`');
        $addIdx('user_money_log', 'idx_create_time', '`create_time`');
        $addIdx('order', 'idx_create_time', '`create_time`');
        $addIdx('online_log', 'idx_kicked_at', '`kicked_at`');

        return 2026120401;
    }

    public function down(): int
    {
        $pdo = DB::getPdo();

        $dropIdx = static function (string $table, string $indexName) use ($pdo): void {
            if ($pdo->query("SHOW INDEX FROM `{$table}` WHERE Key_name = '{$indexName}'")->fetch()) {
                $pdo->exec("ALTER TABLE `{$table}` DROP KEY `{$indexName}`;");
            }
        };

        $dropCol = static function (string $table, string $column) use ($pdo): void {
            if ($pdo->query("SHOW COLUMNS FROM `{$table}` LIKE '{$column}'")->fetch()) {
                $pdo->exec("ALTER TABLE `{$table}` DROP COLUMN `{$column}`;");
            }
        };

        $dropIdx('online_log', 'idx_kicked_at');
        $dropIdx('order', 'idx_create_time');
        $dropIdx('user_money_log', 'idx_create_time');
        $dropIdx('gift_card', 'idx_status_use_time');
        $dropIdx('ticket', 'idx_datetime');
        $dropIdx('login_ip', 'idx_datetime');
        $dropIdx('detect_ban_log', 'idx_end_time');
        $dropIdx('detect_log', 'idx_datetime');

        $dropCol('site_daily_stat', 'detect_hits');
        $dropCol('site_daily_stat', 'kick_count');
        $dropCol('site_daily_stat', 'os_snapshot');
        $dropCol('site_daily_stat', 'billed_traffic');
        $dropCol('site_daily_stat', 'active_traffic_users');
        $dropCol('site_daily_stat', 'refund_amount');

        return 2026120400;
    }
};
