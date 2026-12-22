<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Config;
use App\Models\DetectBanLog;
use App\Models\DetectLog;
use App\Models\DetectRule;
use App\Models\EmailQueue;
use App\Models\GiftCard;
use App\Models\HourlyUsage;
use App\Models\Invoice;
use App\Models\LoginIp;
use App\Models\Node;
use App\Models\NodeUserIPv6Allocation;
use App\Models\OnlineLog;
use App\Models\Order;
use App\Models\Payback;
use App\Models\Paylist;
use App\Models\Product;
use App\Models\SiteDailyStat;
use App\Models\SubscribeLog;
use App\Models\Ticket;
use App\Models\User;
use App\Models\UserMoneyLog;
use App\Models\UserSession;
use App\Models\UserTrafficExchangeLog;
use App\Models\UserTrafficRolloverLog;
use App\Models\UserTrafficStat;
use App\Utils\Tools;
use DateTime;
use function abs;
use function array_chunk;
use function array_fill;
use function array_filter;
use function array_keys;
use function array_map;
use function array_shift;
use function array_slice;
use function array_sum;
use function array_unique;
use function array_values;
use function arsort;
use function checkdate;
use function compact;
use function count;
use function date;
use function floatval;
use function in_array;
use function is_array;
use function is_null;
use function json_decode;
use function json_encode;
use function krsort;
use function ksort;
use function max;
use function mb_stripos;
use function min;
use function preg_match;
use function round;
use function sort;
use function str_contains;
use function str_pad;
use function strtolower;
use function strtotime;
use function strtoupper;
use function substr;
use function time;
use function trim;
use function uasort;
use const SORT_NUMERIC;
use const STR_PAD_LEFT;

final class Analytics
{
    /**
     * 获取累计收入
     */
    public static function getIncome(string $req): float
    {
        $today = strtotime('00:00:00');
        $paylist = new Paylist();
        $number = match ($req) {
            'today' => $paylist->where('status', 1)
                ->whereBetween('datetime', [$today, time()])
                ->sum('total'),
            'yesterday' => $paylist->where('status', 1)
                ->whereBetween('datetime', [strtotime('-1 day', $today), $today])
                ->sum('total'),
            'this month' => $paylist->where('status', 1)
                ->whereBetween('datetime', [strtotime('first day of this month 00:00:00'), time()])
                ->sum('total'),
            default => $paylist->where('status', 1)->sum('total'),
        };

        return is_null($number) ? 0.00 : round(floatval($number), 2);
    }

    public static function getTotalUser(): int
    {
        return (new User())->count();
    }

    public static function getCheckinUser(): int
    {
        return (new User())->where('last_check_in_time', '>', 0)->count();
    }

    public static function getTodayCheckinUser(): int
    {
        return (new User())->where('last_check_in_time', '>', strtotime('today'))->count();
    }

    public static function getTrafficUsage(): string
    {
        $row = (new User())->selectRaw('COALESCE(SUM(u), 0) + COALESCE(SUM(d), 0) as total')->first();

        return Tools::autoBytes((int) ($row->total ?? 0));
    }

    public static function getTodayTrafficUsage(): string
    {
        return Tools::autoBytes((new User())->sum('transfer_today'));
    }

    public static function getRawTodayTrafficUsage(): int
    {
        return (new User())->sum('transfer_today');
    }

    public static function getRawGbTodayTrafficUsage(): float
    {
        return Tools::bToGB((new User())->sum('transfer_today'));
    }

    private static function sumLastTrafficBytes(): int
    {
        $row = (new User())
            ->selectRaw('COALESCE(SUM(u), 0) + COALESCE(SUM(d), 0) - COALESCE(SUM(transfer_today), 0) as total')
            ->first();

        return (int) ($row->total ?? 0);
    }

    private static function sumUnusedTrafficBytes(): int
    {
        $row = (new User())
            ->selectRaw('COALESCE(SUM(transfer_enable), 0) - COALESCE(SUM(u), 0) - COALESCE(SUM(d), 0) as total')
            ->first();

        return (int) ($row->total ?? 0);
    }

    public static function getLastTrafficUsage(): string
    {
        return Tools::autoBytes(self::sumLastTrafficBytes());
    }

    public static function getRawLastTrafficUsage(): int
    {
        return self::sumLastTrafficBytes();
    }

    public static function getRawGbLastTrafficUsage(): float
    {
        return Tools::bToGB(self::sumLastTrafficBytes());
    }

    public static function getUnusedTrafficUsage(): string
    {
        return Tools::autoBytes(self::sumUnusedTrafficBytes());
    }

    public static function getRawUnusedTrafficUsage(): int
    {
        return self::sumUnusedTrafficBytes();
    }

    public static function getRawGbUnusedTrafficUsage(): float
    {
        return Tools::bToGB(self::sumUnusedTrafficBytes());
    }

    public static function getTotalTraffic(): string
    {
        return Tools::autoBytes((new User())->sum('transfer_enable'));
    }

    public static function getRawTotalTraffic(): int
    {
        return (new User())->sum('transfer_enable');
    }

    public static function getRawGbTotalTraffic(): float
    {
        return Tools::bToGB((new User())->sum('transfer_enable'));
    }

    public static function getTotalNode(): int
    {
        return (new Node())->where('node_heartbeat', '>', 0)->count();
    }

    public static function getAliveNode(): int
    {
        return (new Node())->where('node_heartbeat', '>', time() - 600)->count();
    }

    public static function getInactiveUser(): int
    {
        return (new User())->where('is_inactive', 1)->count();
    }

    public static function getActiveUser(): int
    {
        return (new User())->where('is_inactive', 0)->count();
    }

    public static function getUserHourlyUsage(int $user_id, string $date): array
    {
        return self::getUserHourlyUsagePair($user_id, $date)['raw'];
    }

    /**
     * @return array{raw: array<int, int>, billed: array<int, int>}
     */
    public static function getUserHourlyUsagePair(int $user_id, string $date): array
    {
        $hourly_usage = (new HourlyUsage())->where('user_id', $user_id)->where('date', $date)->first();
        if (! $hourly_usage) {
            $empty = array_fill(0, 24, 0);

            return ['raw' => $empty, 'billed' => $empty];
        }

        $raw = HourlyUsage::decodeHourlyArray((string) $hourly_usage->usage);
        $billed = $hourly_usage->billed_usage !== null
            ? HourlyUsage::decodeHourlyArray((string) $hourly_usage->billed_usage)
            : $raw;

        return ['raw' => $raw, 'billed' => $billed];
    }

    public static function getUserTodayHourlyUsage(int $user_id): array
    {
        $date = date('Y-m-d');

        return self::getUserHourlyUsage($user_id, $date);
    }

    public static function getUserPast24HoursUsage(int $user_id): array
    {
        $usage_cache = [];
        $usage = [];
        $billed_usage = [];
        $labels = [];

        for ($i = 23; $i >= 0; $i--) {
            $timestamp = time() - $i * 3600;
            $date = date('Y-m-d', $timestamp);
            $hour = (int) date('H', $timestamp);
            $labels[] = date('H', $timestamp);

            if (! isset($usage_cache[$date])) {
                $usage_cache[$date] = self::getUserHourlyUsagePair($user_id, $date);
            }

            $usage[] = $usage_cache[$date]['raw'][$hour] ?? 0;
            $billed_usage[] = $usage_cache[$date]['billed'][$hour] ?? 0;
        }

        return [
            'usage' => $usage,
            'billed_usage' => $billed_usage,
            'labels' => $labels,
        ];
    }

    public static function getUserPast30DaysUsage(int $user_id): array
    {
        $stat = UserTrafficStat::getOrUpdate($user_id);
        $daily_usage = UserTrafficStat::decodeUsageArray($stat->daily_usage, 30);
        $daily_billed_usage = UserTrafficStat::decodeUsageArray($stat->daily_billed_usage, 30, $daily_usage);

        array_shift($daily_usage);
        $daily_usage[] = 0;
        array_shift($daily_billed_usage);
        $daily_billed_usage[] = 0;

        $today_pair = self::getUserHourlyUsagePair($user_id, date('Y-m-d'));
        $daily_usage[29] += (int) array_sum($today_pair['raw']);
        $daily_billed_usage[29] += (int) array_sum($today_pair['billed']);

        $labels = [];
        for ($i = 29; $i >= 0; $i--) {
            $labels[] = date('m-d', strtotime("-{$i} days"));
        }

        return [
            'usage' => $daily_usage,
            'billed_usage' => $daily_billed_usage,
            'labels' => $labels,
        ];
    }

    public static function getUserPast12MonthsUsage(int $user_id): array
    {
        $stat = UserTrafficStat::getOrUpdate($user_id);
        $monthly_usage = UserTrafficStat::decodeUsageArray($stat->monthly_usage, 12);
        $monthly_billed_usage = UserTrafficStat::decodeUsageArray($stat->monthly_billed_usage, 12, $monthly_usage);

        if ($stat->monthly_last_month !== date('Y-m')) {
            array_shift($monthly_usage);
            $monthly_usage[] = 0;
            array_shift($monthly_billed_usage);
            $monthly_billed_usage[] = 0;
        }

        $today_pair = self::getUserHourlyUsagePair($user_id, date('Y-m-d'));
        $monthly_usage[11] += (int) array_sum($today_pair['raw']);
        $monthly_billed_usage[11] += (int) array_sum($today_pair['billed']);

        $labels = [];
        $dt = new DateTime('first day of this month');
        $dt->modify('-11 months');
        for ($i = 0; $i < 12; $i++) {
            $labels[] = $dt->format('Y-m');
            $dt->modify('+1 month');
        }

        return [
            'usage' => $monthly_usage,
            'billed_usage' => $monthly_billed_usage,
            'labels' => $labels,
        ];
    }

    private const PAID_ORDER_STATUSES = ['activated', 'expired', 'superseded'];

    /**
     * 归一化用户等级快照为对齐长度的时间序列
     *
     * @param array<int, array<string|int, int>> $snapshots
     *
     * @return array<string, array<int, int>>
     */
    private static function normalizeClassSeries(array $snapshots): array
    {
        $allClasses = [];
        foreach ($snapshots as $snapshot) {
            foreach ($snapshot as $cls => $_cnt) {
                $allClasses[(string) $cls] = true;
            }
        }

        $sortedClasses = array_keys($allClasses);
        sort($sortedClasses, SORT_NUMERIC);

        $classSeries = [];
        foreach ($sortedClasses as $cls) {
            $series = [];
            foreach ($snapshots as $snapshot) {
                $series[] = (int) ($snapshot[$cls] ?? 0);
            }
            $classSeries[$cls] = $series;
        }

        return $classSeries;
    }

    /**
     * 解析日/月/年视图对应的时间区间及上期对比区间
     *
     * @return array{startDate: string, endDate: string, startTs: int, endTs: int, prevStartTs: int, prevEndTs: int}
     */
    private static function resolvePeriod(string $mode, string $month, string $year, string $date = ''): array
    {
        if (! preg_match('/^\d{4}-\d{2}-\d{2}$/', $date)
            || ! checkdate((int) substr($date, 5, 2), (int) substr($date, 8, 2), (int) substr($date, 0, 4))
            || (int) substr($date, 0, 4) < 1970
            || (int) substr($date, 0, 4) > 2100
        ) {
            $date = date('Y-m-d');
        }
        if (! preg_match('/^\d{4}-\d{2}$/', $month)
            || ! checkdate((int) substr($month, 5, 2), 1, (int) substr($month, 0, 4))
            || (int) substr($month, 0, 4) < 1970
            || (int) substr($month, 0, 4) > 2100
        ) {
            $month = date('Y-m');
        }
        if (! preg_match('/^\d{4}$/', $year) || (int) $year < 1970 || (int) $year > 2100) {
            $year = date('Y');
        }

        $now = time();

        if ($mode === 'day') {
            $startTs = strtotime($date . ' 00:00:00');
            $prevDate = date('Y-m-d', strtotime($date . ' -1 day'));
            $prevStartTs = strtotime($prevDate . ' 00:00:00');
            $prevDayEndTs = strtotime($prevDate . ' 23:59:59');

            if ($date === date('Y-m-d')) {
                $endTs = $now;
                $prevEndTs = min($prevDayEndTs, $prevStartTs + max(0, $now - $startTs));
            } else {
                $endTs = strtotime($date . ' 23:59:59');
                $prevEndTs = $prevDayEndTs;
            }

            return [
                'startDate'   => $date,
                'endDate'     => $date,
                'startTs'     => $startTs,
                'endTs'       => $endTs,
                'prevStartTs' => $prevStartTs,
                'prevEndTs'   => $prevEndTs,
            ];
        }

        if ($mode === 'year') {
            $startDate = $year . '-01-01';
            $endDate = $year . '-12-31';
            $startTs = strtotime($startDate . ' 00:00:00');
            $prevYear = (string) ((int) $year - 1);
            $prevStartTs = strtotime($prevYear . '-01-01 00:00:00');
            $prevYearEndTs = strtotime($prevYear . '-12-31 23:59:59');

            if ($year === date('Y')) {
                $endTs = $now;
                $prevEndTs = min($prevYearEndTs, $prevStartTs + max(0, $now - $startTs));
            } else {
                $endTs = strtotime($endDate . ' 23:59:59');
                $prevEndTs = $prevYearEndTs;
            }

            return [
                'startDate'   => $startDate,
                'endDate'     => $endDate,
                'startTs'     => $startTs,
                'endTs'       => $endTs,
                'prevStartTs' => $prevStartTs,
                'prevEndTs'   => $prevEndTs,
            ];
        }

        $startDate = $month . '-01';
        $endDate = date('Y-m-t', strtotime($startDate));
        $startTs = strtotime($startDate . ' 00:00:00');
        $prevMonthStart = strtotime($startDate . ' -1 month');
        $prevMonthEndTs = strtotime(date('Y-m-t', $prevMonthStart) . ' 23:59:59');

        if ($month === date('Y-m')) {
            $endTs = $now;
            $prevStartTs = $prevMonthStart;
            $prevEndTs = min($prevMonthEndTs, $prevMonthStart + max(0, $now - $startTs));
        } else {
            $endTs = strtotime($endDate . ' 23:59:59');
            $prevStartTs = $prevMonthStart;
            $prevEndTs = $prevMonthEndTs;
        }

        return [
            'startDate'   => $startDate,
            'endDate'     => $endDate,
            'startTs'     => $startTs,
            'endTs'       => $endTs,
            'prevStartTs' => $prevStartTs,
            'prevEndTs'   => $prevEndTs,
        ];
    }

    /**
     * 计算当期与上期已支付流水的环比
     *
     * @return array{current: float, previous: float, diffPercent: float|null}
     */
    private static function computeIncomeComparison(int $startTs, int $endTs, int $prevStartTs, int $prevEndTs): array
    {
        $current = (float) (Paylist::where('status', 1)
            ->whereBetween('datetime', [$startTs, $endTs])
            ->sum('total') ?? 0);

        $previous = (float) (Paylist::where('status', 1)
            ->whereBetween('datetime', [$prevStartTs, $prevEndTs])
            ->sum('total') ?? 0);

        $diffPercent = $previous > 0
            ? round(($current - $previous) / $previous * 100, 1)
            : null;

        return [
            'current'     => round($current, 2),
            'previous'    => round($previous, 2),
            'diffPercent' => $diffPercent,
        ];
    }

    private static function hourBucketExpr(string $column, int $dayStart, string $driver): string
    {
        if ($driver === 'sqlite') {
            return "CAST((({$column} - {$dayStart}) / 3600) AS INTEGER)";
        }

        return "FLOOR((CAST({$column} AS SIGNED) - {$dayStart}) / 3600)";
    }

    private static function remarkContainsAny(string $remark, array $needles): bool
    {
        foreach ($needles as $needle) {
            if (mb_stripos($remark, $needle, 0, 'UTF-8') !== false) {
                return true;
            }
        }

        return false;
    }

    /**
     * 汇总指定日期 24 小时全站原始/计费流量字节数及当日连接 DAU
     *
     * @return array{rawHourly: array<int, int>, billedHourly: array<int, int>, rawTotal: int, billedTotal: int, activeUsers: int}
     */
    private static function sumHourlyUsageDetail(string $date): array
    {
        $rawHourly = array_fill(0, 24, 0);
        $billedHourly = array_fill(0, 24, 0);
        $rawTotal = 0;
        $billedTotal = 0;
        $activeUserMap = [];

        HourlyUsage::where('date', $date)->chunkById(500, static function ($records) use (&$rawHourly, &$billedHourly, &$rawTotal, &$billedTotal, &$activeUserMap): void {
            foreach ($records as $record) {
                $hours = json_decode((string) $record->usage, true);
                if (! is_array($hours)) {
                    continue;
                }
                $billedHours = $record->billed_usage !== null
                    ? json_decode((string) $record->billed_usage, true)
                    : null;
                $hasBilled = is_array($billedHours) && count($billedHours) === 24;
                $userRaw = 0;
                $userBilled = 0;
                for ($h = 0; $h < 24; $h++) {
                    $rb = (int) ($hours[$h] ?? 0);
                    $bb = $hasBilled ? (int) ($billedHours[$h] ?? 0) : $rb;
                    $rawHourly[$h] += $rb;
                    $billedHourly[$h] += $bb;
                    $rawTotal += $rb;
                    $billedTotal += $bb;
                    $userRaw += $rb;
                    $userBilled += $bb;
                }
                if ($userRaw > 0 || $userBilled > 0) {
                    $activeUserMap[(int) $record->user_id] = true;
                }
            }
        });

        return [
            'rawHourly'    => $rawHourly,
            'billedHourly' => $billedHourly,
            'rawTotal'     => $rawTotal,
            'billedTotal'  => $billedTotal,
            'activeUsers'  => count($activeUserMap),
        ];
    }

    /**
     * 批量加载用户信息索引，避免重复写查用户映射逻辑
     *
     * @param array<int, int|string> $userIds
     * @param array<int, string>     $columns
     *
     * @return array<int, User>
     */
    private static function loadUserMap(array $userIds, array $columns = ['id', 'user_name', 'email']): array
    {
        $cleanIds = array_values(array_unique(array_filter(array_map('intval', $userIds), static fn (int $id): bool => $id > 0)));
        if ($cleanIds === []) {
            return [];
        }

        $map = [];
        foreach (array_chunk($cleanIds, 500) as $chunk) {
            foreach (User::whereIn('id', $chunk)->get($columns) as $u) {
                $map[(int) $u->id] = $u;
            }
        }

        return $map;
    }

    /**
     * 检查每日定时任务（含停摆超时）、邮件队列异常及节点 IPv6 异常回退状态（仅异常时在前端高亮提示）
     *
     * @return array{dailyJobOk: bool, dailyJobStatus: string, dailyJobTime: int, dailyJobStale: bool, dailyJobAgeHours: int, emailFailedCount: int, emailPendingCount: int, ipv6FallbackCount: int, hasIssue: bool}
     */
    public static function getSystemHealthAlert(): array
    {
        return Cache::remember('analytics:system_health_alert', 60, static function (): array {
            $now = time();
            $status = trim((string) Config::obtain('last_daily_job_status'));
            $jobTime = (int) Config::obtain('last_daily_job_time');
            $dailyJobOk = $status === '' || $status === 'success';
            $dailyJobAgeHours = $jobTime > 0 ? (int) max(0, ($now - $jobTime) / 3600) : 0;
            $dailyJobStale = $jobTime > 0 && ($now - $jobTime) > 26 * 3600;
            $emailFailedCount = EmailQueue::where('attempts', '>', 0)
                ->where('last_error', '!=', '')
                ->count();
            $emailPendingCount = EmailQueue::where('time', '<', $now - 600)
                ->where(static function ($q): void {
                    $q->whereNull('last_error')->orWhere('last_error', '');
                })
                ->count();
            $ipv6FallbackCount = Node::where('type', 1)
                ->where('user_ipv6_status', UserIPv6::STATUS_FALLBACK)
                ->count();

            return [
                'dailyJobOk'        => $dailyJobOk,
                'dailyJobStatus'    => $status !== '' ? $status : 'success',
                'dailyJobTime'      => $jobTime,
                'dailyJobStale'     => $dailyJobStale,
                'dailyJobAgeHours'  => $dailyJobAgeHours,
                'emailFailedCount'  => $emailFailedCount,
                'emailPendingCount' => $emailPendingCount,
                'ipv6FallbackCount' => $ipv6FallbackCount,
                'hasIssue'          => ! $dailyJobOk
                    || $dailyJobStale
                    || $emailFailedCount > 0
                    || $emailPendingCount > 0
                    || $ipv6FallbackCount > 0,
            ];
        });
    }

    /**
     * 为尚未落盘 SiteDailyStat 的当日生成实时统计行
     */
    private static function buildLiveDayRow(string $date): object
    {
        $dayStart = strtotime($date . ' 00:00:00');
        $dayEnd = time();
        $usageDetail = self::sumHourlyUsageDetail($date);

        $income = (float) (Paylist::where('status', 1)
            ->whereBetween('datetime', [$dayStart, $dayEnd])
            ->sum('total') ?? 0);
        $refundAmount = (float) (Invoice::where('status', 'refunded_balance')
            ->whereBetween('update_time', [$dayStart, $dayEnd])
            ->sum('price') ?? 0);
        $newUsers = User::whereBetween('reg_date', [$date . ' 00:00:00', $date . ' 23:59:59'])->count();
        $checkinUsers = User::whereBetween('last_check_in_time', [$dayStart, $dayEnd])->count();
        $activeUsers = User::where('is_inactive', 0)->count();
        $classSnapshot = self::getUserClassDistribution();
        $kickCount = OnlineLog::whereBetween('kicked_at', [$dayStart, $dayEnd])->count();
        $detectHits = DetectLog::whereBetween('datetime', [$dayStart, $dayEnd])->count();

        return (object) [
            'date'                 => $date,
            'income'               => round($income, 2),
            'refund_amount'        => round($refundAmount, 2),
            'new_users'            => $newUsers,
            'active_users'         => $activeUsers,
            'active_traffic_users' => $usageDetail['activeUsers'],
            'traffic'              => $usageDetail['rawTotal'],
            'billed_traffic'       => $usageDetail['billedTotal'],
            'class_snapshot'       => json_encode($classSnapshot === [] ? (object) [] : $classSnapshot),
            'checkin_users'        => $checkinUsers,
            'kick_count'           => $kickCount,
            'detect_hits'          => $detectHits,
        ];
    }

    /**
     * 若区间覆盖今天且今天尚未落盘 SiteDailyStat，则追加今日实时数据行
     *
     * @param iterable<int, object> $rows
     *
     * @return array<int, object>
     */
    private static function appendTodayIfMissing(iterable $rows, string $startDate, string $endDate): array
    {
        $list = [];
        $today = date('Y-m-d');
        $hasToday = false;

        foreach ($rows as $row) {
            $list[] = $row;
            if ((string) $row->date === $today) {
                $hasToday = true;
            }
        }

        if (! $hasToday && $today >= $startDate && $today <= $endDate) {
            $list[] = self::buildLiveDayRow($today);
        }

        return $list;
    }

    /**
     * 日视图：查看指定某天的 24 小时分时明细与当日快照
     */
    public static function getSiteDailyStats(string $date): array
    {
        $period = self::resolvePeriod('day', date('Y-m'), date('Y'), $date);
        $resolvedDate = $period['startDate'];
        $dayStart = $period['startTs'];
        $dayEnd = $period['endTs'];
        $today = date('Y-m-d');

        $stat = SiteDailyStat::where('date', $resolvedDate)->first();

        $hourlyIncome = array_fill(0, 24, 0.0);
        $payDriver = (new Paylist())->getConnection()->getDriverName();
        $payHourExpr = self::hourBucketExpr('datetime', $dayStart, $payDriver);
        $payHourRows = Paylist::where('status', 1)
            ->whereBetween('datetime', [$dayStart, $dayEnd])
            ->selectRaw("{$payHourExpr} as h, COALESCE(SUM(total), 0) as amt")
            ->groupByRaw($payHourExpr)
            ->get();
        foreach ($payHourRows as $row) {
            $h = (int) $row->h;
            if ($h >= 0 && $h < 24) {
                $hourlyIncome[$h] = round((float) $row->amt, 2);
            }
        }

        $hourlyNewUsers = array_fill(0, 24, 0);
        $regHourRows = User::whereBetween('reg_date', [$resolvedDate . ' 00:00:00', $resolvedDate . ' 23:59:59'])
            ->selectRaw('SUBSTR(reg_date, 12, 2) as h, COUNT(*) as cnt')
            ->groupByRaw('SUBSTR(reg_date, 12, 2)')
            ->get();
        foreach ($regHourRows as $row) {
            $h = (int) $row->h;
            if ($h >= 0 && $h < 24) {
                $hourlyNewUsers[$h] = (int) $row->cnt;
            }
        }

        $hourlyBytes = null;
        if ($stat !== null && $stat->hourly_traffic !== null) {
            $decoded = json_decode((string) $stat->hourly_traffic, true);
            if (is_array($decoded) && count($decoded) === 24) {
                $hourlyBytes = array_map(static fn ($v): int => (int) $v, $decoded);
            }
        }
        $usageDetail = self::sumHourlyUsageDetail($resolvedDate);
        if ($hourlyBytes === null) {
            $hourlyBytes = $usageDetail['rawHourly'];
        }
        $trafficGb = array_map(static fn (int $b): float => round($b / (1024 ** 3), 2), $hourlyBytes);
        if ($usageDetail['billedTotal'] > 0) {
            $billedHourlyBytes = $usageDetail['billedHourly'];
        } elseif ($stat !== null && (int) $stat->traffic > 0 && (int) ($stat->billed_traffic ?? 0) > 0) {
            $ratio = (int) $stat->billed_traffic / (int) $stat->traffic;
            $billedHourlyBytes = array_map(static fn (int $b): int => (int) round($b * $ratio), $hourlyBytes);
        } else {
            $billedHourlyBytes = $hourlyBytes;
        }
        $billedTrafficGb = array_map(static fn (int $b): float => round($b / (1024 ** 3), 2), $billedHourlyBytes);

        if ($stat !== null) {
            $activeCount = (int) $stat->active_users;
            $activeDau = (int) ($stat->active_traffic_users ?? 0) > 0
                ? (int) $stat->active_traffic_users
                : $usageDetail['activeUsers'];
            $checkinCount = (int) ($stat->checkin_users ?? 0);
            $refundAmount = (float) ($stat->refund_amount ?? 0);
            $snapshot = json_decode((string) $stat->class_snapshot, true) ?: [];
        } elseif ($resolvedDate === $today) {
            $activeCount = User::where('is_inactive', 0)->count();
            $activeDau = $usageDetail['activeUsers'];
            $checkinCount = User::whereBetween('last_check_in_time', [$dayStart, $dayEnd])->count();
            $refundAmount = (float) (Invoice::where('status', 'refunded_balance')
                ->whereBetween('update_time', [$dayStart, $dayEnd])
                ->sum('price') ?? 0);
            $snapshot = self::getUserClassDistribution();
        } else {
            $activeCount = 0;
            $activeDau = $usageDetail['activeUsers'];
            $checkinCount = 0;
            $refundAmount = (float) (Invoice::where('status', 'refunded_balance')
                ->whereBetween('update_time', [$dayStart, $dayEnd])
                ->sum('price') ?? 0);
            $snapshot = [];
        }

        $summaryIncome = ($payHourRows->isEmpty() && $stat !== null && (float) $stat->income > 0)
            ? round((float) $stat->income, 2)
            : round(array_sum($hourlyIncome), 2);
        $summaryNewUsers = ($regHourRows->isEmpty() && $stat !== null && (int) $stat->new_users > 0)
            ? (int) $stat->new_users
            : (int) array_sum($hourlyNewUsers);
        $hourlySumBytes = array_sum($hourlyBytes);
        $summaryTrafficBytes = ($hourlySumBytes === 0 && $stat !== null && (int) $stat->traffic > 0)
            ? (int) $stat->traffic
            : $hourlySumBytes;
        $summaryTrafficGb = round($summaryTrafficBytes / (1024 ** 3), 2);
        $summaryBilledBytes = $usageDetail['billedTotal'] > 0
            ? $usageDetail['billedTotal']
            : (($stat !== null && (int) ($stat->billed_traffic ?? 0) > 0) ? (int) $stat->billed_traffic : $summaryTrafficBytes);

        $hours = [];
        for ($h = 0; $h < 24; $h++) {
            $hours[] = str_pad((string) $h, 2, '0', STR_PAD_LEFT) . ':00';
        }

        $incomeComparison = self::computeIncomeComparison(
            $period['startTs'],
            $period['endTs'],
            $period['prevStartTs'],
            $period['prevEndTs']
        );

        return [
            'date'               => $resolvedDate,
            'hours'              => $hours,
            'income'             => $hourlyIncome,
            'newUsers'           => $hourlyNewUsers,
            'trafficGb'          => $trafficGb,
            'trafficBytes'       => $hourlyBytes,
            'billedTrafficGb'    => $billedTrafficGb,
            'billedTrafficBytes' => $billedHourlyBytes,
            'activeUsers'        => [$activeCount],
            'activeTrafficUsers' => [$activeDau],
            'checkinUsers'       => [$checkinCount],
            'refundAmount'       => [round($refundAmount, 2)],
            'classSnapshot'      => (object) $snapshot,
            'isLive'             => $stat === null && $resolvedDate === $today,
            'summary'            => [
                'income'             => $summaryIncome,
                'refundAmount'       => round($refundAmount, 2),
                'newUsers'           => $summaryNewUsers,
                'trafficGb'          => $summaryTrafficGb,
                'trafficBytes'       => $summaryTrafficBytes,
                'billedTrafficBytes' => $summaryBilledBytes,
                'activeUsers'        => $activeCount,
                'activeTrafficUsers' => $activeDau,
                'checkinUsers'       => $checkinCount,
            ],
            'incomeComparison'   => $incomeComparison,
            'systemHealth'       => self::getSystemHealthAlert(),
        ];
    }

    /**
     * 月视图：查指定月份每天的全站统计（若为本月则补充今日实时数据）
     * $month 格式 'YYYY-MM'
     */
    public static function getSiteDailyByMonth(string $month): array
    {
        $period = self::resolvePeriod('month', $month, date('Y'));
        $rawRows = SiteDailyStat::whereBetween('date', [$period['startDate'], $period['endDate']])
            ->orderBy('date')
            ->get();
        $rows = self::appendTodayIfMissing($rawRows, $period['startDate'], $period['endDate']);

        $dates              = [];
        $income             = [];
        $refundAmount       = [];
        $newUsers           = [];
        $activeUsers        = [];
        $activeTrafficUsers = [];
        $checkinUsers       = [];
        $trafficGb          = [];
        $trafficBytes       = [];
        $billedTrafficGb    = [];
        $billedTrafficBytes = [];
        $snapshots          = [];

        foreach ($rows as $row) {
            $rawB = (int) $row->traffic;
            $billedB = (int) ($row->billed_traffic ?? 0);
            $effectiveBilledB = $billedB > 0 ? $billedB : $rawB;

            $dates[]              = $row->date;
            $income[]             = (float) $row->income;
            $refundAmount[]       = (float) ($row->refund_amount ?? 0);
            $newUsers[]           = (int) $row->new_users;
            $activeUsers[]        = (int) $row->active_users;
            $activeTrafficUsers[] = (int) ($row->active_traffic_users ?? 0);
            $checkinUsers[]       = (int) ($row->checkin_users ?? 0);
            $trafficBytes[]       = $rawB;
            $trafficGb[]          = round($rawB / (1024 ** 3), 2);
            $billedTrafficBytes[] = $effectiveBilledB;
            $billedTrafficGb[]    = round($effectiveBilledB / (1024 ** 3), 2);
            $snapshots[]          = json_decode((string) $row->class_snapshot, true) ?: [];
        }

        $classSeries = self::normalizeClassSeries($snapshots);
        $incomeComparison = self::computeIncomeComparison(
            $period['startTs'],
            $period['endTs'],
            $period['prevStartTs'],
            $period['prevEndTs']
        );
        $systemHealth = self::getSystemHealthAlert();

        return compact(
            'dates',
            'income',
            'refundAmount',
            'newUsers',
            'activeUsers',
            'activeTrafficUsers',
            'checkinUsers',
            'trafficGb',
            'trafficBytes',
            'billedTrafficGb',
            'billedTrafficBytes',
            'classSeries',
            'incomeComparison',
            'systemHealth'
        );
    }

    /**
     * 按 YYYY-MM 聚合多天站点统计记录
     *
     * @param iterable<int, object> $rows
     *
     * @return array<string, array{income: float, refund_amount: float, new_users: int, active_users: int, active_traffic_users: int, dau_days: int, checkin_users: int, traffic: int, billed_traffic: int, class_snapshot: array<string, int>}>
     */
    private static function aggregateRowsByMonth(iterable $rows): array
    {
        $monthly = [];
        foreach ($rows as $row) {
            $ym = substr($row->date, 0, 7);
            if (! isset($monthly[$ym])) {
                $monthly[$ym] = [
                    'income'               => 0.0,
                    'refund_amount'        => 0.0,
                    'new_users'            => 0,
                    'active_users'         => 0,
                    'active_traffic_users' => 0,
                    'dau_days'             => 0,
                    'checkin_users'        => 0,
                    'traffic'              => 0,
                    'billed_traffic'       => 0,
                    'class_snapshot'       => [],
                ];
            }
            $rawB = (int) $row->traffic;
            $billedB = (int) ($row->billed_traffic ?? 0);
            $dau = (int) ($row->active_traffic_users ?? 0);

            $monthly[$ym]['income']         += (float) $row->income;
            $monthly[$ym]['refund_amount']  += (float) ($row->refund_amount ?? 0);
            $monthly[$ym]['new_users']      += (int) $row->new_users;
            $monthly[$ym]['active_users']    = (int) $row->active_users;
            if ($dau > 0) {
                $monthly[$ym]['active_traffic_users'] += $dau;
                $monthly[$ym]['dau_days']++;
            }
            $monthly[$ym]['checkin_users']  += (int) ($row->checkin_users ?? 0);
            $monthly[$ym]['traffic']        += $rawB;
            $monthly[$ym]['billed_traffic'] += ($billedB > 0 ? $billedB : $rawB);
            $monthly[$ym]['class_snapshot']  = json_decode((string) $row->class_snapshot, true) ?: [];
        }

        return $monthly;
    }

    /**
     * 年视图：指定年份全年12个月汇总（若为今年则补充今日实时数据）
     */
    public static function getSiteYearlyStats(string $year): array
    {
        $period = self::resolvePeriod('year', date('Y-m'), $year);
        $rawRows = SiteDailyStat::whereBetween('date', [$period['startDate'], $period['endDate']])
            ->orderBy('date')
            ->get();
        $rows = self::appendTodayIfMissing($rawRows, $period['startDate'], $period['endDate']);

        $monthly = self::aggregateRowsByMonth($rows);

        $months             = [];
        $income             = [];
        $refundAmount       = [];
        $newUsers           = [];
        $activeUsers        = [];
        $activeTrafficUsers = [];
        $checkinUsers       = [];
        $trafficGb          = [];
        $trafficBytes       = [];
        $billedTrafficGb    = [];
        $billedTrafficBytes = [];
        $snapshots          = [];

        $resolvedYear = substr($period['startDate'], 0, 4);
        for ($m = 1; $m <= 12; $m++) {
            $ym = $resolvedYear . '-' . str_pad((string) $m, 2, '0', STR_PAD_LEFT);
            $d = $monthly[$ym] ?? [
                'income'               => 0.0,
                'refund_amount'        => 0.0,
                'new_users'            => 0,
                'active_users'         => 0,
                'active_traffic_users' => 0,
                'dau_days'             => 0,
                'checkin_users'        => 0,
                'traffic'              => 0,
                'billed_traffic'       => 0,
                'class_snapshot'       => [],
            ];
            $months[]             = $ym;
            $income[]             = round($d['income'], 2);
            $refundAmount[]       = round($d['refund_amount'], 2);
            $newUsers[]           = $d['new_users'];
            $activeUsers[]        = $d['active_users'];
            $activeTrafficUsers[] = $d['dau_days'] > 0 ? (int) round($d['active_traffic_users'] / $d['dau_days']) : 0;
            $checkinUsers[]       = $d['checkin_users'];
            $trafficBytes[]       = (int) $d['traffic'];
            $trafficGb[]          = round($d['traffic'] / (1024 ** 3), 2);
            $billedTrafficBytes[] = (int) $d['billed_traffic'];
            $billedTrafficGb[]    = round($d['billed_traffic'] / (1024 ** 3), 2);
            $snapshots[]          = $d['class_snapshot'];
        }

        $classSeries = self::normalizeClassSeries($snapshots);
        $incomeComparison = self::computeIncomeComparison(
            $period['startTs'],
            $period['endTs'],
            $period['prevStartTs'],
            $period['prevEndTs']
        );
        $systemHealth = self::getSystemHealthAlert();

        return compact(
            'months',
            'income',
            'refundAmount',
            'newUsers',
            'activeUsers',
            'activeTrafficUsers',
            'checkinUsers',
            'trafficGb',
            'trafficBytes',
            'billedTrafficGb',
            'billedTrafficBytes',
            'classSeries',
            'incomeComparison',
            'systemHealth'
        );
    }

    /**
     * 本月 vs 上月同期收入对比
     */
    public static function getMonthlyIncomeComparison(): array
    {
        $period = self::resolvePeriod('month', date('Y-m'), date('Y'));
        $comp = self::computeIncomeComparison(
            $period['startTs'],
            $period['endTs'],
            $period['prevStartTs'],
            $period['prevEndTs']
        );

        return [
            'this_month'             => $comp['current'],
            'last_month_same_period' => $comp['previous'],
            'diff_percent'           => $comp['diffPercent'] ?? 0.0,
        ];
    }

    /**
     * 各等级用户数（实时）
     */
    public static function getUserClassDistribution(): array
    {
        $rows = (new User())->groupBy('class')
            ->selectRaw('`class`, COUNT(*) as cnt')
            ->orderBy('class')
            ->get();

        $result = [];
        foreach ($rows as $row) {
            $result[(string) $row->class] = (int) $row->cnt;
        }
        return $result;
    }

    private static function queryProductSalesRanking(?int $startTs, ?int $endTs): array
    {
        $query = (new Order())
            ->whereIn('status', self::PAID_ORDER_STATUSES)
            ->groupBy('product_id', 'product_name', 'product_type')
            ->selectRaw('product_id, product_name, product_type, COUNT(*) as order_count, SUM(price) as revenue')
            ->orderByDesc('order_count')
            ->limit(10);

        if ($startTs !== null && $endTs !== null) {
            $query->whereBetween('create_time', [$startTs, $endTs]);
        }

        return $query->get()->toArray();
    }

    /**
     * 日视图：指定某天商品销量排行（直接查 order 表）
     */
    public static function getProductSalesRankingByDate(string $date): array
    {
        $period = self::resolvePeriod('day', date('Y-m'), date('Y'), $date);

        return self::queryProductSalesRanking($period['startTs'], $period['endTs']);
    }

    /**
     * 月视图：指定月份或全部时间商品销量排行（直接查 order 表）
     * $month: 'YYYY-MM' 或 null（查全部）
     */
    public static function getProductSalesRanking(?string $month = null): array
    {
        if ($month === null) {
            return self::queryProductSalesRanking(null, null);
        }

        $period = self::resolvePeriod('month', $month, date('Y'));

        return self::queryProductSalesRanking($period['startTs'], $period['endTs']);
    }

    /**
     * 年视图：指定年份商品销量排行（直接查 order 表）
     */
    public static function getProductSalesRankingByYear(string $year): array
    {
        $period = self::resolvePeriod('year', date('Y-m'), $year);

        return self::queryProductSalesRanking($period['startTs'], $period['endTs']);
    }

    /**
     * 归一化订阅 User-Agent 与订阅格式，返回客户端名称、操作系统与识别标志（复用 ClientDetector）
     *
     * @return array{client: string, os: string, isKnown: bool}
     */
    public static function detectClientAndOs(string $ua, string $type): array
    {
        $parsed = ClientDetector::parseProxyClient($ua, $type);
        $rawClient = $parsed['client'];
        $os = $parsed['os'];
        $lowerUa = strtolower(trim($ua));

        if ($lowerUa !== '') {
            // 优先细化网关/路由器等特例，避免被通用 /Clash\// 正则吞掉
            $specificRules = [
                'openclash' => ['OpenClash', 'Router'],
                'passwall'  => ['PassWall', 'Router'],
                'egern'     => ['Egern', 'iOS'],
                'surfboard' => ['Surfboard', 'Android'],
            ];
            foreach ($specificRules as $needle => [$label, $hintOs]) {
                if (str_contains($lowerUa, $needle)) {
                    return [
                        'client'  => $label,
                        'os'      => $os !== 'Unknown' ? $os : $hintOs,
                        'isKnown' => true,
                    ];
                }
            }

            $normalizeMap = [
                'sing-box (iOS)'     => 'sing-box',
                'sing-box (macOS)'   => 'sing-box',
                'sing-box (Android)' => 'sing-box',
                'Mihomo'             => 'Mihomo / Meta',
                'Clash.Meta'         => 'Mihomo / Meta',
                'Clash'              => 'Clash (Other)',
                'NekoRay'            => 'NekoBox',
            ];

            $upperType = $type !== '' ? strtoupper($type) : '';
            if ($rawClient !== 'Unknown Client' && $rawClient !== $upperType) {
                $client = $normalizeMap[$rawClient] ?? $rawClient;
                return ['client' => $client, 'os' => $os, 'isKnown' => true];
            }
        }

        $typeMap = [
            'clash'     => 'Clash 订阅',
            'singbox'   => 'sing-box 订阅',
            'qx'        => 'Quantumult X',
            'hysteria2' => 'Hysteria2',
            'hysteria'  => 'Hysteria2',
            'hy2'       => 'Hysteria2',
            'v2ray'     => 'V2Ray',
            'v2rayjson' => 'V2Ray',
            'trojan'    => 'Trojan',
            'ss'        => 'Shadowsocks',
            'sip002'    => 'Shadowsocks',
            'sip008'    => 'Shadowsocks',
            'json'      => 'JSON 订阅',
        ];

        $lowerType = strtolower(trim($type));
        $fallbackName = $typeMap[$lowerType] ?? ($lowerType !== '' ? '其他 (' . $lowerType . ')' : '未知客户端');

        return [
            'client'  => $fallbackName,
            'os'      => $os !== 'Unknown' ? $os : ($lowerType === 'qx' ? 'iOS' : 'Unknown'),
            'isKnown' => $lowerUa === '' && isset($typeMap[$lowerType]),
        ];
    }

    /**
     * 将订阅 User-Agent 与订阅格式归一为常见客户端名称
     */
    public static function detectClientName(string $ua, string $type): string
    {
        return self::detectClientAndOs($ua, $type)['client'];
    }

    /**
     * 单次扫描统计指定时间窗口内的唯一订阅客户端与系统平台分布（按用户去重）
     *
     * @return array{clients: array<string, int>, os: array<string, int>}
     */
    public static function aggregateSubscribeClientsAndOs(int $start, int $end): array
    {
        $seenClients = [];
        $seenOs = [];
        $rows = SubscribeLog::whereBetween('request_time', [$start, $end])
            ->select(['user_id', 'type', 'request_user_agent'])
            ->distinct()
            ->cursor();

        foreach ($rows as $row) {
            $uid = (int) $row->user_id;
            $info = self::detectClientAndOs((string) $row->request_user_agent, (string) $row->type);
            $seenClients[$info['client']][$uid] = true;
            $seenOs[$info['os']][$uid] = true;
        }

        $clients = [];
        foreach ($seenClients as $client => $users) {
            $clients[$client] = count($users);
        }
        arsort($clients);

        $osCounts = [];
        foreach ($seenOs as $os => $users) {
            $osCounts[$os] = count($users);
        }
        arsort($osCounts);

        return [
            'clients' => $clients,
            'os'      => $osCounts,
        ];
    }

    /**
     * 统计指定时间窗口内的唯一订阅客户端分布（按用户去重）
     *
     * @return array<string, int>
     */
    public static function aggregateSubscribeClients(int $start, int $end): array
    {
        return self::aggregateSubscribeClientsAndOs($start, $end)['clients'];
    }

    /**
     * 营收拆解与转化质量分析（净营收去重、支付漏斗、套餐周期、注册渠道、余额健康度、优惠码、自动续费）
     */
    public static function getRevenueAnalysis(string $mode, string $month, string $year, string $date = ''): array
    {
        $period = self::resolvePeriod($mode, $month, $year, $date);
        $startTs = $period['startTs'];
        $endTs = $period['endTs'];

        $paidPlanOrders = Order::whereIn('status', self::PAID_ORDER_STATUSES)
            ->where('product_type', '!=', 'topup')
            ->whereBetween('create_time', [$startTs, $endTs])
            ->get(['user_id', 'product_id', 'product_type', 'product_name', 'product_content', 'price']);

        $gateways = self::buildGatewayBreakdown($startTs, $endTs);
        $orderTypes = self::buildOrderTypeBreakdown($startTs, $endTs);
        $invoiceMethods = self::buildInvoiceMethodBreakdown($startTs, $endTs);
        $mixAndSummary = self::buildConversionAndPurchaseMix($period['startDate'], $period['endDate'], $startTs, $endTs, $paidPlanOrders);
        $orderFunnel = self::buildOrderFunnel($startTs, $endTs);
        $planBreakdown = self::buildPlanGroupAndCycleBreakdown($paidPlanOrders);
        $regChannels = self::buildRegChannelBreakdown($period['startDate'], $period['endDate'], $mixAndSummary['periodPaidUserIds']);
        $balanceHealth = self::buildBalanceHealth($startTs, $endTs);
        $topCoupons = self::buildTopCoupons($startTs, $endTs);
        $autoRenew = self::buildAutoRenewSnapshot();

        return [
            'gateways'       => $gateways,
            'orderTypes'     => $orderTypes,
            'invoiceMethods' => $invoiceMethods,
            'purchaseMix'    => $mixAndSummary['purchaseMix'],
            'summary'        => $mixAndSummary['summary'],
            'orderFunnel'    => $orderFunnel,
            'planGroups'     => $planBreakdown['groups'],
            'planCycles'     => $planBreakdown['cycles'],
            'regChannels'    => $regChannels,
            'balanceHealth'  => $balanceHealth,
            'topCoupons'     => $topCoupons,
            'autoRenew'      => $autoRenew,
        ];
    }

    private static function buildGatewayBreakdown(int $startTs, int $endTs): array
    {
        $rows = Paylist::whereBetween('datetime', [$startTs, $endTs])
            ->groupBy('gateway')
            ->selectRaw('gateway, COUNT(*) as total_attempts, SUM(CASE WHEN status = 1 THEN 1 ELSE 0 END) as paid_cnt, COALESCE(SUM(CASE WHEN status = 1 THEN total ELSE 0 END), 0) as amount')
            ->orderByDesc('amount')
            ->get();

        $result = [];
        foreach ($rows as $row) {
            $name = trim((string) $row->gateway);
            $attempts = (int) $row->total_attempts;
            $paidCnt = (int) $row->paid_cnt;
            $result[] = [
                'gateway'     => $name !== '' ? $name : '未知渠道',
                'attempts'    => $attempts,
                'count'       => $paidCnt,
                'successRate' => $attempts > 0 ? round($paidCnt / $attempts * 100, 1) : 0.0,
                'amount'      => round((float) $row->amount, 2),
            ];
        }

        return $result;
    }

    private static function buildOrderTypeBreakdown(int $startTs, int $endTs): array
    {
        $labels = [
            'tabp'      => '时间流量包',
            'time'      => '时间套餐',
            'bandwidth' => '流量包',
            'topup'     => '余额充值',
        ];

        $rows = Order::whereIn('status', self::PAID_ORDER_STATUSES)
            ->whereBetween('create_time', [$startTs, $endTs])
            ->groupBy('product_type')
            ->selectRaw('product_type, COUNT(*) as cnt, COALESCE(SUM(price), 0) as revenue')
            ->orderByDesc('revenue')
            ->get();

        $result = [];
        foreach ($rows as $row) {
            $type = (string) $row->product_type;
            $result[] = [
                'type'    => $type,
                'label'   => $labels[$type] ?? ($type !== '' ? $type : '其他'),
                'count'   => (int) $row->cnt,
                'revenue' => round((float) $row->revenue, 2),
            ];
        }

        return $result;
    }

    private static function buildInvoiceMethodBreakdown(int $startTs, int $endTs): array
    {
        $labels = [
            'paid_gateway' => '在线网关支付',
            'paid_balance' => '账户余额支付',
            'paid_admin'   => '管理员手动入账',
        ];

        $rows = Invoice::whereIn('status', array_keys($labels))
            ->whereBetween('pay_time', [$startTs, $endTs])
            ->groupBy('status')
            ->selectRaw('status, COUNT(*) as cnt, COALESCE(SUM(price), 0) as amount')
            ->orderByDesc('amount')
            ->get();

        $result = [];
        foreach ($rows as $row) {
            $status = (string) $row->status;
            $result[] = [
                'status' => $status,
                'label'  => $labels[$status] ?? $status,
                'count'  => (int) $row->cnt,
                'amount' => round((float) $row->amount, 2),
            ];
        }

        return $result;
    }

    /**
     * @param iterable<int, object> $paidPlanOrders
     */
    private static function buildConversionAndPurchaseMix(string $startDate, string $endDate, int $startTs, int $endTs, iterable $paidPlanOrders): array
    {
        $cashIncome = (float) (Paylist::where('status', 1)
            ->whereBetween('datetime', [$startTs, $endTs])
            ->sum('total') ?? 0);
        $refundAgg = Invoice::where('status', 'refunded_balance')
            ->whereBetween('update_time', [$startTs, $endTs])
            ->selectRaw('COUNT(*) as cnt, COALESCE(SUM(price), 0) as amount')
            ->first();
        $refundAmount = round((float) ($refundAgg->amount ?? 0), 2);
        $refundCount = (int) ($refundAgg->cnt ?? 0);

        // 区分“消费性套餐订单（排除 topup 余额充值）”与“余额充值”，消除充值+消费双重计入
        $paidOrders = 0;
        $totalRevenueRaw = 0.0;
        $periodUserIdMap = [];
        foreach ($paidPlanOrders as $order) {
            $paidOrders++;
            $totalRevenueRaw += (float) $order->price;
            $periodUserIdMap[(int) $order->user_id] = true;
        }
        $periodUserIds = array_keys($periodUserIdMap);
        $paidUsers = count($periodUserIds);
        $totalRevenue = round($totalRevenueRaw, 2);

        $orderExtraAgg = Order::whereIn('status', self::PAID_ORDER_STATUSES)
            ->whereBetween('create_time', [$startTs, $endTs])
            ->selectRaw(
                "SUM(CASE WHEN product_type = 'topup' THEN 1 ELSE 0 END) as topup_cnt, "
                . "COALESCE(SUM(CASE WHEN product_type = 'topup' THEN price ELSE 0 END), 0) as topup_rev, "
                . "SUM(CASE WHEN coupon != '' THEN 1 ELSE 0 END) as coupon_cnt, "
                . "COALESCE(SUM(CASE WHEN coupon != '' THEN price ELSE 0 END), 0) as coupon_rev"
            )
            ->first();

        $topupOrders = (int) ($orderExtraAgg->topup_cnt ?? 0);
        $topupRevenue = round((float) ($orderExtraAgg->topup_rev ?? 0), 2);

        $arppu = $paidUsers > 0
            ? round($totalRevenue / $paidUsers, 2)
            : 0.0;

        $regStart = $startDate . ' 00:00:00';
        $regEnd = $endDate . ' 23:59:59';
        $newRegUsers = User::whereBetween('reg_date', [$regStart, $regEnd])->count();

        $newBuyStats = self::countFirstTimeOrders($periodUserIds, $startTs, $endTs);
        $newRegPaidUsers = self::countNewRegisteredBuyers($periodUserIds, $regStart, $regEnd);

        $newCount = $newBuyStats['count'];
        $newRevenue = $newBuyStats['revenue'];

        return [
            'periodPaidUserIds' => $periodUserIds,
            'purchaseMix'       => [
                'newCount'       => $newCount,
                'newRevenue'     => round($newRevenue, 2),
                'renewalCount'   => max(0, $paidOrders - $newCount),
                'renewalRevenue' => max(0.0, round($totalRevenue - $newRevenue, 2)),
            ],
            'summary' => [
                'cashIncome'        => round($cashIncome, 2),
                'refundAmount'      => $refundAmount,
                'refundCount'       => $refundCount,
                'netCashIncome'     => round(max(0.0, $cashIncome - $refundAmount), 2),
                'paidOrders'        => $paidOrders,
                'paidUsers'         => $paidUsers,
                'totalRevenue'      => $totalRevenue,
                'topupOrders'       => $topupOrders,
                'topupRevenue'      => $topupRevenue,
                'arppu'             => $arppu,
                'newRegUsers'       => $newRegUsers,
                'newRegPaidUsers'   => $newRegPaidUsers,
                'regConversionRate' => $newRegUsers > 0 ? round($newRegPaidUsers / $newRegUsers * 100, 1) : 0.0,
                'couponOrders'      => (int) ($orderExtraAgg->coupon_cnt ?? 0),
                'couponRevenue'     => round((float) ($orderExtraAgg->coupon_rev ?? 0), 2),
            ],
        ];
    }

    /**
     * 统计所选期内“用户历史首笔非充值已支付订单”落在期内的单数与金额
     *
     * @param array<int, int> $userIds
     *
     * @return array{count: int, revenue: float}
     */
    private static function countFirstTimeOrders(array $userIds, int $startTs, int $endTs): array
    {
        if ($userIds === []) {
            return ['count' => 0, 'revenue' => 0.0];
        }

        $firstOrderIds = [];
        foreach (array_chunk($userIds, 500) as $chunk) {
            $rows = Order::whereIn('status', self::PAID_ORDER_STATUSES)
                ->where('product_type', '!=', 'topup')
                ->whereIn('user_id', $chunk)
                ->groupBy('user_id')
                ->selectRaw('MIN(id) as first_id')
                ->get();
            foreach ($rows as $row) {
                $firstOrderIds[] = (int) $row->first_id;
            }
        }

        $count = 0;
        $revenue = 0.0;
        foreach (array_chunk($firstOrderIds, 500) as $idChunk) {
            $agg = Order::whereIn('id', $idChunk)
                ->whereBetween('create_time', [$startTs, $endTs])
                ->selectRaw('COUNT(*) as cnt, COALESCE(SUM(price), 0) as rev')
                ->first();
            $count += (int) ($agg->cnt ?? 0);
            $revenue += (float) ($agg->rev ?? 0);
        }

        return ['count' => $count, 'revenue' => $revenue];
    }

    /**
     * 下单支付漏斗（创建总单 -> 成交单 / 待支付 / 已取消）
     */
    private static function buildOrderFunnel(int $startTs, int $endTs): array
    {
        $rows = Order::whereBetween('create_time', [$startTs, $endTs])
            ->groupBy('status')
            ->selectRaw('status, COUNT(*) as cnt, COALESCE(SUM(price), 0) as amount')
            ->get();

        $created = 0;
        $paid = 0;
        $pending = 0;
        $cancelled = 0;
        $paidAmount = 0.0;

        foreach ($rows as $row) {
            $cnt = (int) $row->cnt;
            $amt = (float) $row->amount;
            $created += $cnt;
            if (in_array((string) $row->status, self::PAID_ORDER_STATUSES, true)) {
                $paid += $cnt;
                $paidAmount += $amt;
            } elseif ((string) $row->status === 'cancelled') {
                $cancelled += $cnt;
            } else {
                $pending += $cnt;
            }
        }

        return [
            'createdOrders'     => $created,
            'paidOrders'        => $paid,
            'pendingOrders'     => $pending,
            'cancelledOrders'   => $cancelled,
            'paidAmount'        => round($paidAmount, 2),
            'payConversionRate' => $created > 0 ? round($paid / $created * 100, 1) : 0.0,
        ];
    }

    /**
     * 套餐档位（plan_group）与周期（monthly/quarterly/yearly）收入拆解
     *
     * @param \Illuminate\Support\Collection<int, object> $orders
     *
     * @return array{groups: array<int, array{label: string, count: int, revenue: float}>, cycles: array<int, array{key: string, label: string, count: int, revenue: float}>}
     */
    private static function buildPlanGroupAndCycleBreakdown($orders): array
    {
        $productIds = $orders->pluck('product_id')->filter()->unique()->map(static fn ($id): int => (int) $id)->all();
        $products = $productIds === []
            ? []
            : Product::whereIn('id', $productIds)->get(['id', 'name', 'type', 'content'])->keyBy('id');

        $cycleLabels = [
            'monthly'     => '月付',
            'quarterly'   => '季付',
            'half_yearly' => '半年付',
            'yearly'      => '年付',
            'bandwidth'   => '流量加油包',
            'custom'      => '其他周期',
        ];

        $groupAgg = [];
        $cycleAgg = [];

        foreach ($orders as $order) {
            $type = (string) $order->product_type;
            $price = (float) $order->price;
            $prod = $products[(int) $order->product_id] ?? null;

            if ($prod === null) {
                $prod = new Product();
                $prod->name = (string) $order->product_name;
                $prod->type = $type;
                $prod->content = (string) $order->product_content;
            }

            if ($type === 'bandwidth') {
                $groupName = '流量包';
                $cycleKey = 'bandwidth';
            } else {
                $groupName = $prod->getPlanGroup();
                $cycleKey = $prod->getCycleKey();
            }

            if (! isset($groupAgg[$groupName])) {
                $groupAgg[$groupName] = ['label' => $groupName, 'count' => 0, 'revenue' => 0.0];
            }
            $groupAgg[$groupName]['count']++;
            $groupAgg[$groupName]['revenue'] += $price;

            if (! isset($cycleAgg[$cycleKey])) {
                $cycleAgg[$cycleKey] = [
                    'key'     => $cycleKey,
                    'label'   => $cycleLabels[$cycleKey] ?? $cycleKey,
                    'count'   => 0,
                    'revenue' => 0.0,
                ];
            }
            $cycleAgg[$cycleKey]['count']++;
            $cycleAgg[$cycleKey]['revenue'] += $price;
        }

        $groups = array_values(array_map(static function (array $g): array {
            $g['revenue'] = round($g['revenue'], 2);
            return $g;
        }, $groupAgg));
        uasort($groups, static fn (array $a, array $b): int => $b['revenue'] <=> $a['revenue']);

        $cycles = array_values(array_map(static function (array $c): array {
            $c['revenue'] = round($c['revenue'], 2);
            return $c;
        }, $cycleAgg));
        uasort($cycles, static fn (array $a, array $b): int => $b['revenue'] <=> $a['revenue']);

        return [
            'groups' => array_values($groups),
            'cycles' => array_values($cycles),
        ];
    }

    /**
     * 新注册渠道（邮箱 vs Google vs GitHub OAuth）数量与期内付费转化对比
     *
     * @param array<int, int> $periodPaidUserIds
     *
     * @return array<int, array{channel: string, registered: int, paid: int, conversionRate: float}>
     */
    private static function buildRegChannelBreakdown(string $startDate, string $endDate, array $periodPaidUserIds): array
    {
        $paidLookup = [];
        foreach ($periodPaidUserIds as $uid) {
            $paidLookup[(int) $uid] = true;
        }

        $channels = [
            'email'  => ['channel' => '邮箱注册', 'registered' => 0, 'paid' => 0],
            'google' => ['channel' => 'Google OAuth', 'registered' => 0, 'paid' => 0],
            'github' => ['channel' => 'GitHub OAuth', 'registered' => 0, 'paid' => 0],
        ];

        $rows = User::whereBetween('reg_date', [$startDate . ' 00:00:00', $endDate . ' 23:59:59'])
            ->select(['id', 'google_id', 'github_id'])
            ->cursor();

        foreach ($rows as $u) {
            $hasGoogle = trim((string) ($u->google_id ?? '')) !== '';
            $hasGithub = trim((string) ($u->github_id ?? '')) !== '';
            $key = $hasGoogle ? 'google' : ($hasGithub ? 'github' : 'email');
            $channels[$key]['registered']++;
            if (isset($paidLookup[(int) $u->id])) {
                $channels[$key]['paid']++;
            }
        }

        $result = [];
        foreach ($channels as $c) {
            $c['conversionRate'] = $c['registered'] > 0 ? round($c['paid'] / $c['registered'] * 100, 1) : 0.0;
            $result[] = $c;
        }

        return $result;
    }

    /**
     * 站内余额沉淀负债与期间资金流向汇总
     */
    private static function buildBalanceHealth(int $startTs, int $endTs): array
    {
        $totalBalance = (float) (User::sum('money') ?? 0);
        $usersWithBalance = User::where('money', '>', 0)->count();

        $inflow = 0.0;
        $outflow = 0.0;
        $topupIn = 0.0;
        $giftCardIn = 0.0;
        $referralIn = 0.0;
        $refundIn = 0.0;

        $giftCardNeedles = [
            '礼品卡', '禮品卡', 'gift card', 'ギフトカード', '기프트카드',
            'geschenkkarten', 'tarjeta regalo', 'carte-cadeau', 'cartão-presente',
            'подарочной картой', 'بطاقة هدية', 'کارت هدیه', 'kartu hadiah',
            'hediye kartı', 'thẻ quà tặng',
        ];
        $referralNeedles = [
            '返利', '邀请', '邀請', 'referral', 'invited by', 'リベート', '招待',
            '초대', '리베이트', 'empfehlungsprovision', 'einladung', 'referido',
            'invitación', 'parrainage', 'parrainé', 'indicação', 'indicado',
            'реферал', 'приглашени', 'إحالة', 'بدعوة', 'پورسانت', 'دعوت',
            'diundang', 'davet', 'giới thiệu', 'lời mời',
        ];
        $refundNeedles = [
            '退款', 'refund', '返金', '환불', 'rückerstattung', 'reembolso',
            'remboursement', 'возврат', 'استرداد', 'بازگشت', 'pengembalian',
            'iade', 'hoàn tiền',
        ];
        $topupNeedles = [
            '充值', '加值', '超额支付', '超額支付', 'top-up', 'recharge', 'overpayment',
            'チャージ', '過払い', '충전', '초과 결제', 'auflade', 'überzahlung',
            'recarga', 'excedente', 'excédentaire', 'пополнени', 'переплата',
            'شحن', 'زائدة', 'شارژ', 'اضافه‌پرداخت', 'isi saldo', 'kelebihan pembayaran',
            'yükleme', 'fazla ödeme', 'nạp tiền', 'thanh toán dư',
        ];

        $rows = UserMoneyLog::whereBetween('create_time', [$startTs, $endTs])
            ->select(['amount', 'remark'])
            ->cursor();

        foreach ($rows as $row) {
            $amt = (float) $row->amount;
            $remark = (string) $row->remark;
            if ($amt >= 0) {
                $inflow += $amt;
                if (self::remarkContainsAny($remark, $giftCardNeedles)) {
                    $giftCardIn += $amt;
                } elseif (self::remarkContainsAny($remark, $referralNeedles)) {
                    $referralIn += $amt;
                } elseif (self::remarkContainsAny($remark, $refundNeedles)) {
                    $refundIn += $amt;
                } elseif (self::remarkContainsAny($remark, $topupNeedles)) {
                    $topupIn += $amt;
                }
            } else {
                $outflow += abs($amt);
            }
        }

        return [
            'totalUserBalance' => round($totalBalance, 2),
            'usersWithBalance' => $usersWithBalance,
            'periodInflow'     => round($inflow, 2),
            'periodOutflow'    => round($outflow, 2),
            'topupIn'          => round($topupIn, 2),
            'giftCardIn'       => round($giftCardIn, 2),
            'referralIn'       => round($referralIn, 2),
            'refundIn'         => round($refundIn, 2),
        ];
    }

    /**
     * @param array<int, int> $periodUserIds
     */
    private static function countNewRegisteredBuyers(array $periodUserIds, string $regStart, string $regEnd): int
    {
        if ($periodUserIds === []) {
            return 0;
        }

        $count = 0;
        foreach (array_chunk($periodUserIds, 500) as $chunk) {
            $count += User::whereIn('id', $chunk)
                ->whereBetween('reg_date', [$regStart, $regEnd])
                ->count();
        }

        return $count;
    }

    private static function buildTopCoupons(int $startTs, int $endTs): array
    {
        return Order::whereIn('status', self::PAID_ORDER_STATUSES)
            ->whereBetween('create_time', [$startTs, $endTs])
            ->where('coupon', '!=', '')
            ->groupBy('coupon')
            ->selectRaw('coupon as code, COUNT(*) as order_count, COALESCE(SUM(price), 0) as revenue')
            ->orderByDesc('order_count')
            ->limit(8)
            ->get()
            ->toArray();
    }

    private static function buildAutoRenewSnapshot(): array
    {
        $enabledCount = Order::where('status', 'activated')
            ->where('auto_renew', 1)
            ->count();

        $failedCount = Order::where('status', 'activated')
            ->where('auto_renew', 2)
            ->count();

        $failedRows = Order::where('status', 'activated')
            ->where('auto_renew', 2)
            ->orderByDesc('update_time')
            ->limit(50)
            ->get(['id', 'user_id', 'product_name', 'price', 'update_time']);

        $users = self::loadUserMap(
            $failedRows->pluck('user_id')->all(),
            ['id', 'user_name', 'email', 'money', 'class_expire']
        );

        $failedOrders = [];
        foreach ($failedRows as $row) {
            $u = $users[(int) $row->user_id] ?? null;
            $failedOrders[] = [
                'order_id'     => (int) $row->id,
                'user_id'      => (int) $row->user_id,
                'user_name'    => (string) ($u->user_name ?? ('#' . $row->user_id)),
                'email'        => (string) ($u->email ?? ''),
                'money'        => round((float) ($u->money ?? 0), 2),
                'class_expire' => (string) ($u->class_expire ?? ''),
                'product_name' => (string) $row->product_name,
                'price'        => round((float) $row->price, 2),
            ];
        }

        return [
            'enabledCount' => $enabledCount,
            'failedCount'  => $failedCount,
            'failedOrders' => $failedOrders,
        ];
    }

    /**
     * 24小时全站高峰时段分布（原始/计费流量）、订阅客户端与OS分布、耗流Top用户、等级用流效能
     */
    public static function getTrafficAndClientStats(string $mode, string $month, string $year, string $date = ''): array
    {
        $period = self::resolvePeriod($mode, $month, $year, $date);
        $startDate = $period['startDate'];
        $endDate = $period['endDate'];

        $dailyRows = SiteDailyStat::whereBetween('date', [$startDate, $endDate])
            ->orderBy('date')
            ->get(['date', 'hourly_traffic', 'traffic', 'billed_traffic', 'client_snapshot', 'os_snapshot']);

        $hourlyBytes = array_fill(0, 24, 0);
        $hourlyBilledBytes = array_fill(0, 24, 0);
        $hourDays = array_fill(0, 24, 0);
        $hasHourlyDates = [];
        $includedDates = [];
        $clientCounts = [];
        $osCounts = [];
        $hasClientDates = [];
        $totalBilledSnapshot = 0;
        $totalRawSnapshot = 0;
        $today = date('Y-m-d');
        $currentHour = (int) date('H');

        foreach ($dailyRows as $row) {
            $hours = $row->hourly_traffic !== null ? json_decode((string) $row->hourly_traffic, true) : null;
            $rowRawTotal = (int) ($row->traffic ?? 0);
            $rowBilledTotal = (int) ($row->billed_traffic ?? 0);
            if ($rowRawTotal > 0 || $rowBilledTotal > 0) {
                $totalRawSnapshot += $rowRawTotal;
                $totalBilledSnapshot += $rowBilledTotal > 0 ? $rowBilledTotal : $rowRawTotal;
            }

            if (is_array($hours) && count($hours) === 24) {
                $hasHourlyDates[$row->date] = true;
                $includedDates[$row->date] = true;
                $maxH = $row->date === $today ? $currentHour : 23;
                $scaleRatio = ($rowRawTotal > 0 && $rowBilledTotal > 0) ? ($rowBilledTotal / $rowRawTotal) : 1.0;
                for ($h = 0; $h < 24; $h++) {
                    $rb = (int) ($hours[$h] ?? 0);
                    $hourlyBytes[$h] += $rb;
                    $hourlyBilledBytes[$h] += (int) round($rb * $scaleRatio);
                    if ($h <= $maxH) {
                        $hourDays[$h]++;
                    }
                }
            }

            $clients = $row->client_snapshot !== null ? json_decode((string) $row->client_snapshot, true) : null;
            if (is_array($clients)) {
                $hasClientDates[$row->date] = true;
                foreach ($clients as $name => $cnt) {
                    $clientCounts[$name] = ($clientCounts[$name] ?? 0) + (int) $cnt;
                }
            }

            $osMap = $row->os_snapshot !== null ? json_decode((string) $row->os_snapshot, true) : null;
            if (is_array($osMap)) {
                foreach ($osMap as $osName => $cnt) {
                    $osCounts[$osName] = ($osCounts[$osName] ?? 0) + (int) $cnt;
                }
            }
        }

        // 单次扫描保留期内 HourlyUsage，同时补全未归档日期的分时流量并汇总用户用流排行/等级效能
        $retainedUsage = self::scanRetainedHourlyUsage(
            $startDate,
            $endDate,
            $hasHourlyDates,
            $hourlyBytes,
            $hourlyBilledBytes,
            $hourDays,
            $includedDates
        );
        $usedHourlyFallback = $retainedUsage['usedFallback'];
        $subInsights = self::collectSubscribeClientInsights($startDate, $endDate, $hasClientDates, $clientCounts, $osCounts);

        $hourlyGb = array_map(static fn (int $b): float => round($b / (1024 ** 3), 2), $hourlyBytes);
        $hourlyAvgBytes = [];
        $hourlyAvgBilledBytes = [];
        $hourlyAvgGb = [];
        for ($h = 0; $h < 24; $h++) {
            $avgB = $hourDays[$h] > 0 ? (int) round($hourlyBytes[$h] / $hourDays[$h]) : 0;
            $avgBilledB = $hourDays[$h] > 0 ? (int) round($hourlyBilledBytes[$h] / $hourDays[$h]) : 0;
            $hourlyAvgBytes[] = $avgB;
            $hourlyAvgBilledBytes[] = $avgBilledB;
            $hourlyAvgGb[] = round($avgB / (1024 ** 3), 2);
        }

        $peakHour = 0;
        $peakAvgBytes = 0;
        $peakAvgGb = 0.0;
        $peakTotalHour = 0;
        $peakBytes = 0;
        $peakGb = 0.0;
        for ($h = 0; $h < 24; $h++) {
            if ($hourlyAvgBytes[$h] > $peakAvgBytes) {
                $peakAvgBytes = $hourlyAvgBytes[$h];
                $peakAvgGb = $hourlyAvgGb[$h];
                $peakHour = $h;
            }
            if ($hourlyBytes[$h] > $peakBytes) {
                $peakBytes = $hourlyBytes[$h];
                $peakGb = $hourlyGb[$h];
                $peakTotalHour = $h;
            }
        }

        $totalBytes = (int) array_sum($hourlyBytes);
        $totalBilledBytes = (int) array_sum($hourlyBilledBytes);
        if ($totalBilledBytes === 0 && $totalBilledSnapshot > 0) {
            $totalBilledBytes = $totalBilledSnapshot;
        }
        $avgDailyTotalBytes = (int) array_sum($hourlyAvgBytes);
        $avgRate = $totalBytes > 0 ? round($totalBilledBytes / $totalBytes, 2) : 1.0;

        $userAndClassUsage = self::buildTopUsersAndClassEfficiency(
            $retainedUsage['userTraffic'],
            $period['startTs'],
            $period['endTs']
        );

        return [
            'hourlyAvgGb'             => $hourlyAvgGb,
            'hourlyAvgBytes'          => $hourlyAvgBytes,
            'hourlyAvgBilledBytes'    => $hourlyAvgBilledBytes,
            'hourlyGb'                => $hourlyGb,
            'hourlyBytes'             => $hourlyBytes,
            'hourlyBilledBytes'       => $hourlyBilledBytes,
            'daysCount'               => count($includedDates),
            'avgDailyTotalGb'         => round($avgDailyTotalBytes / (1024 ** 3), 2),
            'avgDailyTotalBytes'      => $avgDailyTotalBytes,
            'totalGb'                 => round($totalBytes / (1024 ** 3), 2),
            'totalBytes'              => $totalBytes,
            'totalBilledBytes'        => $totalBilledBytes,
            'avgTrafficRate'          => $avgRate,
            'peakHour'                => $peakHour,
            'peakAvgGb'               => $peakAvgGb,
            'peakAvgBytes'            => $peakAvgBytes,
            'peakTotalHour'           => $peakTotalHour,
            'peakGb'                  => $peakGb,
            'peakBytes'               => $peakBytes,
            'hasFallback'             => $usedHourlyFallback || $subInsights['usedFallback'],
            'clients'                 => self::formatClientTopList($clientCounts, 8),
            'clientsPeriod'           => self::formatClientTopList($subInsights['periodClients'], 8),
            'osDaily'                 => self::formatClientTopList($osCounts, 8, '其他系统'),
            'osPeriod'                => self::formatClientTopList($subInsights['periodOs'], 8, '其他系统'),
            'unknownUas'              => $subInsights['unknownUas'],
            'subRetainedDays'         => $subInsights['retainedDays'],
            'subWindowTruncated'      => $subInsights['truncated'],
            'topTrafficUsers'         => $userAndClassUsage['topUsers'],
            'classTrafficEfficiency'  => $userAndClassUsage['classEfficiency'],
            'trafficWindowStart'      => $retainedUsage['windowStart'],
            'trafficWindowEnd'        => $retainedUsage['windowEnd'],
            'trafficWindowTruncated'  => $retainedUsage['truncated'],
        ];
    }

    /**
     * 单次分块扫描保留期内 HourlyUsage：补全未入库日期的 24 小时分布并聚合每用户原始/计费用量
     *
     * @param array<string, bool> $skipDates
     * @param array<int, int>     $hourlyBytes
     * @param array<int, int>     $hourlyBilledBytes
     * @param array<int, int>     $hourDays
     * @param array<string, bool> $includedDates
     *
     * @return array{usedFallback: bool, userTraffic: array<int, array{raw: int, billed: int}>, windowStart: string, windowEnd: string, truncated: bool}
     */
    private static function scanRetainedHourlyUsage(
        string $startDate,
        string $endDate,
        array $skipDates,
        array &$hourlyBytes,
        array &$hourlyBilledBytes,
        array &$hourDays,
        array &$includedDates
    ): array {
        $retentionDays = max(1, (int) Config::obtain('traffic_log_retention_days'));
        $minRetained = date('Y-m-d', strtotime("-{$retentionDays} days"));
        $today = date('Y-m-d');
        $windowStart = max($startDate, $minRetained);
        $windowEnd = min($endDate, $today);
        $truncated = $startDate < $minRetained;

        $fallbackDates = [];
        $userTraffic = [];

        if ($windowStart <= $windowEnd) {
            HourlyUsage::whereBetween('date', [$windowStart, $windowEnd])
                ->chunkById(500, static function ($records) use ($skipDates, &$hourlyBytes, &$hourlyBilledBytes, &$fallbackDates, &$userTraffic): void {
                    foreach ($records as $record) {
                        $hours = json_decode((string) $record->usage, true);
                        if (! is_array($hours)) {
                            continue;
                        }
                        $billedHours = $record->billed_usage !== null
                            ? json_decode((string) $record->billed_usage, true)
                            : null;
                        $hasBilled = is_array($billedHours) && count($billedHours) === 24;
                        $needFallback = ! isset($skipDates[$record->date]);
                        if ($needFallback) {
                            $fallbackDates[$record->date] = true;
                        }

                        $uid = (int) $record->user_id;
                        $rawSum = 0;
                        $billedSum = 0;
                        for ($h = 0; $h < 24; $h++) {
                            $rb = (int) ($hours[$h] ?? 0);
                            $bb = $hasBilled ? (int) ($billedHours[$h] ?? 0) : $rb;
                            $rawSum += $rb;
                            $billedSum += $bb;
                            if ($needFallback) {
                                $hourlyBytes[$h] += $rb;
                                $hourlyBilledBytes[$h] += $bb;
                            }
                        }

                        if (! isset($userTraffic[$uid])) {
                            $userTraffic[$uid] = ['raw' => 0, 'billed' => 0];
                        }
                        $userTraffic[$uid]['raw'] += $rawSum;
                        $userTraffic[$uid]['billed'] += $billedSum;
                    }
                });
        }

        $currentHour = (int) date('H');
        foreach ($fallbackDates as $dateStr => $_present) {
            $includedDates[$dateStr] = true;
            $maxH = $dateStr === $today ? $currentHour : 23;
            for ($h = 0; $h <= $maxH; $h++) {
                $hourDays[$h]++;
            }
        }

        return [
            'usedFallback' => $fallbackDates !== [],
            'userTraffic'  => $userTraffic,
            'windowStart'  => $windowStart,
            'windowEnd'    => $windowEnd,
            'truncated'    => $truncated,
        ];
    }

    /**
     * 一次扫描保留期内的 SubscribeLog：补充未入库日期的按日快照，并统计期间整段去重客户端/OS 及未知 UA Top 10
     *
     * @param array<string, bool> $skipDates
     * @param array<string, int>  $clientCounts
     * @param array<string, int>  $osCounts
     *
     * @return array{usedFallback: bool, periodClients: array<string, int>, periodOs: array<string, int>, unknownUas: array<int, array{ua: string, type: string, users: int, requests: int}>, retainedDays: int, truncated: bool}
     */
    private static function collectSubscribeClientInsights(
        string $startDate,
        string $endDate,
        array $skipDates,
        array &$clientCounts,
        array &$osCounts
    ): array {
        $retentionDays = max(1, (int) Config::obtain('subscribe_log_retention_days'));
        $minRetained = date('Y-m-d', strtotime("-{$retentionDays} days"));
        $today = date('Y-m-d');
        $windowStart = max($startDate, $minRetained);
        $windowEnd = min($endDate, $today);
        $truncated = $startDate < $minRetained;

        if ($windowStart > $windowEnd) {
            return [
                'usedFallback'  => false,
                'periodClients' => [],
                'periodOs'      => [],
                'unknownUas'    => [],
                'retainedDays'  => $retentionDays,
                'truncated'     => $truncated,
            ];
        }

        $dailySeenClient = [];
        $dailySeenOs = [];
        $periodClientUsers = [];
        $periodOsUsers = [];
        $unknownMap = [];
        $usedFallback = false;

        $rows = SubscribeLog::whereBetween('request_time', [
            strtotime($windowStart . ' 00:00:00'),
            strtotime($windowEnd . ' 23:59:59'),
        ])->select(['user_id', 'type', 'request_user_agent', 'request_time'])->cursor();

        foreach ($rows as $row) {
            $uid = (int) $row->user_id;
            $rawUa = trim((string) $row->request_user_agent);
            $type = (string) $row->type;
            $rowDate = date('Y-m-d', (int) $row->request_time);
            $info = self::detectClientAndOs($rawUa, $type);

            $periodClientUsers[$info['client']][$uid] = true;
            $periodOsUsers[$info['os']][$uid] = true;

            if (! isset($skipDates[$rowDate])) {
                $cKey = $rowDate . ':' . $info['client'] . ':' . $uid;
                if (! isset($dailySeenClient[$cKey])) {
                    $dailySeenClient[$cKey] = true;
                    $clientCounts[$info['client']] = ($clientCounts[$info['client']] ?? 0) + 1;
                    $usedFallback = true;
                }
                $oKey = $rowDate . ':' . $info['os'] . ':' . $uid;
                if (! isset($dailySeenOs[$oKey])) {
                    $dailySeenOs[$oKey] = true;
                    $osCounts[$info['os']] = ($osCounts[$info['os']] ?? 0) + 1;
                }
            }

            if (! $info['isKnown'] && $rawUa !== '') {
                $uaKey = $rawUa . '|' . $type;
                if (! isset($unknownMap[$uaKey])) {
                    $unknownMap[$uaKey] = ['ua' => $rawUa, 'type' => $type, 'users' => [], 'requests' => 0];
                }
                $unknownMap[$uaKey]['users'][$uid] = true;
                $unknownMap[$uaKey]['requests']++;
            }
        }

        $periodClients = [];
        foreach ($periodClientUsers as $name => $uMap) {
            $periodClients[$name] = count($uMap);
        }
        arsort($periodClients);

        $periodOs = [];
        foreach ($periodOsUsers as $name => $uMap) {
            $periodOs[$name] = count($uMap);
        }
        arsort($periodOs);

        $unknownUas = [];
        foreach ($unknownMap as $uItem) {
            $unknownUas[] = [
                'ua'       => $uItem['ua'],
                'type'     => $uItem['type'],
                'users'    => count($uItem['users']),
                'requests' => $uItem['requests'],
            ];
        }
        uasort($unknownUas, static fn (array $a, array $b): int => $b['users'] <=> $a['users'] ?: $b['requests'] <=> $a['requests']);

        return [
            'usedFallback'  => $usedFallback,
            'periodClients' => $periodClients,
            'periodOs'      => $periodOs,
            'unknownUas'    => array_slice(array_values($unknownUas), 0, 10),
            'retainedDays'  => $retentionDays,
            'truncated'     => $truncated,
        ];
    }

    /**
     * 基于单次扫描汇总的用户流量，构建 Top 20 耗流用户 & 各等级人均用流/单价效率
     *
     * @param array<int, array{raw: int, billed: int}> $userTraffic
     *
     * @return array{topUsers: array<int, array<string, mixed>>, classEfficiency: array<int, array<string, mixed>>}
     */
    private static function buildTopUsersAndClassEfficiency(array $userTraffic, int $startTs, int $endTs): array
    {
        // 1) Top 20 耗流用户
        uasort($userTraffic, static fn (array $a, array $b): int => $b['billed'] <=> $a['billed'] ?: $b['raw'] <=> $a['raw']);
        $topSlice = array_slice($userTraffic, 0, 20, true);
        $topUserMap = self::loadUserMap(
            array_keys($topSlice),
            ['id', 'user_name', 'email', 'class', 'u', 'd', 'transfer_enable']
        );

        $topUsers = [];
        foreach ($topSlice as $uid => $bytes) {
            $u = $topUserMap[$uid] ?? null;
            $usedTotal = $u !== null ? ((int) $u->u + (int) $u->d) : 0;
            $enableTotal = $u !== null ? (int) $u->transfer_enable : 0;
            $topUsers[] = [
                'user_id'       => $uid,
                'user_name'     => (string) ($u->user_name ?? ('用户 #' . $uid)),
                'email'         => (string) ($u->email ?? ''),
                'class'         => (int) ($u->class ?? 0),
                'raw_bytes'     => $bytes['raw'],
                'billed_bytes'  => $bytes['billed'],
                'usage_percent' => $enableTotal > 0 ? round(min(999.9, $usedTotal / $enableTotal * 100), 1) : null,
            ];
        }

        // 2) 按用户等级汇总期间用流 + 当期订单营收，评估每 GB 营收单价
        $classTotalUsers = [];
        foreach (User::groupBy('class')->selectRaw('`class`, COUNT(*) as cnt')->get() as $row) {
            $classTotalUsers[(string) $row->class] = (int) $row->cnt;
        }

        $allUserClasses = [];
        if ($userTraffic !== []) {
            foreach (array_chunk(array_keys($userTraffic), 500) as $chunk) {
                foreach (User::whereIn('id', $chunk)->get(['id', 'class']) as $uRow) {
                    $allUserClasses[(int) $uRow->id] = (string) $uRow->class;
                }
            }
        }

        $classAgg = [];
        foreach ($userTraffic as $uid => $bytes) {
            $cls = $allUserClasses[$uid] ?? '0';
            if (! isset($classAgg[$cls])) {
                $classAgg[$cls] = ['raw' => 0, 'billed' => 0, 'active_users' => 0, 'revenue' => 0.0, 'orders' => 0];
            }
            $classAgg[$cls]['raw'] += $bytes['raw'];
            $classAgg[$cls]['billed'] += $bytes['billed'];
            if ($bytes['raw'] > 0 || $bytes['billed'] > 0) {
                $classAgg[$cls]['active_users']++;
            }
        }

        $paidOrders = Order::whereIn('status', self::PAID_ORDER_STATUSES)
            ->where('product_type', '!=', 'topup')
            ->whereBetween('create_time', [$startTs, $endTs])
            ->get(['product_content', 'price']);
        foreach ($paidOrders as $o) {
            $cls = (string) Product::getTierFromContent((string) $o->product_content);
            if (! isset($classAgg[$cls])) {
                $classAgg[$cls] = ['raw' => 0, 'billed' => 0, 'active_users' => 0, 'revenue' => 0.0, 'orders' => 0];
            }
            $classAgg[$cls]['revenue'] += (float) $o->price;
            $classAgg[$cls]['orders']++;
        }

        $classEfficiency = [];
        ksort($classAgg, SORT_NUMERIC);
        foreach ($classAgg as $cls => $d) {
            $activeCnt = $d['active_users'];
            $rawGb = $d['raw'] / (1024 ** 3);
            $billedGb = $d['billed'] / (1024 ** 3);
            $rev = round($d['revenue'], 2);
            $classEfficiency[] = [
                'class'             => (string) $cls,
                'total_users'       => $classTotalUsers[$cls] ?? 0,
                'active_users'      => $activeCnt,
                'raw_bytes'         => $d['raw'],
                'billed_bytes'      => $d['billed'],
                'avg_raw_gb'        => $activeCnt > 0 ? round($rawGb / $activeCnt, 2) : 0.0,
                'avg_billed_gb'     => $activeCnt > 0 ? round($billedGb / $activeCnt, 2) : 0.0,
                'revenue'           => $rev,
                'orders'            => $d['orders'],
                'revenue_per_gb'    => $rawGb > 0.01 ? round($rev / $rawGb, 2) : null,
            ];
        }

        return [
            'topUsers'        => $topUsers,
            'classEfficiency' => $classEfficiency,
        ];
    }

    /**
     * @param array<string, int> $clientCounts
     *
     * @return array<int, array{name: string, count: int}>
     */
    private static function formatClientTopList(array $clientCounts, int $limit, string $otherLabel = '其他客户端'): array
    {
        arsort($clientCounts);
        $list = [];
        $otherSum = 0;
        $idx = 0;

        foreach ($clientCounts as $name => $count) {
            if ($idx < $limit) {
                $list[] = ['name' => (string) $name, 'count' => (int) $count];
            } else {
                $otherSum += (int) $count;
            }
            $idx++;
        }

        if ($otherSum > 0) {
            $list[] = ['name' => $otherLabel, 'count' => $otherSum];
        }

        return $list;
    }

    /**
     * 当前周期节点负载排行 + 用户留存/流失预警 + 高意向召回 + 礼品卡 + Cohort + 邀请返利排行
     */
    public static function getNodeAndRetentionStats(string $mode, string $month, string $year, string $date = ''): array
    {
        $period = self::resolvePeriod($mode, $month, $year, $date);

        return [
            'nodeStats' => self::buildCurrentNodeLoad(),
            'retention' => self::buildRetentionAlerts(),
            'giftCards' => self::buildGiftCardStats($period['startTs'], $period['endTs']),
            'rollover'  => self::buildTrafficRolloverStats($period['startTs'], $period['endTs']),
            'exchange'  => self::buildTrafficExchangeStats($period['startTs'], $period['endTs']),
            'ipv6Stats' => self::buildIPv6AllocationStats($period['startTs'], $period['endTs']),
            'cohorts'   => self::buildCohortRetention(6),
            'referrals' => self::buildReferralRanking($period['startTs'], $period['endTs']),
        ];
    }

    private static function buildCurrentNodeLoad(): array
    {
        $gfwDetectEnabled = (bool) Config::obtain('enable_detect_gfw');
        $nodes = (new Node())->where('type', 1)->orderByDesc('node_bandwidth')->get();
        $hiddenCount = (new Node())->where('type', 0)->count();

        $list = [];
        $protocolAgg = [];
        $groupAgg = [];
        $onlineNodes = 0;
        $offlineNodes = 0;
        $blockedNodes = 0;
        $ipv6EnabledNodes = 0;
        $ipv6HealthyNodes = 0;
        $ipv6FallbackNodes = 0;
        $totalUsedBytes = 0;
        $totalOnlineUsers = 0;
        $idleNodesCount = 0;
        $nearLimitCount = 0;

        foreach ($nodes as $node) {
            $bw = (int) $node->node_bandwidth;
            $limit = (int) $node->node_bandwidth_limit;
            $online = (int) $node->online_user;
            $status = $node->getNodeOnlineStatus();
            $protocol = $node->sort();
            $group = (int) ($node->node_group ?? 0);
            $gfwBlock = $gfwDetectEnabled && (int) ($node->gfw_block ?? 0) === 1;
            $ipv6Enabled = trim((string) ($node->user_ipv6_prefix ?? '')) !== '';
            $ipv6Status = $ipv6Enabled ? (int) ($node->user_ipv6_status ?? UserIPv6::STATUS_UNKNOWN) : UserIPv6::STATUS_UNKNOWN;
            $usagePercent = $limit > 0 ? round($bw / $limit * 100, 1) : null;

            if ($status === 1) {
                $onlineNodes++;
            } elseif ($status === -1) {
                $offlineNodes++;
            }
            if ($gfwBlock) {
                $blockedNodes++;
            }
            if ($ipv6Enabled) {
                $ipv6EnabledNodes++;
                if ($ipv6Status === UserIPv6::STATUS_OK) {
                    $ipv6HealthyNodes++;
                } elseif ($ipv6Status === UserIPv6::STATUS_FALLBACK) {
                    $ipv6FallbackNodes++;
                }
            }
            if ($bw === 0 && $online === 0) {
                $idleNodesCount++;
            }
            if ($usagePercent !== null && $usagePercent >= 80.0) {
                $nearLimitCount++;
            }

            $totalUsedBytes += $bw;
            $totalOnlineUsers += $online;

            $list[] = [
                'id'               => (int) $node->id,
                'name'             => (string) $node->name,
                'protocol'         => $protocol,
                'node_class'       => (int) $node->node_class,
                'node_group'       => $group,
                'traffic_rate'     => (float) $node->traffic_rate,
                'online_user'      => $online,
                'used_gb'          => round($bw / (1024 ** 3), 2),
                'limit_gb'         => $limit > 0 ? round($limit / (1024 ** 3), 2) : 0.0,
                'usage_percent'    => $usagePercent,
                'online_status'    => $status,
                'gfw_block'        => $gfwBlock,
                'ipv6_enabled'     => $ipv6Enabled,
                'user_ipv6_status' => $ipv6Status,
                'backend_version'  => (string) ($node->backend_version ?? ''),
                'remark'           => (string) ($node->remark ?? ''),
            ];

            if (! isset($protocolAgg[$protocol])) {
                $protocolAgg[$protocol] = ['protocol' => $protocol, 'nodes' => 0, 'used_bytes' => 0, 'online_users' => 0];
            }
            $protocolAgg[$protocol]['nodes']++;
            $protocolAgg[$protocol]['used_bytes'] += $bw;
            $protocolAgg[$protocol]['online_users'] += $online;

            if (! isset($groupAgg[$group])) {
                $groupAgg[$group] = [
                    'group'             => $group,
                    'nodes'             => 0,
                    'onlineNodes'       => 0,
                    'offlineNodes'      => 0,
                    'blockedNodes'      => 0,
                    'ipv6FallbackNodes' => 0,
                    'onlineUsers'       => 0,
                    'usedBytes'         => 0,
                ];
            }
            $groupAgg[$group]['nodes']++;
            if ($status === 1) {
                $groupAgg[$group]['onlineNodes']++;
            } elseif ($status === -1) {
                $groupAgg[$group]['offlineNodes']++;
            }
            if ($gfwBlock) {
                $groupAgg[$group]['blockedNodes']++;
            }
            if ($ipv6Enabled && $ipv6Status === UserIPv6::STATUS_FALLBACK) {
                $groupAgg[$group]['ipv6FallbackNodes']++;
            }
            $groupAgg[$group]['onlineUsers'] += $online;
            $groupAgg[$group]['usedBytes'] += $bw;
        }

        $protocols = [];
        foreach ($protocolAgg as $p) {
            $protocols[] = [
                'protocol'     => $p['protocol'],
                'nodes'        => $p['nodes'],
                'used_gb'      => round($p['used_bytes'] / (1024 ** 3), 2),
                'online_users' => $p['online_users'],
            ];
        }
        uasort($protocols, static fn (array $a, array $b): int => $b['used_gb'] <=> $a['used_gb']);

        ksort($groupAgg, SORT_NUMERIC);
        $nodeGroups = [];
        foreach ($groupAgg as $g) {
            $nodeGroups[] = [
                'group'             => $g['group'],
                'nodes'             => $g['nodes'],
                'onlineNodes'       => $g['onlineNodes'],
                'offlineNodes'      => $g['offlineNodes'],
                'blockedNodes'      => $g['blockedNodes'],
                'ipv6FallbackNodes' => $g['ipv6FallbackNodes'],
                'onlineUsers'       => $g['onlineUsers'],
                'used_gb'           => round($g['usedBytes'] / (1024 ** 3), 2),
            ];
        }

        return [
            'summary' => [
                'totalNodes'        => count($list),
                'hiddenNodes'       => $hiddenCount,
                'onlineNodes'       => $onlineNodes,
                'offlineNodes'      => $offlineNodes,
                'gfwDetectEnabled'  => $gfwDetectEnabled,
                'blockedNodes'      => $blockedNodes,
                'ipv6EnabledNodes'  => $ipv6EnabledNodes,
                'ipv6HealthyNodes'  => $ipv6HealthyNodes,
                'ipv6FallbackNodes' => $ipv6FallbackNodes,
                'totalUsedGb'       => round($totalUsedBytes / (1024 ** 3), 2),
                'totalOnlineUsers'  => $totalOnlineUsers,
                'idleNodesCount'    => $idleNodesCount,
                'nearLimitCount'    => $nearLimitCount,
            ],
            'nodes'      => $list,
            'protocols'  => array_values($protocols),
            'nodeGroups' => $nodeGroups,
        ];
    }

    private static function buildRetentionAlerts(): array
    {
        $now = time();
        $nowStr = date('Y-m-d H:i:s', $now);
        $in7DaysStr = date('Y-m-d H:i:s', $now + 7 * 86400);

        $expiringRows = User::where('class', '>', 0)
            ->whereBetween('class_expire', [$nowStr, $in7DaysStr])
            ->orderBy('class_expire')
            ->get(['id', 'user_name', 'email', 'class', 'class_expire', 'last_use_time']);

        $expiringIds = $expiringRows->pluck('id')->map(static fn ($id): int => (int) $id)->all();
        $autoRenewMap = [];
        foreach (array_chunk($expiringIds, 500) as $chunk) {
            $uids = Order::whereIn('user_id', $chunk)
                ->where('status', 'activated')
                ->where('auto_renew', 1)
                ->pluck('user_id')
                ->all();
            foreach ($uids as $uid) {
                $autoRenewMap[(int) $uid] = true;
            }
        }

        $expiringNoAutoRenewList = [];
        $expiringNoAutoRenewCount = 0;
        foreach ($expiringRows as $u) {
            if (isset($autoRenewMap[(int) $u->id])) {
                continue;
            }
            $expiringNoAutoRenewCount++;
            if (count($expiringNoAutoRenewList) < 50) {
                $expiringNoAutoRenewList[] = [
                    'id'            => (int) $u->id,
                    'user_name'     => (string) $u->user_name,
                    'email'         => (string) $u->email,
                    'class'         => (int) $u->class,
                    'class_expire'  => (string) $u->class_expire,
                    'last_use_days' => (int) $u->last_use_time > 0
                        ? (int) (($now - (int) $u->last_use_time) / 86400)
                        : null,
                ];
            }
        }

        $silentCutoff = $now - 7 * 86400;
        $silentPaidCount = User::where('class', '>', 0)
            ->where('class_expire', '>', $nowStr)
            ->where(static function ($q) use ($silentCutoff): void {
                $q->where('last_use_time', '<', $silentCutoff)
                    ->orWhere('last_use_time', 0);
            })
            ->count();

        // 已付费（等级有效）但从未连接使用（last_use_time = 0）的新购/迷路用户
        $neverUsedQuery = User::where('class', '>', 0)
            ->where('class_expire', '>', $nowStr)
            ->where('last_use_time', 0);
        $paidNeverUsedCount = (clone $neverUsedQuery)->count();
        $neverUsedRows = $neverUsedQuery->orderByDesc('id')
            ->limit(20)
            ->get(['id', 'user_name', 'email', 'class', 'class_expire', 'reg_date']);
        $paidNeverUsedUsers = [];
        foreach ($neverUsedRows as $u) {
            $paidNeverUsedUsers[] = [
                'id'           => (int) $u->id,
                'user_name'    => (string) $u->user_name,
                'email'        => (string) $u->email,
                'class'        => (int) $u->class,
                'class_expire' => (string) $u->class_expire,
                'reg_date'     => (string) $u->reg_date,
            ];
        }

        // 高意向召回：直接在 SQL 层过滤已过期 / 免费等级（class = 0 或 class_expire <= now），避免活跃 VIP 占满前 N 名
        $subRecentCutoff = $now - 7 * 86400;
        $expiredSubBaseQuery = SubscribeLog::query()
            ->join('user', 'user.id', '=', 'subscribe_log.user_id')
            ->where('subscribe_log.request_time', '>=', $subRecentCutoff)
            ->where(static function ($q) use ($nowStr): void {
                $q->where('user.class', 0)
                    ->orWhere('user.class_expire', '<=', $nowStr);
            });
        $expiredSubCount = (int) (clone $expiredSubBaseQuery)
            ->distinct()
            ->count('user.id');
        $subRows = $expiredSubBaseQuery
            ->groupBy('user.id', 'user.user_name', 'user.email', 'user.class', 'user.class_expire')
            ->selectRaw(
                'user.id, user.user_name, user.email, user.class, user.class_expire, '
                . 'COUNT(*) as req_count, MAX(subscribe_log.request_time) as last_req'
            )
            ->orderByDesc('req_count')
            ->limit(20)
            ->get();

        $expiredSubUsers = [];
        foreach ($subRows as $row) {
            $expiredSubUsers[] = [
                'id'           => (int) $row->id,
                'user_name'    => (string) $row->user_name,
                'email'        => (string) $row->email,
                'class'        => (int) $row->class,
                'class_expire' => (string) $row->class_expire,
                'req_count'    => (int) $row->req_count,
                'last_sub_str' => date('Y-m-d H:i', (int) $row->last_req),
            ];
        }

        return [
            'expiring7DaysCount'       => $expiringRows->count(),
            'expiringNoAutoRenewCount' => $expiringNoAutoRenewCount,
            'silentPaidCount'          => $silentPaidCount,
            'expiringUsers'            => $expiringNoAutoRenewList,
            'paidNeverUsedCount'       => $paidNeverUsedCount,
            'paidNeverUsedUsers'       => $paidNeverUsedUsers,
            'expiredSubCount'          => $expiredSubCount,
            'expiredSubUsers'          => $expiredSubUsers,
        ];
    }

    /**
     * 期间礼品卡核销与未核销余量统计
     */
    private static function buildGiftCardStats(int $startTs, int $endTs): array
    {
        $usedAgg = GiftCard::where('status', 1)
            ->whereBetween('use_time', [$startTs, $endTs])
            ->selectRaw('COUNT(*) as cnt, COALESCE(SUM(balance), 0) as total, COUNT(DISTINCT use_user) as users')
            ->first();

        $unusedAgg = GiftCard::where('status', 0)
            ->selectRaw('COUNT(*) as cnt, COALESCE(SUM(balance), 0) as total')
            ->first();

        return [
            'usedCount'    => (int) ($usedAgg->cnt ?? 0),
            'usedAmount'   => round((float) ($usedAgg->total ?? 0), 2),
            'uniqueUsers'  => (int) ($usedAgg->users ?? 0),
            'unusedCount'  => (int) ($unusedAgg->cnt ?? 0),
            'unusedAmount' => round((float) ($unusedAgg->total ?? 0), 2),
        ];
    }

    /**
     * 套餐流量结转期间汇总与当前结转池规模
     *
     * @return array{periodCount: int, periodUsers: int, periodRolloverBytes: int, activeRolloverUsers: int, activeRolloverBytes: int, pendingUsers: int, pendingBytes: int}
     */
    private static function buildTrafficRolloverStats(int $startTs, int $endTs): array
    {
        $logAgg = UserTrafficRolloverLog::whereBetween('created_at', [$startTs, $endTs])
            ->selectRaw('COUNT(*) as cnt, COUNT(DISTINCT user_id) as users, COALESCE(SUM(rollover_bytes), 0) as total_bytes')
            ->first();

        $activeAgg = User::where('rollover_traffic', '>', 0)
            ->selectRaw('COUNT(*) as users, COALESCE(SUM(rollover_traffic), 0) as total_bytes')
            ->first();

        $now = time();
        $pendingAgg = User::where('pending_rollover_traffic', '>', 0)
            ->where(static function ($q) use ($now): void {
                $q->where('pending_rollover_expire_at', 0)
                    ->orWhere('pending_rollover_expire_at', '>', $now);
            })
            ->selectRaw('COUNT(*) as users, COALESCE(SUM(pending_rollover_traffic), 0) as total_bytes')
            ->first();

        return [
            'periodCount'         => (int) ($logAgg->cnt ?? 0),
            'periodUsers'         => (int) ($logAgg->users ?? 0),
            'periodRolloverBytes' => (int) ($logAgg->total_bytes ?? 0),
            'activeRolloverUsers' => (int) ($activeAgg->users ?? 0),
            'activeRolloverBytes' => (int) ($activeAgg->total_bytes ?? 0),
            'pendingUsers'        => (int) ($pendingAgg->users ?? 0),
            'pendingBytes'        => (int) ($pendingAgg->total_bytes ?? 0),
        ];
    }

    /**
     * 流量兑换等级期间汇总与按目标等级分布
     *
     * @return array{periodCount: int, periodUsers: int, periodCostBytes: int, periodDays: int, byClass: array<int, array{class: int, count: int, cost_bytes: int, days: int}>}
     */
    private static function buildTrafficExchangeStats(int $startTs, int $endTs): array
    {
        $summaryAgg = UserTrafficExchangeLog::whereBetween('created_at', [$startTs, $endTs])
            ->selectRaw('COUNT(*) as cnt, COUNT(DISTINCT user_id) as users, COALESCE(SUM(cost_bytes), 0) as cost_bytes, COALESCE(SUM(days), 0) as days')
            ->first();

        $rows = UserTrafficExchangeLog::whereBetween('created_at', [$startTs, $endTs])
            ->groupBy('target_class')
            ->selectRaw('target_class, COUNT(*) as cnt, COALESCE(SUM(cost_bytes), 0) as cost_bytes, COALESCE(SUM(days), 0) as days')
            ->orderBy('target_class')
            ->get();

        $byClass = [];
        foreach ($rows as $row) {
            $byClass[] = [
                'class'      => (int) $row->target_class,
                'count'      => (int) $row->cnt,
                'cost_bytes' => (int) $row->cost_bytes,
                'days'       => (int) $row->days,
            ];
        }

        return [
            'periodCount'     => (int) ($summaryAgg->cnt ?? 0),
            'periodUsers'     => (int) ($summaryAgg->users ?? 0),
            'periodCostBytes' => (int) ($summaryAgg->cost_bytes ?? 0),
            'periodDays'      => (int) ($summaryAgg->days ?? 0),
            'byClass'         => $byClass,
        ];
    }

    /**
     * 节点独立 IPv6 分配与用户主动更换频次统计
     *
     * @return array{activeAllocations: int, periodRotations: int, periodRotatedUsers: int}
     */
    private static function buildIPv6AllocationStats(int $startTs, int $endTs): array
    {
        $activeAllocations = NodeUserIPv6Allocation::where('active', 1)->count();
        $rotAgg = NodeUserIPv6Allocation::whereBetween('rotated_at', [$startTs, $endTs])
            ->selectRaw('COUNT(*) as cnt, COUNT(DISTINCT user_id) as users')
            ->first();

        return [
            'activeAllocations'  => $activeAllocations,
            'periodRotations'    => (int) ($rotAgg->cnt ?? 0),
            'periodRotatedUsers' => (int) ($rotAgg->users ?? 0),
        ];
    }

    /**
     * 近 N 个自然月注册用户的同期群首购转化与复购/LTV 统计
     *
     * @return array<int, array{month: string, regUsers: int, paidUsers: int, repeatBuyers: int, conversionRate: float, repeatRate: float, totalLtv: float, avgLtv: float}>
     */
    private static function buildCohortRetention(int $months = 6): array
    {
        $cacheKey = 'analytics:cohorts:' . $months . ':' . date('Y-m-d');

        return Cache::remember($cacheKey, 3600, static function () use ($months): array {
            $dtStart = new DateTime('first day of this month');
            $dtStart->modify('-' . max(0, $months - 1) . ' months');
            $dtEnd = new DateTime('first day of this month');

            $startStr = $dtStart->format('Y-m-01') . ' 00:00:00';
            $endStr = $dtEnd->format('Y-m-t') . ' 23:59:59';

            $userTable = (new User())->getTable();
            $orderTable = (new Order())->getTable();
            $conn = (new User())->getConnection();

            $regRows = $conn->table($userTable)
                ->whereBetween('reg_date', [$startStr, $endStr])
                ->selectRaw('SUBSTR(reg_date, 1, 7) as ym, COUNT(*) as cnt')
                ->groupByRaw('SUBSTR(reg_date, 1, 7)')
                ->get();
            $regByMonth = [];
            foreach ($regRows as $row) {
                $regByMonth[(string) $row->ym] = (int) $row->cnt;
            }

            $perUserSub = $conn->table($userTable . ' as u')
                ->join($orderTable . ' as o', 'o.user_id', '=', 'u.id')
                ->whereBetween('u.reg_date', [$startStr, $endStr])
                ->whereIn('o.status', self::PAID_ORDER_STATUSES)
                ->where('o.product_type', '!=', 'topup')
                ->selectRaw('SUBSTR(u.reg_date, 1, 7) as ym, u.id as uid, COUNT(*) as order_cnt, COALESCE(SUM(o.price), 0) as rev')
                ->groupByRaw('SUBSTR(u.reg_date, 1, 7), u.id');

            $aggRows = $conn->table($perUserSub, 'c')
                ->selectRaw('ym, COUNT(*) as paid_users, SUM(CASE WHEN order_cnt >= 2 THEN 1 ELSE 0 END) as repeat_buyers, COALESCE(SUM(rev), 0) as total_ltv')
                ->groupBy('ym')
                ->get();
            $aggByMonth = [];
            foreach ($aggRows as $row) {
                $aggByMonth[(string) $row->ym] = [
                    'paidUsers'    => (int) $row->paid_users,
                    'repeatBuyers' => (int) $row->repeat_buyers,
                    'totalLtv'     => (float) $row->total_ltv,
                ];
            }

            $cohorts = [];
            $dt = clone $dtStart;
            for ($i = 0; $i < $months; $i++) {
                $ym = $dt->format('Y-m');
                $regCount = $regByMonth[$ym] ?? 0;
                $paidUsers = $aggByMonth[$ym]['paidUsers'] ?? 0;
                $repeatBuyers = $aggByMonth[$ym]['repeatBuyers'] ?? 0;
                $totalLtv = $aggByMonth[$ym]['totalLtv'] ?? 0.0;

                $cohorts[] = [
                    'month'          => $ym,
                    'regUsers'       => $regCount,
                    'paidUsers'      => $paidUsers,
                    'repeatBuyers'   => $repeatBuyers,
                    'conversionRate' => $regCount > 0 ? round($paidUsers / $regCount * 100, 1) : 0.0,
                    'repeatRate'     => $paidUsers > 0 ? round($repeatBuyers / $paidUsers * 100, 1) : 0.0,
                    'totalLtv'       => round($totalLtv, 2),
                    'avgLtv'         => $regCount > 0 ? round($totalLtv / $regCount, 2) : 0.0,
                ];

                $dt->modify('+1 month');
            }

            return $cohorts;
        });
    }

    private static function buildReferralRanking(int $startTs, int $endTs): array
    {
        $summaryAgg = Payback::whereBetween('datetime', [$startTs, $endTs])
            ->selectRaw('COUNT(*) as cnt, COUNT(DISTINCT userid) as buyers, COALESCE(SUM(total), 0) as total_sales, COALESCE(SUM(ref_get), 0) as total_reward')
            ->first();

        $topRows = Payback::whereBetween('datetime', [$startTs, $endTs])
            ->groupBy('ref_by')
            ->selectRaw('ref_by, COUNT(*) as order_count, COUNT(DISTINCT userid) as invited_buyers, COALESCE(SUM(total), 0) as total_sales, COALESCE(SUM(ref_get), 0) as total_reward')
            ->orderByDesc('total_sales')
            ->limit(10)
            ->get();

        $users = self::loadUserMap($topRows->pluck('ref_by')->all());

        $topReferrers = [];
        foreach ($topRows as $row) {
            $refId = (int) $row->ref_by;
            $u = $users[$refId] ?? null;
            $topReferrers[] = [
                'ref_by'         => $refId,
                'user_name'      => (string) ($u->user_name ?? ('用户 #' . $refId)),
                'email'          => (string) ($u->email ?? ''),
                'order_count'    => (int) $row->order_count,
                'invited_buyers' => (int) $row->invited_buyers,
                'total_sales'    => round((float) $row->total_sales, 2),
                'total_reward'   => round((float) $row->total_reward, 2),
            ];
        }

        return [
            'summary' => [
                'orderCount'    => (int) ($summaryAgg->cnt ?? 0),
                'invitedBuyers' => (int) ($summaryAgg->buyers ?? 0),
                'totalSales'    => round((float) ($summaryAgg->total_sales ?? 0), 2),
                'totalReward'   => round((float) ($summaryAgg->total_reward ?? 0), 2),
            ],
            'topReferrers' => $topReferrers,
        ];
    }

    /**
     * 安全风控与客服工单分析（Tab 5）
     */
    public static function getSecurityAndTicketStats(string $mode, string $month, string $year, string $date = ''): array
    {
        $period = self::resolvePeriod($mode, $month, $year, $date);
        $startDate = $period['startDate'];
        $endDate = $period['endDate'];
        $startTs = $period['startTs'];
        $endTs = $period['endTs'];

        $trend = self::buildSecurityTrend($mode, $startDate, $endDate, $startTs, $endTs);

        // 1) 在线连接与超设备数被踢监控（online_log 仅保留 1 天明细，历史日数使用 site_daily_stat 累加）
        $activeOnlineNow = OnlineLog::where('last_time', '>', time() - 90)
            ->where('kicked_at', 0)
            ->count();
        $recentKickRows = OnlineLog::whereBetween('kicked_at', [$startTs, $endTs])
            ->orderByDesc('kicked_at')
            ->limit(20)
            ->get(['id', 'user_id', 'ip', 'node_id', 'kicked_at']);

        $kickUserMap = self::loadUserMap($recentKickRows->pluck('user_id')->all());
        $kickNodeIds = $recentKickRows->pluck('node_id')->filter()->unique()->all();
        $kickNodeMap = $kickNodeIds === [] ? [] : Node::whereIn('id', $kickNodeIds)->pluck('name', 'id')->all();
        $recentKicks = [];
        foreach ($recentKickRows as $kr) {
            $u = $kickUserMap[(int) $kr->user_id] ?? null;
            $recentKicks[] = [
                'user_id'   => (int) $kr->user_id,
                'user_name' => (string) ($u->user_name ?? ('用户 #' . $kr->user_id)),
                'email'     => (string) ($u->email ?? ''),
                'ip'        => OnlineLog::formatHumanIp((string) $kr->ip),
                'node_id'   => (int) $kr->node_id,
                'node_name' => (string) ($kickNodeMap[(int) $kr->node_id] ?? ('#' . $kr->node_id)),
                'time_str'  => date('Y-m-d H:i:s', (int) $kr->kicked_at),
            ];
        }

        // 2) 审计规则命中与封禁统计
        $topRuleRows = DetectLog::whereBetween('datetime', [$startTs, $endTs])
            ->groupBy('list_id')
            ->selectRaw('list_id, COUNT(*) as hit_count, COUNT(DISTINCT user_id) as users')
            ->orderByDesc('hit_count')
            ->limit(10)
            ->get();
        $ruleIds = $topRuleRows->pluck('list_id')->filter()->unique()->all();
        $ruleMap = $ruleIds === [] ? [] : DetectRule::whereIn('id', $ruleIds)->get(['id', 'name', 'regex'])->keyBy('id');
        $topRules = [];
        foreach ($topRuleRows as $rr) {
            $rule = $ruleMap[(int) $rr->list_id] ?? null;
            $topRules[] = [
                'rule_id'   => (int) $rr->list_id,
                'name'      => (string) ($rule->name ?? ('规则 #' . $rr->list_id)),
                'hit_count' => (int) $rr->hit_count,
                'users'     => (int) $rr->users,
            ];
        }

        $bansCount = DetectBanLog::whereBetween('end_time', [$startTs, $endTs])->count();
        $banRows = DetectBanLog::whereBetween('end_time', [$startTs, $endTs])
            ->orderByDesc('id')
            ->limit(15)
            ->get(['id', 'user_id', 'detect_number', 'ban_time', 'end_time', 'all_detect_number']);
        $banUserMap = self::loadUserMap($banRows->pluck('user_id')->all());
        $recentBans = [];
        foreach ($banRows as $br) {
            $u = $banUserMap[(int) $br->user_id] ?? null;
            $recentBans[] = [
                'user_id'           => (int) $br->user_id,
                'user_name'         => (string) ($u->user_name ?? ('用户 #' . $br->user_id)),
                'email'             => (string) ($u->email ?? ''),
                'detect_number'     => (int) $br->detect_number,
                'ban_time'          => (int) $br->ban_time,
                'end_time_str'      => date('Y-m-d H:i', (int) $br->end_time),
                'all_detect_number' => (int) $br->all_detect_number,
            ];
        }

        // 3) 登录成功/失败监控
        $loginAgg = LoginIp::whereBetween('datetime', [$startTs, $endTs])
            ->selectRaw('COUNT(*) as total, SUM(CASE WHEN type = 1 THEN 1 ELSE 0 END) as failed')
            ->first();
        $totalLogins = (int) ($loginAgg->total ?? 0);
        $failedLogins = (int) ($loginAgg->failed ?? 0);
        $topFailedIpRows = LoginIp::whereBetween('datetime', [$startTs, $endTs])
            ->where('type', 1)
            ->groupBy('ip')
            ->selectRaw('ip, COUNT(*) as fail_count, MAX(datetime) as last_time')
            ->orderByDesc('fail_count')
            ->limit(10)
            ->get();
        $topFailedIps = [];
        foreach ($topFailedIpRows as $fir) {
            $topFailedIps[] = [
                'ip'         => (string) $fir->ip,
                'fail_count' => (int) $fir->fail_count,
                'last_time'  => date('Y-m-d H:i', (int) $fir->last_time),
            ];
        }

        // 4) 活跃 Web 会话设备分布（SQL 分组统计，避免全量拉取活跃会话行）
        $deviceMap = [];
        $sessionTotal = 0;
        $deviceLabels = [
            'desktop' => '桌面端',
            'mobile'  => '移动端',
            'tablet'  => '平板',
            'router'  => '路由器',
            'unknown' => '未知设备',
        ];
        $sessionRows = UserSession::where('expires_at', '>', time())
            ->groupBy('device_type')
            ->selectRaw('device_type, COUNT(*) as cnt')
            ->get();
        foreach ($sessionRows as $sess) {
            $dt = (string) $sess->device_type;
            $cnt = (int) $sess->cnt;
            $label = $deviceLabels[$dt] ?? ($dt !== '' ? $dt : '未知设备');
            $deviceMap[$label] = ($deviceMap[$label] ?? 0) + $cnt;
            $sessionTotal += $cnt;
        }
        arsort($deviceMap);
        $webSessions = [];
        foreach ($deviceMap as $label => $cnt) {
            $webSessions[] = ['label' => $label, 'count' => $cnt];
        }

        // 5) 工单状态与类型分析
        $backlogAdmin = Ticket::where('status', 'open_wait_admin')->count();
        $backlogUser = Ticket::where('status', 'open_wait_user')->count();
        $periodTickets = Ticket::whereBetween('datetime', [$startTs, $endTs])
            ->get(['id', 'status', 'type']);
        $typeLabels = [
            'howto'   => '使用疑问',
            'billing' => '财务/账单',
            'account' => '账号问题',
            'other'   => '其他问题',
        ];
        $ticketTypeAgg = [];
        $closedInPeriod = 0;
        foreach ($periodTickets as $tk) {
            if ((string) $tk->status === 'closed') {
                $closedInPeriod++;
            }
            $t = strtolower(trim((string) $tk->type));
            $label = $typeLabels[$t] ?? ($t !== '' ? (string) $tk->type : '其他');
            $ticketTypeAgg[$label] = ($ticketTypeAgg[$label] ?? 0) + 1;
        }
        arsort($ticketTypeAgg);
        $ticketTypes = [];
        foreach ($ticketTypeAgg as $label => $cnt) {
            $ticketTypes[] = ['label' => $label, 'count' => $cnt];
        }

        $waitingRows = Ticket::where('status', 'open_wait_admin')
            ->orderByDesc('datetime')
            ->limit(15)
            ->get(['id', 'title', 'userid', 'type', 'datetime']);
        $ticketUserMap = self::loadUserMap($waitingRows->pluck('userid')->all());
        $waitingList = [];
        foreach ($waitingRows as $wr) {
            $u = $ticketUserMap[(int) $wr->userid] ?? null;
            $t = strtolower(trim((string) $wr->type));
            $waitingList[] = [
                'id'        => (int) $wr->id,
                'title'     => (string) $wr->title,
                'user_id'   => (int) $wr->userid,
                'user_name' => (string) ($u->user_name ?? ('用户 #' . $wr->userid)),
                'type'      => $typeLabels[$t] ?? ($t !== '' ? (string) $wr->type : '其他'),
                'time_str'  => date('Y-m-d H:i', (int) $wr->datetime),
            ];
        }

        return [
            'trend' => $trend,
            'ipSecurity' => [
                'kickCountPeriod'   => $trend['totalKicks'],
                'activeOnlineNow'   => $activeOnlineNow,
                'recentKicks'       => $recentKicks,
            ],
            'detect' => [
                'hitsCount'  => $trend['totalDetectHits'],
                'bansCount'  => $bansCount,
                'topRules'   => $topRules,
                'recentBans' => $recentBans,
            ],
            'loginSecurity' => [
                'totalLogins'  => $totalLogins,
                'failedLogins' => $failedLogins,
                'failureRate'  => $totalLogins > 0 ? round($failedLogins / $totalLogins * 100, 1) : 0.0,
                'topFailedIps' => $topFailedIps,
            ],
            'webSessions' => [
                'totalActive' => $sessionTotal,
                'breakdown'   => $webSessions,
            ],
            'tickets' => [
                'backlogAdmin'   => $backlogAdmin,
                'backlogUser'    => $backlogUser,
                'periodTotal'    => $periodTickets->count(),
                'closedInPeriod' => $closedInPeriod,
                'types'          => $ticketTypes,
                'waitingList'    => $waitingList,
            ],
        ];
    }

    /**
     * 安全趋势（日模式 24 小时实时查明细，月/年模式结合 site_daily_stat 持久化历史 + 未入库近期补全）
     */
    private static function buildSecurityTrend(string $mode, string $startDate, string $endDate, int $startTs, int $endTs): array
    {
        if ($mode === 'day') {
            $labels = [];
            for ($h = 0; $h < 24; $h++) {
                $labels[] = str_pad((string) $h, 2, '0', STR_PAD_LEFT) . ':00';
            }
            $kicks = array_fill(0, 24, 0);
            $hits = array_fill(0, 24, 0);

            $onlineDriver = (new OnlineLog())->getConnection()->getDriverName();
            $kickHourExpr = self::hourBucketExpr('kicked_at', $startTs, $onlineDriver);
            $kickRows = OnlineLog::whereBetween('kicked_at', [$startTs, $endTs])
                ->selectRaw("{$kickHourExpr} as h, COUNT(*) as cnt")
                ->groupByRaw($kickHourExpr)
                ->get();
            foreach ($kickRows as $row) {
                $h = (int) $row->h;
                if ($h >= 0 && $h < 24) {
                    $kicks[$h] = (int) $row->cnt;
                }
            }

            $detectDriver = (new DetectLog())->getConnection()->getDriverName();
            $detectHourExpr = self::hourBucketExpr('datetime', $startTs, $detectDriver);
            $detectRows = DetectLog::whereBetween('datetime', [$startTs, $endTs])
                ->selectRaw("{$detectHourExpr} as h, COUNT(*) as cnt")
                ->groupByRaw($detectHourExpr)
                ->get();
            foreach ($detectRows as $row) {
                $h = (int) $row->h;
                if ($h >= 0 && $h < 24) {
                    $hits[$h] = (int) $row->cnt;
                }
            }

            $kickSum = array_sum($kicks);
            $hitSum = array_sum($hits);
            // 若超出清理期，尝试从历史 SiteDailyStat 回填当日总计
            if ($kickSum === 0 || $hitSum === 0) {
                $stat = SiteDailyStat::where('date', $startDate)->first(['kick_count', 'detect_hits']);
                if ($stat !== null) {
                    if ($kickSum === 0) {
                        $kickSum = (int) ($stat->kick_count ?? 0);
                    }
                    if ($hitSum === 0) {
                        $hitSum = (int) ($stat->detect_hits ?? 0);
                    }
                }
            }

            return [
                'labels'          => $labels,
                'kicks'           => $kicks,
                'detectHits'      => $hits,
                'totalKicks'      => $kickSum,
                'totalDetectHits' => $hitSum,
            ];
        }

        $dailyRows = SiteDailyStat::whereBetween('date', [$startDate, $endDate])
            ->orderBy('date')
            ->get(['date', 'kick_count', 'detect_hits']);

        $byDate = [];
        $today = date('Y-m-d');
        foreach ($dailyRows as $r) {
            $byDate[$r->date] = [
                'kicks' => (int) ($r->kick_count ?? 0),
                'hits'  => (int) ($r->detect_hits ?? 0),
            ];
        }

        // 若今日尚未入库且区间覆盖今日，从实时日志补足
        if (! isset($byDate[$today]) && $today >= $startDate && $today <= $endDate) {
            $tStart = strtotime($today . ' 00:00:00');
            $tEnd = time();
            $byDate[$today] = [
                'kicks' => OnlineLog::whereBetween('kicked_at', [$tStart, $tEnd])->count(),
                'hits'  => DetectLog::whereBetween('datetime', [$tStart, $tEnd])->count(),
            ];
        }
        ksort($byDate);

        if ($mode === 'year') {
            $resolvedYear = substr($startDate, 0, 4);
            $monthly = [];
            foreach ($byDate as $dStr => $vals) {
                $ym = substr($dStr, 0, 7);
                if (! isset($monthly[$ym])) {
                    $monthly[$ym] = ['kicks' => 0, 'hits' => 0];
                }
                $monthly[$ym]['kicks'] += $vals['kicks'];
                $monthly[$ym]['hits'] += $vals['hits'];
            }
            $labels = [];
            $kicks = [];
            $hits = [];
            for ($m = 1; $m <= 12; $m++) {
                $ym = $resolvedYear . '-' . str_pad((string) $m, 2, '0', STR_PAD_LEFT);
                $labels[] = $ym;
                $kicks[] = $monthly[$ym]['kicks'] ?? 0;
                $hits[] = $monthly[$ym]['hits'] ?? 0;
            }

            return [
                'labels'          => $labels,
                'kicks'           => $kicks,
                'detectHits'      => $hits,
                'totalKicks'      => (int) array_sum($kicks),
                'totalDetectHits' => (int) array_sum($hits),
            ];
        }

        $labels = [];
        $kicks = [];
        $hits = [];
        foreach ($byDate as $dStr => $vals) {
            $labels[] = $dStr;
            $kicks[] = $vals['kicks'];
            $hits[] = $vals['hits'];
        }

        return [
            'labels'          => $labels,
            'kicks'           => $kicks,
            'detectHits'      => $hits,
            'totalKicks'      => (int) array_sum($kicks),
            'totalDetectHits' => (int) array_sum($hits),
        ];
    }
}
