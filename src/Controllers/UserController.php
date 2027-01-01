<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Models\Ann;
use App\Models\Config;
use App\Models\Order;
use App\Services\Analytics;
use App\Models\Node;
use App\Models\StreamMedia;
use App\Services\Cache;
use App\Services\DB;
use App\Services\Auth;
use App\Services\Captcha;
use App\Services\Config\ClientConfig;
use App\Services\I18n;
use App\Services\Reward;
use App\Services\Subscribe;
use App\Services\Subscribe\Only;
use App\Services\TrafficRollover;
use App\Utils\ResponseHelper;
use App\Utils\Tools;
use Exception;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function array_map;
use function date;
use function html_entity_decode;
use function json_encode;
use function mb_strlen;
use function mb_substr;
use function preg_replace;
use function preg_split;
use function round;
use function strip_tags;
use function strtotime;
use function time;
use function trim;
use const ENT_HTML5;
use const ENT_QUOTES;

final class UserController extends BaseController
{
    /**
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $captcha = [];
        $traffic_logs = [];
        $raw_traffic_logs = [];
        $traffic_billed_bytes = [];
        $traffic_raw_bytes = [];
        $traffic_logs_labels = [];
        $traffic_unit = 'MB';
        $daily_traffic_logs = [];
        $raw_daily_traffic_logs = [];
        $daily_billed_bytes = [];
        $daily_raw_bytes = [];
        $daily_traffic_labels = [];
        $daily_traffic_unit = 'MB';
        $monthly_traffic_logs = [];
        $raw_monthly_traffic_logs = [];
        $monthly_billed_bytes = [];
        $monthly_raw_bytes = [];
        $monthly_traffic_labels = [];
        $monthly_traffic_unit = 'GB';
        $class_expire_days = $this->user->class > 0 ?
            round((strtotime($this->user->class_expire) - time()) / 86400) : 0;
        $locale = I18n::getCurrentLocale($this->user);
        $ann = (new Ann())->where('status', '>', 0)
            ->orderBy('status', 'desc')
            ->orderBy('sort')
            ->orderBy('date', 'desc')->first();

        $popup_anns = [];
        $latest_anns = (new Ann())->where('status', 1)
            ->orderBy('date', 'desc')
            ->orderBy('id', 'desc')
            ->limit(10)
            ->get();
        foreach ($latest_anns as $item) {
            $dateStr = (string) $item->date;
            $ts = strtotime($dateStr);
            $popup_anns[] = [
                'id' => (int) $item->id,
                'date' => $dateStr,
                'date_short' => $ts !== false ? date('Y-m-d H:i', $ts) : $dateStr,
                'timestamp' => $ts !== false ? $ts : 0,
                'title' => self::extractAnnouncementTitle((string) $item->content, (int) $item->id, $locale),
                'content' => (string) $item->content,
            ];
        }
        $popup_ann_key = $popup_anns !== []
            ? $popup_anns[0]['id'] . '_' . $popup_anns[0]['timestamp']
            : '';

        if (Config::obtain('enable_checkin') &&
            Config::obtain('enable_checkin_captcha') &&
            $this->user->isAbleToCheckin()) {
            $captcha = Captcha::generate();
        }

        if (Config::obtain('traffic_log')) {
            $chartData = Cache::remember('user_dashboard_traffic_v4_' . $this->user->id, 60, function (): array {
                $uid = $this->user->id;
                $buildSeries = static function (array $data): array {
                    $billedBytes = array_map('intval', $data['billed_usage'] ?? []);
                    $rawBytes = array_map('intval', $data['usage'] ?? []);
                    $maxBytes = 0;

                    foreach ($billedBytes as $val) {
                        if ($val > $maxBytes) {
                            $maxBytes = $val;
                        }
                    }

                    $useGb = $maxBytes >= 1073741824;
                    $divisor = $useGb ? 1073741824 : 1048576;
                    $billed = [];
                    foreach ($billedBytes as $val) {
                        $billed[] = $val > 0 ? round($val / $divisor, 4) : 0;
                    }
                    $raw = [];
                    foreach ($rawBytes as $val) {
                        $raw[] = $val > 0 ? round($val / $divisor, 4) : 0;
                    }

                    return [
                        'billed' => $billed,
                        'raw' => $raw,
                        'billed_bytes' => $billedBytes,
                        'raw_bytes' => $rawBytes,
                        'labels' => $data['labels'] ?? [],
                        'unit' => $useGb ? 'GB' : 'MB',
                    ];
                };

                $hourly = $buildSeries(Analytics::getUserPast24HoursUsage($uid));
                $daily = $buildSeries(Analytics::getUserPast30DaysUsage($uid));
                $monthly = $buildSeries(Analytics::getUserPast12MonthsUsage($uid));

                return [
                    'traffic_logs' => $hourly['billed'],
                    'raw_traffic_logs' => $hourly['raw'],
                    'traffic_billed_bytes' => $hourly['billed_bytes'],
                    'traffic_raw_bytes' => $hourly['raw_bytes'],
                    'traffic_logs_labels' => $hourly['labels'],
                    'traffic_unit' => $hourly['unit'],
                    'daily_traffic_logs' => $daily['billed'],
                    'raw_daily_traffic_logs' => $daily['raw'],
                    'daily_billed_bytes' => $daily['billed_bytes'],
                    'daily_raw_bytes' => $daily['raw_bytes'],
                    'daily_traffic_labels' => $daily['labels'],
                    'daily_traffic_unit' => $daily['unit'],
                    'monthly_traffic_logs' => $monthly['billed'],
                    'raw_monthly_traffic_logs' => $monthly['raw'],
                    'monthly_billed_bytes' => $monthly['billed_bytes'],
                    'monthly_raw_bytes' => $monthly['raw_bytes'],
                    'monthly_traffic_labels' => $monthly['labels'],
                    'monthly_traffic_unit' => $monthly['unit'],
                ];
            });

            $traffic_logs = $chartData['traffic_logs'];
            $raw_traffic_logs = $chartData['raw_traffic_logs'];
            $traffic_billed_bytes = $chartData['traffic_billed_bytes'];
            $traffic_raw_bytes = $chartData['traffic_raw_bytes'];
            $traffic_logs_labels = $chartData['traffic_logs_labels'];
            $traffic_unit = $chartData['traffic_unit'];
            $daily_traffic_logs = $chartData['daily_traffic_logs'];
            $raw_daily_traffic_logs = $chartData['raw_daily_traffic_logs'];
            $daily_billed_bytes = $chartData['daily_billed_bytes'];
            $daily_raw_bytes = $chartData['daily_raw_bytes'];
            $daily_traffic_labels = $chartData['daily_traffic_labels'];
            $daily_traffic_unit = $chartData['daily_traffic_unit'];
            $monthly_traffic_logs = $chartData['monthly_traffic_logs'];
            $raw_monthly_traffic_logs = $chartData['raw_monthly_traffic_logs'];
            $monthly_billed_bytes = $chartData['monthly_billed_bytes'];
            $monthly_raw_bytes = $chartData['monthly_raw_bytes'];
            $monthly_traffic_labels = $chartData['monthly_traffic_labels'];
            $monthly_traffic_unit = $chartData['monthly_traffic_unit'];
        }

        $universalSub = Subscribe::getUniversalSubLink($this->user);
        $only = Only::of($request->getQueryParams()['only'] ?? null);
        $onlySuffix = $only->querySuffix();
        $nodeChoice = $only->buildSummary(Subscribe::getUserNodes($this->user));
        $r2Enabled = (bool) Config::obtain('enable_r2_client_download');
        $clientData = ClientConfig::getClients(
            $universalSub,
            Config::getAppName(),
            $r2Enabled,
            $onlySuffix
        );

        $rolloverConfig = TrafficRollover::getConfig();
        $rolloverEnabled = $rolloverConfig['enabled'] && $rolloverConfig['rate'] > 0;
        $usedBytes = (int) $this->user->u + (int) $this->user->d;
        $rolloverTotalBytes = max(0, (int) ($this->user->rollover_traffic ?? 0));
        $rolloverRemainingBytes = TrafficRollover::calculateUnusedRolloverBytes(
            (int) $this->user->transfer_enable,
            $usedBytes,
            $rolloverTotalBytes
        );
        $rolloverUsedBytes = max(0, $rolloverTotalBytes - $rolloverRemainingBytes);
        $rolloverUsedPercent = $rolloverTotalBytes > 0
            ? min(100.0, round($rolloverUsedBytes / $rolloverTotalBytes * 100, 1))
            : 0.0;

        $activeTabpOrder = Order::where('user_id', (int) $this->user->id)
            ->where('product_type', 'tabp')
            ->where('status', 'activated')
            ->orderByDesc('id')
            ->first(['id', 'product_name']);
        $hasActiveTabp = $activeTabpOrder !== null;
        $activeTabpName = $hasActiveTabp ? trim((string) $activeTabpOrder->product_name) : '';
        $giftBreakdown = $hasActiveTabp
            ? TrafficRollover::calculateGiftTrafficBreakdown(
                (int) $this->user->transfer_enable,
                $usedBytes,
                $rolloverTotalBytes,
                (int) ($this->user->rollover_base_traffic ?? 0)
            )
            : ['total' => 0, 'used' => 0, 'remaining' => 0, 'used_percent' => 0.0];

        $rolloverEligibleBytes = 0;
        if ($rolloverEnabled && ($hasActiveTabp || (int) $this->user->class === 0)) {
            $rolloverEligibleBytes = TrafficRollover::getPreviewEligibleBytes($this->user, $hasActiveTabp, time());
        }
        $rolloverEstimatedBytes = TrafficRollover::calculateRolloverGrant(
            $rolloverEligibleBytes,
            $rolloverConfig['rate'],
            $rolloverConfig['max_gb']
        );

        return $response->write(
            $this->view()
                ->assign('ann', $ann)
                ->assign('popup_anns', $popup_anns)
                ->assign('popup_ann_key', $popup_ann_key)
                ->assign('captcha', $captcha)
                ->assign('traffic_logs', json_encode($traffic_logs))
                ->assign('raw_traffic_logs', json_encode($raw_traffic_logs))
                ->assign('traffic_billed_bytes', json_encode($traffic_billed_bytes))
                ->assign('traffic_raw_bytes', json_encode($traffic_raw_bytes))
                ->assign('traffic_logs_labels', json_encode($traffic_logs_labels))
                ->assign('traffic_unit', $traffic_unit)
                ->assign('daily_traffic_logs', json_encode($daily_traffic_logs))
                ->assign('raw_daily_traffic_logs', json_encode($raw_daily_traffic_logs))
                ->assign('daily_billed_bytes', json_encode($daily_billed_bytes))
                ->assign('daily_raw_bytes', json_encode($daily_raw_bytes))
                ->assign('daily_traffic_labels', json_encode($daily_traffic_labels))
                ->assign('daily_traffic_unit', $daily_traffic_unit)
                ->assign('monthly_traffic_logs', json_encode($monthly_traffic_logs))
                ->assign('raw_monthly_traffic_logs', json_encode($raw_monthly_traffic_logs))
                ->assign('monthly_billed_bytes', json_encode($monthly_billed_bytes))
                ->assign('monthly_raw_bytes', json_encode($monthly_raw_bytes))
                ->assign('monthly_traffic_labels', json_encode($monthly_traffic_labels))
                ->assign('monthly_traffic_unit', $monthly_traffic_unit)
                ->assign('class_expire_days', $class_expire_days)
                ->assign('UniversalSub', $universalSub)
                ->assign('node_choice', $nodeChoice)
                ->assign(
                    'node_choice_json',
                    json_encode($nodeChoice, JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP)
                )
                ->assign('only_suffix', $onlySuffix)
                ->assign('clientData', json_encode($clientData['clients']))
                ->assign('clientDataGroups', $clientData['clients'])
                ->assign('platformIcons', json_encode($clientData['icons']))
                ->assign('user_class', $this->user->class)
                ->assign('user_money', $this->user->money)
                ->assign('ip_limit', $this->user->node_iplimit)
                ->assign('speed_limit', $this->user->node_speedlimit)
                ->assign('rollover_enabled', $rolloverEnabled)
                ->assign('rollover_has_active_tabp', $hasActiveTabp)
                ->assign('active_tabp_name', $activeTabpName)
                ->assign('rollover_total_bytes', $rolloverTotalBytes)
                ->assign('rollover_total_text', Tools::autoBytes($rolloverTotalBytes))
                ->assign('rollover_used_bytes', $rolloverUsedBytes)
                ->assign('rollover_used_text', Tools::autoBytes($rolloverUsedBytes))
                ->assign('rollover_used_percent', $rolloverUsedPercent)
                ->assign('rollover_remaining_bytes', $rolloverRemainingBytes)
                ->assign('rollover_remaining_text', Tools::autoBytes($rolloverRemainingBytes))
                ->assign('rollover_pending_eligible_bytes', $rolloverEligibleBytes)
                ->assign('rollover_pending_estimated_bytes', $rolloverEstimatedBytes)
                ->assign('rollover_pending_eligible_text', Tools::autoBytes($rolloverEligibleBytes))
                ->assign('rollover_pending_estimated_text', Tools::autoBytes($rolloverEstimatedBytes))
                ->assign('rollover_rate_percent', round($rolloverConfig['rate'] * 100, 2))
                ->assign('gift_total_bytes', $giftBreakdown['total'])
                ->assign('gift_total_text', Tools::autoBytes($giftBreakdown['total']))
                ->assign('gift_used_bytes', $giftBreakdown['used'])
                ->assign('gift_used_text', Tools::autoBytes($giftBreakdown['used']))
                ->assign('gift_used_percent', $giftBreakdown['used_percent'])
                ->assign('gift_remaining_bytes', $giftBreakdown['remaining'])
                ->assign('gift_remaining_text', Tools::autoBytes($giftBreakdown['remaining']))
                ->fetch('user/index.tpl')
        );
    }

    private static function extractAnnouncementTitle(string $content, int $id, string $locale): string
    {
        $normalized = preg_replace('/<(?:br\s*\/?|\/(?:p|div|li|tr|h[1-6]|blockquote))>/i', "\n", $content) ?? $content;
        $plain = html_entity_decode(strip_tags($normalized), ENT_QUOTES | ENT_HTML5, 'UTF-8');
        $lines = preg_split('/\R+/u', $plain) ?: [];
        $title = '';

        foreach ($lines as $line) {
            $cleaned = trim(preg_replace('/[\s\x{00A0}]+/u', ' ', $line) ?? $line);
            if ($cleaned !== '') {
                $title = $cleaned;
                break;
            }
        }

        if ($title === '') {
            return I18n::trans('user.ann_popup_item_fallback', $locale, ['id' => $id]);
        }

        return mb_strlen($title, 'UTF-8') > 60
            ? mb_substr($title, 0, 60, 'UTF-8') . '...'
            : $title;
    }

    /**
     * @throws Exception
     */
    public function announcement(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $anns = (new Ann())->where('status', '>', 0)
            ->orderBy('status', 'desc')
            ->orderBy('sort')
            ->orderBy('date', 'desc')->get();

        return $response->write(
            $this->view()
                ->assign('anns', $anns)
                ->fetch('user/announcement.tpl')
        );
    }

    /**
     * @throws Exception
     */	
    public function media(ServerRequest $request, Response $response, array $args)
    {
        $default_unlock_keys = ['YouTube', 'Netflix', 'Disney+', 'OpenAI', 'Gemini', 'TikTok', 'Abema'];
        $ip_keys = ['IPType', 'IPattributes', 'IPRisk'];

        $cached = Cache::remember('user_media_unlock_results', 60, static function () use ($default_unlock_keys, $ip_keys): array {
            $results = [];
            $discovered_unlock_keys = [];

            try {
                $latestIds = StreamMedia::where('created_at', '>', \time() - 86460)
                    ->selectRaw('MAX(id) as max_id')
                    ->groupBy('node_id')
                    ->pluck('max_id')
                    ->all();
            } catch (\Throwable) {
                $latestIds = [];
            }

            if ($latestIds !== []) {
                $unlocks = StreamMedia::whereIn('id', $latestIds)->get();
                $nodeIds = $unlocks->pluck('node_id')->unique()->filter()->values()->all();
                $nodes = $nodeIds !== []
                    ? Node::whereIn('id', $nodeIds)->get(['id', 'name'])->keyBy('id')
                    : null;

                foreach ($unlocks as $unlock) {
                    $node = $nodes?->get($unlock->node_id);
                    if ($node === null) {
                        continue;
                    }

                    $details = \json_decode($unlock->result, true);
                    if (! \is_array($details)) {
                        $details = [];
                    }

                    // 从 result JSON 中提取 IP 质量字段，剩余为流媒体解锁结果
                    $ip_info = [];
                    foreach ($ip_keys as $key) {
                        if (isset($details[$key])) {
                            $ip_info[$key] = $details[$key];
                            unset($details[$key]);
                        }
                    }

                    // 移除解锁结果中多余的 (Native) 标识（如 OpenAI 的 Yes (Native) -> Yes）
                    foreach ($details as $k => $v) {
                        if (\is_string($v)) {
                            $details[$k] = \trim(\str_replace([' (Native)', '(Native)'], '', $v));
                        }
                    }

                    foreach (\array_keys($details) as $key) {
                        if (! \in_array($key, $discovered_unlock_keys, true)) {
                            $discovered_unlock_keys[] = $key;
                        }
                    }

                    $results[] = [
                        'node_name'   => $node->name,
                        'created_at'  => $unlock->created_at,
                        'unlock_item' => $details,
                        'ip_info'     => $ip_info,
                    ];
                }
            }

            $node_names = array_column($results, 'node_name');
            array_multisort($node_names, SORT_ASC, $results);

            return [
                'results' => $results,
                'unlock_keys' => \array_values(\array_unique(\array_merge($default_unlock_keys, $discovered_unlock_keys))),
            ];
        });

        return $response->write($this->view()
            ->assign('results', $cached['results'])
            ->assign('unlock_keys', $cached['unlock_keys'])
            ->assign('ip_keys', $ip_keys)
            ->fetch('user/media.tpl'));
    }
	
    public function checkin(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $locale = I18n::getCurrentLocale($this->user);

        if (! Config::obtain('enable_checkin') || ! $this->user->isAbleToCheckin()) {
            return ResponseHelper::error($response, I18n::trans('user.checkin_not_allowed', $locale));
        }

        if (Config::obtain('enable_checkin_captcha')) {
            $ret = Captcha::verify($request->getParams());

            if (! $ret) {
                return ResponseHelper::error($response, I18n::trans('user.captcha_failed', $locale));
            }
        }

        $traffic = Reward::issueCheckinReward($this->user->id);

        if (! $traffic) {
            return ResponseHelper::error($response, I18n::trans('user.checkin_failed', $locale));
        }

        return $response->withJson([
            'ret' => 1,
            'msg' => I18n::trans('user.checkin_success', $locale, ['traffic' => $traffic]),
            'data' => [
                'last-checkin-time' => Tools::toDateTime(time()),
            ],
        ]);
    }

    /**
     * @throws Exception
     */
    public function banned(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        return $response->write(
            $this->view()
                ->assign('banned_reason', $this->user->banned_reason)
                ->fetch('user/banned.tpl')
        );
    }

    public function logout(ServerRequest $request, Response $response, array $args): Response
    {
        Auth::logout();

        return $response->withStatus(302)->withHeader('Location', '/');
    }

    public function leaveImpersonation(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $result = Auth::leaveImpersonation();

        if (! $result['ok']) {
            return $response->withStatus(403)->withJson([
                'ret' => 0,
                'msg' => $result['msg'],
            ]);
        }

        $targetUid = (int) ($result['target_uid'] ?? 0);
        $redirect = $targetUid > 0 ? '/admin/user/' . $targetUid . '/edit' : '/admin/user';

        return $response
            ->withHeader('HX-Redirect', $redirect)
            ->withJson([
                'ret' => 1,
                'msg' => $result['msg'],
                'redirect' => $redirect,
            ]);
    }
}
