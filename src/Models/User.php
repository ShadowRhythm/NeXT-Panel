<?php

declare(strict_types=1);

namespace App\Models;

use App\Services\I18n;
use App\Services\IM;
use App\Services\IM\Telegram;
use App\Utils\Tools;
use GuzzleHttp\Exception\GuzzleException;
use Illuminate\Database\Query\Builder;
use Illuminate\Database\QueryException;
use Telegram\Bot\Exceptions\TelegramSDKException;
use function array_chunk;
use function array_fill;
use function ceil;
use function count;
use function date;
use function floor;
use function hash;
use function implode;
use function ksort;
use function max;
use function round;
use function str_contains;
use function strtolower;
use function strtotime;
use function time;
use const PHP_EOL;

/**
 * @property int    $id 用户ID
 * @property string $user_name 用户名
 * @property string $email E-Mail
 * @property string $pass 登录密码
 * @property string $passwd 节点密码
 * @property string $uuid UUID
 * @property int    $u 账户当前上传流量
 * @property int    $d 账户当前下载流量
 * @property int    $transfer_today 账户今日所用流量
 * @property int    $transfer_total 账户累计使用流量
 * @property int    $transfer_enable 账户当前可用流量
 * @property int    $rollover_traffic 当前套餐内结转流量(优先消耗)
 * @property int    $rollover_base_traffic 当前套餐可结转基础流量(套餐+流量包，不含签到/结转)
 * @property int    $pending_rollover_traffic 过期后待结转基础流量
 * @property int    $pending_rollover_expire_at 待结转流量过期时间戳(0不限制)
 * @property int    $port 端口
 * @property string $last_detect_ban_time 最后一次被封禁的时间
 * @property int    $all_detect_number 累计违规次数
 * @property int    $last_use_time 最后使用时间
 * @property int    $last_check_in_time 最后签到时间
 * @property int    $last_login_time 最后登录时间
 * @property string $reg_date 注册时间
 * @property float  $money 账户余额
 * @property int    $ref_by 邀请人ID
 * @property string $method Shadowsocks加密方式
 * @property string $reg_ip 注册IP
 * @property int    $node_speedlimit 用户限速
 * @property int    $node_iplimit 同时可连接IP数
 * @property int    $is_admin 是否管理员
 * @property int    $im_type 联系方式类型
 * @property string $im_value 联系方式
 * @property int    $contact_method 偏好的联系方式
 * @property int    $daily_mail_enable 每日报告开关
 * @property int    $class 等级
 * @property string $class_expire 等级过期时间
 * @property string $theme 网站主题
 * @property string $ga_token GA密钥
 * @property int    $ga_enable GA开关
 * @property string $remark 备注
 * @property int    $node_group 节点分组
 * @property int    $is_banned 是否封禁
 * @property string $banned_reason 封禁理由
 * @property int    $is_shadow_banned 是否处于账户异常状态
 * @property int    $expire_notified 过期提醒
 * @property int    $traffic_notified 流量提醒
 * @property int    $auto_reset_day 自动重置流量日
 * @property float  $auto_reset_bandwidth 自动重置流量
 * @property string $api_token API 密钥
 * @property int    $is_dark_mode 是否启用暗黑模式
 * @property int    $is_inactive 是否处于闲置状态
 * @property string $locale 显示语言
 * @property ?string $google_id Google OAuth ID
 * @property ?string $google_label Google OAuth 展示名/邮箱
 * @property ?string $github_id GitHub OAuth ID
 * @property ?string $github_label GitHub OAuth 展示名/邮箱
 *
 * @mixin Builder
 */
final class User extends Model
{
    public const INVITE_MIN_CLASS = 2;
    public const INVITE_MIN_REG_DAYS = 90;

    /**
     * 已登录
     *
     * @var bool
     */
    public bool $isLogin = false;

    protected $connection = 'default';
    protected $table = 'user';

    /**
     * 强制类型转换
     *
     * @var array
     */
    protected $casts = [
        'money' => 'float',
        'port' => 'int',
        'daily_mail_enable' => 'int',
        'ref_by' => 'int',
    ];

    /**
     * DiceBear 头像
     */
    public function getDiceBearAttribute(): string
    {
        return 'https://api.dicebear.com/8.x/identicon/svg?seed=' . hash('sha3-256', $this->email);
    }

    /**
     * User identifier
     */
    public function getIdentifierAttribute(): string
    {
        return hash('sha3-256', $this->id . ':' . $this->email);
    }

    /**
     * 联系方式类型
     */
    public function imType(): string
    {
        return match ($this->im_type) {
            1 => 'Slack',
            2 => 'Discord',
            default => 'Telegram',
        };
    }

    /**
     * 最后使用时间
     */
    public function lastUseTime(?string $locale = null): string
    {
        return $this->last_use_time === 0
            ? I18n::trans('user.never_used', $locale ?? I18n::getCurrentLocale($this))
            : Tools::toDateTime($this->last_use_time);
    }

    /**
     * 最后签到时间
     */
    public function lastCheckInTime(?string $locale = null): string
    {
        return $this->last_check_in_time === 0
            ? I18n::trans('user.never_checked_in', $locale ?? I18n::getCurrentLocale($this))
            : Tools::toDateTime($this->last_check_in_time);
    }

    /**
     * 最后登录时间
     */
    public function lastLoginTime(?string $locale = null): string
    {
        return $this->last_login_time === 0
            ? I18n::trans('user.never_logged_in', $locale ?? I18n::getCurrentLocale($this))
            : Tools::toDateTime($this->last_login_time);
    }

    /*
     * 总流量[自动单位]
     */
    public function enableTraffic(): string
    {
        return Tools::autoBytes($this->transfer_enable);
    }

    /*
     * 当期用量[自动单位]
     */
    public function usedTraffic(): string
    {
        return Tools::autoBytes($this->u + $this->d);
    }

    /*
     * 累计用量[自动单位]
     */
    public function totalTraffic(): string
    {
        return Tools::autoBytes($this->transfer_total);
    }

    /*
     * 剩余流量[自动单位]
     */
    public function unusedTraffic(): string
    {
        return Tools::autoBytes($this->transfer_enable - ($this->u + $this->d));
    }

    /**
     * 当前套餐内尚未消耗完的结转流量（bytes）
     */
    public function rolloverRemainingBytes(): int
    {
        $totalUnused = max(0, (int) $this->transfer_enable - ((int) $this->u + (int) $this->d));
        $rolloverUnused = max(0, (int) ($this->rollover_traffic ?? 0) - ((int) $this->u + (int) $this->d));

        return min($totalUnused, $rolloverUnused);
    }

    /**
     * 当前套餐内尚未消耗完的结转流量（自动单位）
     */
    public function rolloverRemainingTraffic(): string
    {
        return Tools::autoBytes($this->rolloverRemainingBytes());
    }

    /**
     * 当前套餐自身剩余流量（不含未用完的上期结转，bytes）
     */
    public function ownRemainingBytes(): int
    {
        $totalUnused = max(0, (int) $this->transfer_enable - ((int) $this->u + (int) $this->d));

        return max(0, $totalUnused - $this->rolloverRemainingBytes());
    }

    /*
     * 剩余流量占总流量的百分比
     */
    public function unusedTrafficPercent(): float
    {
        return $this->transfer_enable === 0 ?
            0
            :
            round(($this->transfer_enable - ($this->u + $this->d)) / $this->transfer_enable, 2) * 100;
    }

    /*
     * 今天使用的流量[自动单位]
     */
    public function todayUsedTraffic(): string
    {
        return Tools::autoBytes($this->transfer_today);
    }

    /*
     * 今天使用的流量占总流量的百分比
     */
    public function todayUsedTrafficPercent(): float
    {
        return $this->transfer_enable === 0 ?
            0
            :
            round($this->transfer_today / $this->transfer_enable, 2) * 100;
    }

    /*
     * 今天之前已使用的流量[自动单位]
     */
    public function lastUsedTraffic(): string
    {
        return Tools::autoBytes($this->u + $this->d - $this->transfer_today);
    }

    /*
     * 今天之前已使用的流量占总流量的百分比
     */
    public function lastUsedTrafficPercent(): float
    {
        return $this->transfer_enable === 0 ?
            0
            :
            round(($this->u + $this->d - $this->transfer_today) / $this->transfer_enable, 2) * 100;
    }

    /*
     * 是否可以签到
     */
    public function isAbleToCheckin(): bool
    {
        return date('Ymd') !== date('Ymd', $this->last_check_in_time) && ! $this->is_shadow_banned;
    }

    /**
     * 没有下过订单的用户
     */
    public function isNewUser(): bool
    {
        return ! (new Order())->where('user_id', $this->id)
            ->where('status', '!=', 'cancelled')
            ->where('product_type', '!=', 'topup')
            ->exists();
    }

    /**
     * 删除用户的订阅链接
     */
    public function removeLink(): void
    {
        (new Link())->where('userid', $this->id)->delete();
    }

    /**
     * 删除用户的邀请码
     */
    public function removeInvite(): void
    {
        (new InviteCode())->where('user_id', $this->id)->delete();
    }

    /**
     * 销户
     */
    public function kill(): bool
    {
        $uid = $this->id;

        (new DetectBanLog())->where('user_id', $uid)->delete();
        (new DetectLog())->where('user_id', $uid)->delete();
        (new InviteCode())->where('user_id', $uid)->delete();
        (new OnlineLog())->where('user_id', $uid)->delete();
        (new Link())->where('userid', $uid)->delete();
        (new LoginIp())->where('userid', $uid)->delete();
        (new SubscribeLog())->where('user_id', $uid)->delete();
        (new MFADevice())->where('userid', $uid)->delete();
        (new UserTrafficExchangeLog())->where('user_id', $uid)->delete();
        (new UserTrafficRolloverLog())->where('user_id', $uid)->delete();

        $connection = $this->getConnection();
        foreach (['user_traffic_stat', 'user_session', 'user_device_alias', 'hourly_usage'] as $table) {
            $this->runKillQuerySafely(static function () use ($connection, $table, $uid): void {
                $connection->table($table)->where('user_id', $uid)->delete();
            });
        }
        $this->runKillQuerySafely(static function () use ($connection, $uid): void {
            $connection->table('node_user_ipv6_allocations')
                ->where('user_id', $uid)
                ->where('active', 1)
                ->update(['active' => 0, 'updated_at' => time()]);
        });

        return $this->delete();
    }

    private function runKillQuerySafely(callable $callback): void
    {
        try {
            $callback();
        } catch (QueryException $e) {
            $sqlState = (string) ($e->errorInfo[0] ?? $e->getCode());
            $driverCode = (int) ($e->errorInfo[1] ?? 0);
            $message = strtolower($e->getMessage());
            if ($sqlState === '42S02' || $driverCode === 1146 || str_contains($message, 'no such table')) {
                return;
            }
            throw $e;
        }
    }

    public function unbindIM(): bool
    {
        $old_im_type = $this->im_type;
        $old_im_value = $this->im_value;

        if ($old_im_type === 4 && Config::obtain('telegram_unbind_kick_member')) {
            try {
                (new Telegram())->banGroupMember((int) $old_im_value);
            } catch (TelegramSDKException) {
                return false;
            }
        }

        $this->im_type = 0;
        $this->im_value = '';

        return $this->save();
    }

    /**
     * 发送每日流量报告
     *
     * @param string $ann 公告
     */
    public function sendDailyNotification(string $ann = ''): void
    {
        $lastday_traffic = $this->todayUsedTraffic();
        $enable_traffic = $this->enableTraffic();
        $used_traffic = $this->usedTraffic();
        $unused_traffic = $this->unusedTraffic();
        $used_pct = $this->transfer_enable > 0
            ? (int) min(100, round(($this->u + $this->d) / $this->transfer_enable * 100))
            : 0;

        $locale = I18n::getCurrentLocale($this);

        if ($this->daily_mail_enable === 1) {
            echo 'Sending daily mail to user: ' . $this->id . PHP_EOL;

            (new EmailQueue())->add(
                $this->email,
                I18n::trans('email.traffic_report_subject', $locale, ['app_name' => Config::getAppName()]),
                'traffic_report.tpl',
                [
                    'user' => $this,
                    'locale' => $locale,
                    'text' => I18n::trans('email.site_announcement', $locale) . '<br><br>' . $ann . '<br><br>' . I18n::trans('email.good_night', $locale),
                    'lastday_traffic' => $lastday_traffic,
                    'enable_traffic' => $enable_traffic,
                    'used_traffic' => $used_traffic,
                    'unused_traffic' => $unused_traffic,
                    'used_pct' => $used_pct,
                ]
            );
        } elseif ($this->daily_mail_enable === 2 && $this->im_value !== '') {
            echo 'Sending daily IM message to user: ' . $this->id . PHP_EOL;

            $text = date('Y-m-d') . ' ' . I18n::trans('bot.daily_report_title', $locale) . PHP_EOL . PHP_EOL;
            $text .= I18n::trans('bot.daily_report_total', $locale, ['traffic' => $enable_traffic]) . PHP_EOL;
            $text .= I18n::trans('bot.daily_report_used', $locale, ['traffic' => $used_traffic]) . PHP_EOL;
            $text .= I18n::trans('bot.daily_report_remaining', $locale, ['traffic' => $unused_traffic]) . PHP_EOL;
            $text .= I18n::trans('bot.daily_report_today', $locale, ['traffic' => $lastday_traffic]);

            try {
                IM::send((int) $this->im_value, $text, $this->im_type);
            } catch (GuzzleException|TelegramSDKException $e) {
                echo $e->getMessage() . PHP_EOL;
            }
        }
    }

    /**
     * 检查多因素认证启用状态
     *
     * @return array
     */
    public function checkMfaStatus(): array
    {
        $fido = (new MFADevice())->where('userid', $this->id)->where('type', 'fido')->first();
        $totp = (new MFADevice())->where('userid', $this->id)->where('type', 'totp')->first();
        $hasFido = $fido !== null;
        $hasTotp = $totp !== null;
        if (! $hasFido && ! $hasTotp) {
            return ['require' => false];
        }
        return ['require' => true, 'fido' => $hasFido, 'totp' => $hasTotp];
    }

    /**
     * Evaluate whether this user satisfies all requirements to invite others.
     *
     * @return array{allowed: bool, reasons: list<string>, min_class: int, min_reg_days: int, reg_days: int, remaining_reg_days: int}
     */
    public function getInviteEligibility(?string $locale = null): array
    {
        $locale ??= I18n::getCurrentLocale($this);
        $reasons = [];

        $userClass = (int) ($this->class ?? 0);
        if ($userClass < self::INVITE_MIN_CLASS) {
            $reasons[] = I18n::trans('user.invite_rule_class_limit', $locale);
        }

        $regTimestamp = ($this->reg_date !== null && $this->reg_date !== '')
            ? strtotime((string) $this->reg_date)
            : false;
        $minRegSeconds = self::INVITE_MIN_REG_DAYS * 86400;

        if ($regTimestamp === false) {
            $regDays = 0;
            $remainingRegDays = self::INVITE_MIN_REG_DAYS;
            $reasons[] = I18n::trans('user.invite_rule_reg_time_limit', $locale);
        } else {
            $elapsedSeconds = max(0, time() - $regTimestamp);
            $regDays = (int) floor($elapsedSeconds / 86400);
            if ($elapsedSeconds < $minRegSeconds) {
                $remainingRegDays = (int) ceil(($minRegSeconds - $elapsedSeconds) / 86400);
                $reasons[] = I18n::trans('user.invite_rule_reg_time_limit', $locale);
            } else {
                $remainingRegDays = 0;
            }
        }

        return [
            'allowed' => $reasons === [],
            'reasons' => $reasons,
            'min_class' => self::INVITE_MIN_CLASS,
            'min_reg_days' => self::INVITE_MIN_REG_DAYS,
            'reg_days' => $regDays,
            'remaining_reg_days' => $remainingRegDays,
        ];
    }

    /**
     * Batch-increment traffic counters and last_use_time for multiple users in sorted ID order.
     *
     * @param array<int, array{billed_u: int|float, billed_d: int|float, raw: int}> $userDeltas
     */
    public static function addTrafficBatch(array $userDeltas, int $now): void
    {
        $normalized = [];
        foreach ($userDeltas as $userId => $delta) {
            $uid = (int) $userId;
            $raw = max(0, (int) ($delta['raw'] ?? 0));
            $billedU = max(0, (int) round((float) ($delta['billed_u'] ?? 0)));
            $billedD = max(0, (int) round((float) ($delta['billed_d'] ?? 0)));
            if ($uid > 0 && ($raw > 0 || $billedU > 0 || $billedD > 0)) {
                $normalized[$uid] = [
                    'u' => $billedU,
                    'd' => $billedD,
                    'raw' => $raw,
                    'today' => $billedU + $billedD,
                ];
            }
        }

        if ($normalized === []) {
            return;
        }

        if (count($normalized) === 1) {
            foreach ($normalized as $uid => $d) {
                self::where('id', $uid)->incrementEach([
                    'u' => $d['u'],
                    'd' => $d['d'],
                    'transfer_total' => $d['raw'],
                    'transfer_today' => $d['today'],
                ], ['last_use_time' => $now, 'is_inactive' => 0]);
            }

            return;
        }

        ksort($normalized);

        $model = new self();
        $connection = $model->getConnection();
        $grammar = $connection->getQueryGrammar();
        $table = $grammar->wrapTable($model->getTable());
        $idCol = $grammar->wrap('id');
        $uCol = $grammar->wrap('u');
        $dCol = $grammar->wrap('d');
        $totalCol = $grammar->wrap('transfer_total');
        $todayCol = $grammar->wrap('transfer_today');
        $lastUseCol = $grammar->wrap('last_use_time');
        $inactiveCol = $grammar->wrap('is_inactive');

        foreach (array_chunk($normalized, 80, true) as $chunk) {
            $cases = [];
            $uBindings = [];
            $dBindings = [];
            $totalBindings = [];
            $todayBindings = [];
            $ids = [];

            foreach ($chunk as $uid => $d) {
                $cases[] = 'WHEN ? THEN ?';
                $uBindings[] = $uid;
                $uBindings[] = $d['u'];
                $dBindings[] = $uid;
                $dBindings[] = $d['d'];
                $totalBindings[] = $uid;
                $totalBindings[] = $d['raw'];
                $todayBindings[] = $uid;
                $todayBindings[] = $d['today'];
                $ids[] = $uid;
            }

            $caseSql = implode(' ', $cases);
            $inPlaceholders = implode(', ', array_fill(0, count($ids), '?'));
            $sql = "UPDATE {$table} SET "
                . "{$uCol} = {$uCol} + (CASE {$idCol} {$caseSql} ELSE 0 END), "
                . "{$dCol} = {$dCol} + (CASE {$idCol} {$caseSql} ELSE 0 END), "
                . "{$totalCol} = {$totalCol} + (CASE {$idCol} {$caseSql} ELSE 0 END), "
                . "{$todayCol} = {$todayCol} + (CASE {$idCol} {$caseSql} ELSE 0 END), "
                . "{$lastUseCol} = ?, "
                . "{$inactiveCol} = 0 "
                . "WHERE {$idCol} IN ({$inPlaceholders})";

            $connection->update($sql, [
                ...$uBindings,
                ...$dBindings,
                ...$totalBindings,
                ...$todayBindings,
                $now,
                ...$ids,
            ]);
        }
    }
}
