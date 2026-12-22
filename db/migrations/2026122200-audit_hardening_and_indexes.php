<?php

declare(strict_types=1);

use App\Interfaces\MigrationInterface;
use App\Services\DB;

return new class() implements MigrationInterface {
    public function up(): int
    {
        $pdo = DB::getPdo();

        $tableExists = static function (string $table) use ($pdo): bool {
            return (bool) $pdo->query("SHOW TABLES LIKE '{$table}'")->fetch();
        };

        $hasIndex = static function (string $table, string $indexName) use ($pdo): bool {
            return (bool) $pdo->query("SHOW INDEX FROM `{$table}` WHERE Key_name = '{$indexName}'")->fetch();
        };

        $addIdx = static function (string $table, string $indexName, string $columns) use ($pdo, $tableExists, $hasIndex): void {
            if ($tableExists($table) && ! $hasIndex($table, $indexName)) {
                $pdo->exec("ALTER TABLE `{$table}` ADD KEY `{$indexName}` ({$columns});");
            }
        };

        $dropIdx = static function (string $table, string $indexName) use ($pdo, $tableExists, $hasIndex): void {
            if ($tableExists($table) && $hasIndex($table, $indexName)) {
                $pdo->exec("ALTER TABLE `{$table}` DROP KEY `{$indexName}`;");
            }
        };

        // 1. Create server_report_dedup table for idempotent node report deduplication
        $pdo->exec("
            CREATE TABLE IF NOT EXISTS `server_report_dedup` (
                `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
                `node_id` BIGINT UNSIGNED NOT NULL,
                `endpoint` VARCHAR(32) NOT NULL,
                `report_id` VARCHAR(64) NOT NULL,
                `created_at` INT UNSIGNED NOT NULL DEFAULT 0,
                PRIMARY KEY (`id`),
                UNIQUE KEY `uk_node_endpoint_report` (`node_id`, `endpoint`, `report_id`),
                KEY `idx_created_at` (`created_at`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        ");

        // 2. Deduplicate hourly_usage rows sharing (user_id, date) and add UNIQUE KEY
        if ($tableExists('hourly_usage')) {
            $hasBilledCol = (bool) $pdo->query("SHOW COLUMNS FROM `hourly_usage` LIKE 'billed_usage'")->fetch();

            $dupStmt = $pdo->query('
                SELECT `user_id`, `date`
                FROM `hourly_usage`
                GROUP BY `user_id`, `date`
                HAVING COUNT(*) > 1
            ');

            if ($dupStmt !== false) {
                $selectCols = $hasBilledCol
                    ? '`id`, `usage`, `billed_usage`'
                    : '`id`, `usage`';
                $rowsStmt = $pdo->prepare("
                    SELECT {$selectCols}
                    FROM `hourly_usage`
                    WHERE `user_id` = :user_id AND `date` = :date
                    ORDER BY `id` ASC
                ");
                $updateStmt = $hasBilledCol
                    ? $pdo->prepare('UPDATE `hourly_usage` SET `usage` = :usage, `billed_usage` = :billed_usage WHERE `id` = :id')
                    : $pdo->prepare('UPDATE `hourly_usage` SET `usage` = :usage WHERE `id` = :id');

                $decodeHours = static function (?string $raw): array {
                    $result = array_fill(0, 24, 0);
                    if ($raw === null || $raw === '') {
                        return $result;
                    }
                    $decoded = json_decode($raw, true);
                    if (! is_array($decoded)) {
                        return $result;
                    }
                    for ($h = 0; $h < 24; $h++) {
                        $result[$h] = (int) ($decoded[$h] ?? 0);
                    }
                    return $result;
                };

                foreach ($dupStmt->fetchAll(PDO::FETCH_ASSOC) as $dup) {
                    $rowsStmt->execute([
                        'user_id' => $dup['user_id'],
                        'date' => $dup['date'],
                    ]);
                    $rows = $rowsStmt->fetchAll(PDO::FETCH_ASSOC);
                    if (count($rows) <= 1) {
                        continue;
                    }

                    $keepId = (int) $rows[0]['id'];
                    $mergedUsage = array_fill(0, 24, 0);
                    $mergedBilled = array_fill(0, 24, 0);
                    $deleteIds = [];

                    foreach ($rows as $idx => $row) {
                        $usageHours = $decodeHours(isset($row['usage']) ? (string) $row['usage'] : null);
                        $billedRaw = $hasBilledCol ? ($row['billed_usage'] ?? null) : null;
                        $billedHours = $billedRaw !== null ? $decodeHours((string) $billedRaw) : $usageHours;

                        for ($h = 0; $h < 24; $h++) {
                            $mergedUsage[$h] += $usageHours[$h];
                            $mergedBilled[$h] += $billedHours[$h];
                        }

                        if ($idx > 0) {
                            $deleteIds[] = (int) $row['id'];
                        }
                    }

                    if ($hasBilledCol) {
                        $updateStmt->execute([
                            'usage' => json_encode($mergedUsage),
                            'billed_usage' => json_encode($mergedBilled),
                            'id' => $keepId,
                        ]);
                    } else {
                        $updateStmt->execute([
                            'usage' => json_encode($mergedUsage),
                            'id' => $keepId,
                        ]);
                    }

                    if ($deleteIds !== []) {
                        $placeholders = implode(', ', array_fill(0, count($deleteIds), '?'));
                        $delStmt = $pdo->prepare("DELETE FROM `hourly_usage` WHERE `id` IN ({$placeholders})");
                        $delStmt->execute($deleteIds);
                    }
                }
            }

            if (! $hasIndex('hourly_usage', 'uk_user_date')) {
                $pdo->exec('ALTER TABLE `hourly_usage` ADD UNIQUE KEY `uk_user_date` (`user_id`, `date`);');
            }

            $dropIdx('hourly_usage', 'user_id_date');
        }

        // 3. Add missing indexes idempotently
        $addIdx('invoice', 'idx_status_update_time', '`status`, `update_time`');
        $addIdx('invoice', 'idx_status_pay_time', '`status`, `pay_time`');
        $addIdx('email_queue', 'idx_time', '`time`');
        $addIdx('user_traffic_rollover_log', 'idx_created_at', '`created_at`');
        $addIdx('user_traffic_exchange_log', 'idx_created_at', '`created_at`');
        $addIdx('node_user_ipv6_allocations', 'idx_rotated_at', '`rotated_at`');
        $addIdx('user_session', 'idx_expires_at', '`expires_at`');

        // 4. Drop redundant duplicate indexes idempotently only when the primary/canonical index exists
        if ($tableExists('detect_log') && $hasIndex('detect_log', 'datetime') && $hasIndex('detect_log', 'idx_datetime')) {
            $dropIdx('detect_log', 'idx_datetime');
        }

        foreach (['invoice', 'order', 'product', 'gift_card'] as $tbl) {
            if ($tableExists($tbl) && $hasIndex($tbl, 'PRIMARY') && $hasIndex($tbl, 'id')) {
                $dropIdx($tbl, 'id');
            }
        }

        return 2026122200;
    }

    public function down(): int
    {
        $pdo = DB::getPdo();

        $tableExists = static function (string $table) use ($pdo): bool {
            return (bool) $pdo->query("SHOW TABLES LIKE '{$table}'")->fetch();
        };

        $hasIndex = static function (string $table, string $indexName) use ($pdo): bool {
            return (bool) $pdo->query("SHOW INDEX FROM `{$table}` WHERE Key_name = '{$indexName}'")->fetch();
        };

        $dropIdx = static function (string $table, string $indexName) use ($pdo, $tableExists, $hasIndex): void {
            if ($tableExists($table) && $hasIndex($table, $indexName)) {
                $pdo->exec("ALTER TABLE `{$table}` DROP KEY `{$indexName}`;");
            }
        };

        $dropIdx('user_session', 'idx_expires_at');
        $dropIdx('node_user_ipv6_allocations', 'idx_rotated_at');
        $dropIdx('user_traffic_exchange_log', 'idx_created_at');
        $dropIdx('user_traffic_rollover_log', 'idx_created_at');
        $dropIdx('email_queue', 'idx_time');
        $dropIdx('invoice', 'idx_status_pay_time');
        $dropIdx('invoice', 'idx_status_update_time');

        if ($tableExists('hourly_usage')) {
            $dropIdx('hourly_usage', 'uk_user_date');
            if (! $hasIndex('hourly_usage', 'user_id_date')) {
                $pdo->exec('ALTER TABLE `hourly_usage` ADD KEY `user_id_date` (`user_id`, `date`);');
            }
        }

        $pdo->exec('DROP TABLE IF EXISTS `server_report_dedup`;');

        return 2026121200;
    }
};
