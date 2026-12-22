<?php

declare(strict_types=1);

namespace App\Controllers\User;

use App\Controllers\BaseController;
use App\Models\Node;
use App\Models\NodeUserIPv6Allocation;
use App\Services\I18n;
use App\Services\Subscribe;
use App\Services\UserIPv6;
use App\Utils\Tools;
use Exception;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function array_chunk;
use function array_values;
use function chr;
use function count;
use function json_encode;
use function ksort;
use function mb_ord;
use function mb_strtolower;
use function mb_substr;
use function preg_match;
use function strcmp;
use function strlen;
use function strrpos;
use function strtolower;
use function strtoupper;
use function substr;
use function substr_count;
use function time;
use function trim;
use function usort;
use const JSON_HEX_AMP;
use const JSON_HEX_APOS;
use const JSON_HEX_QUOT;
use const JSON_HEX_TAG;
use const JSON_UNESCAPED_UNICODE;
use const SORT_NUMERIC;

final class ServerController extends BaseController
{
    /**
     * ISO 3166-1 alpha-2 => [lat, lng]
     *
     * @var array<string, array{0: float, 1: float}>
     */
    private const COUNTRY_COORDS = [
        'US' => [39.8283, -98.5795],
        'CA' => [56.1304, -106.3468],
        'MX' => [23.6345, -102.5528],
        'BR' => [-14.2350, -51.9253],
        'AR' => [-38.4161, -63.6167],
        'CL' => [-35.6751, -71.5430],
        'CO' => [4.5709, -74.2973],
        'GB' => [55.3781, -3.4360],
        'IE' => [53.1424, -7.6921],
        'FR' => [46.2276, 2.2137],
        'DE' => [51.1657, 10.4515],
        'NL' => [52.1326, 5.2913],
        'BE' => [50.5039, 4.4699],
        'LU' => [49.8153, 6.1296],
        'CH' => [46.8182, 8.2275],
        'AT' => [47.5162, 14.5501],
        'IT' => [41.8719, 12.5674],
        'ES' => [40.4637, -3.7492],
        'PT' => [39.3999, -8.2245],
        'SE' => [60.1282, 18.6435],
        'NO' => [60.4720, 8.4689],
        'FI' => [61.9241, 25.7482],
        'DK' => [56.2639, 9.5018],
        'IS' => [64.9631, -19.0208],
        'PL' => [51.9194, 19.1451],
        'LT' => [55.1694, 23.8813],
        'CZ' => [49.8175, 15.4730],
        'SK' => [48.6690, 19.6990],
        'HU' => [47.1625, 19.5033],
        'RO' => [45.9432, 24.9668],
        'BG' => [42.7339, 25.4858],
        'MD' => [47.4116, 28.3699],
        'UA' => [48.3794, 31.1656],
        'GR' => [39.0742, 21.8243],
        'TR' => [38.9637, 35.2433],
        'RU' => [61.5240, 105.3188],
        'KZ' => [48.0196, 66.9237],
        'AE' => [23.4241, 53.8478],
        'IL' => [31.0461, 34.8516],
        'SA' => [23.8859, 45.0792],
        'EG' => [26.8206, 30.8025],
        'ZA' => [-30.5595, 22.9375],
        'NG' => [9.0820, 8.6753],
        'IN' => [20.5937, 78.9629],
        'PK' => [30.3753, 69.3451],
        'BD' => [23.6850, 90.3563],
        'CN' => [35.8617, 104.1954],
        'HK' => [22.3193, 114.1694],
        'MO' => [22.1987, 113.5439],
        'TW' => [23.6978, 120.9605],
        'JP' => [36.2048, 138.2529],
        'KR' => [35.9078, 127.7669],
        'SG' => [1.3521, 103.8198],
        'MY' => [4.2105, 101.9758],
        'TH' => [15.8700, 100.9925],
        'VN' => [14.0583, 108.2772],
        'PH' => [12.8797, 121.7740],
        'ID' => [-0.7893, 113.9213],
        'KH' => [12.5657, 104.9910],
        'MM' => [21.9162, 95.9560],
        'LA' => [19.8563, 102.4955],
        'AU' => [-25.2744, 133.7751],
        'NZ' => [-40.9006, 174.8860],
    ];

    /**
     * @var array<string, string>
     */
    private const COUNTRY_ALIASES = [
        'america' => 'US', 'usa' => 'US', 'us' => 'US', 'unitedstates' => 'US', '美国' => 'US', '美國' => 'US',
        'canada' => 'CA', 'ca' => 'CA', '加拿大' => 'CA',
        'mexico' => 'MX', 'mx' => 'MX', '墨西哥' => 'MX',
        'brazil' => 'BR', 'br' => 'BR', '巴西' => 'BR',
        'argentina' => 'AR', 'ar' => 'AR', '阿根廷' => 'AR',
        'chile' => 'CL', 'cl' => 'CL', '智利' => 'CL',
        'colombia' => 'CO', 'co' => 'CO', '哥伦比亚' => 'CO', '哥倫比亞' => 'CO',
        'britain' => 'GB', 'uk' => 'GB', 'gb' => 'GB', 'england' => 'GB', 'unitedkingdom' => 'GB', '英国' => 'GB', '英國' => 'GB',
        'ireland' => 'IE', 'ie' => 'IE', '爱尔兰' => 'IE', '愛爾蘭' => 'IE',
        'france' => 'FR', 'fr' => 'FR', '法国' => 'FR', '法國' => 'FR',
        'germany' => 'DE', 'de' => 'DE', 'deutschland' => 'DE', '德国' => 'DE', '德國' => 'DE',
        'netherlands' => 'NL', 'holland' => 'NL', 'nl' => 'NL', '荷兰' => 'NL', '荷蘭' => 'NL',
        'belgium' => 'BE', 'be' => 'BE', '比利时' => 'BE', '比利時' => 'BE',
        'luxembourg' => 'LU', 'lu' => 'LU', '卢森堡' => 'LU', '盧森堡' => 'LU',
        'switzerland' => 'CH', 'ch' => 'CH', '瑞士' => 'CH',
        'austria' => 'AT', 'at' => 'AT', '奥地利' => 'AT', '奧地利' => 'AT',
        'italy' => 'IT', 'it' => 'IT', '意大利' => 'IT', '義大利' => 'IT',
        'spain' => 'ES', 'es' => 'ES', '西班牙' => 'ES',
        'portugal' => 'PT', 'pt' => 'PT', '葡萄牙' => 'PT',
        'sweden' => 'SE', 'se' => 'SE', '瑞典' => 'SE',
        'norway' => 'NO', 'no' => 'NO', '挪威' => 'NO',
        'finland' => 'FI', 'fi' => 'FI', '芬兰' => 'FI', '芬蘭' => 'FI',
        'denmark' => 'DK', 'dk' => 'DK', '丹麦' => 'DK', '丹麥' => 'DK',
        'iceland' => 'IS', 'is' => 'IS', '冰岛' => 'IS', '冰島' => 'IS',
        'poland' => 'PL', 'pl' => 'PL', '波兰' => 'PL', '波蘭' => 'PL',
        'lithuania' => 'LT', 'lt' => 'LT', '立陶宛' => 'LT',
        'czech' => 'CZ', 'czechia' => 'CZ', 'cz' => 'CZ', '捷克' => 'CZ',
        'slovakia' => 'SK', 'sk' => 'SK', '斯洛伐克' => 'SK',
        'hungary' => 'HU', 'hu' => 'HU', '匈牙利' => 'HU',
        'romania' => 'RO', 'ro' => 'RO', '罗马尼亚' => 'RO', '羅馬尼亞' => 'RO',
        'bulgaria' => 'BG', 'bg' => 'BG', '保加利亚' => 'BG', '保加利亞' => 'BG',
        'moldova' => 'MD', 'md' => 'MD', '摩尔多瓦' => 'MD', '摩爾多瓦' => 'MD',
        'ukraine' => 'UA', 'ua' => 'UA', '乌克兰' => 'UA', '烏克蘭' => 'UA',
        'greece' => 'GR', 'gr' => 'GR', '希腊' => 'GR', '希臘' => 'GR',
        'turkey' => 'TR', 'turkiye' => 'TR', 'tr' => 'TR', '土耳其' => 'TR',
        'russia' => 'RU', 'ru' => 'RU', '俄罗斯' => 'RU', '俄羅斯' => 'RU',
        'kazakhstan' => 'KZ', 'kz' => 'KZ', '哈萨克斯坦' => 'KZ', '哈薩克斯坦' => 'KZ',
        'uae' => 'AE', 'emirates' => 'AE', 'unitedarabemirates' => 'AE', 'dubai' => 'AE', 'ae' => 'AE', '阿联酋' => 'AE', '迪拜' => 'AE',
        'israel' => 'IL', 'il' => 'IL', '以色列' => 'IL',
        'saudi' => 'SA', 'saudiarabia' => 'SA', 'sa' => 'SA', '沙特' => 'SA',
        'egypt' => 'EG', 'eg' => 'EG', '埃及' => 'EG',
        'southafrica' => 'ZA', 'za' => 'ZA', '南非' => 'ZA',
        'nigeria' => 'NG', 'ng' => 'NG', '尼日利亚' => 'NG', '尼日利亞' => 'NG',
        'india' => 'IN', 'in' => 'IN', '印度' => 'IN',
        'pakistan' => 'PK', 'pk' => 'PK', '巴基斯坦' => 'PK',
        'bangladesh' => 'BD', 'bd' => 'BD', '孟加拉' => 'BD',
        'china' => 'CN', 'cn' => 'CN', '中国' => 'CN', '中國' => 'CN',
        'hongkong' => 'HK', 'hk' => 'HK', '香港' => 'HK',
        'macau' => 'MO', 'macao' => 'MO', 'mo' => 'MO', '澳门' => 'MO', '澳門' => 'MO',
        'taiwan' => 'TW', 'tw' => 'TW', '台湾' => 'TW', '台灣' => 'TW',
        'japan' => 'JP', 'jp' => 'JP', '日本' => 'JP',
        'korea' => 'KR', 'southkorea' => 'KR', 'kr' => 'KR', '韩国' => 'KR', '韓國' => 'KR',
        'singapore' => 'SG', 'sg' => 'SG', '新加坡' => 'SG', '狮城' => 'SG', '獅城' => 'SG',
        'malaysia' => 'MY', 'my' => 'MY', '马来西亚' => 'MY', '馬來西亞' => 'MY',
        'thailand' => 'TH', 'th' => 'TH', '泰国' => 'TH', '泰國' => 'TH',
        'vietnam' => 'VN', 'vn' => 'VN', '越南' => 'VN',
        'philippines' => 'PH', 'ph' => 'PH', '菲律宾' => 'PH', '菲律賓' => 'PH',
        'indonesia' => 'ID', 'id' => 'ID', '印尼' => 'ID', '印度尼西亚' => 'ID', '印度尼西亞' => 'ID',
        'cambodia' => 'KH', 'kh' => 'KH', '柬埔寨' => 'KH',
        'myanmar' => 'MM', 'mm' => 'MM', '缅甸' => 'MM', '緬甸' => 'MM',
        'laos' => 'LA', 'la' => 'LA', '老挝' => 'LA', '老撾' => 'LA',
        'australia' => 'AU', 'au' => 'AU', '澳大利亚' => 'AU', '澳洲' => 'AU',
        'newzealand' => 'NZ', 'nz' => 'NZ', '新西兰' => 'NZ', '紐西蘭' => 'NZ',
    ];

    /**
     * Convert a 2-character Unicode regional indicator flag emoji into an ISO 3166-1 alpha-2 code.
     */
    private static function flagEmojiToIsoCode(string $flag): string
    {
        $c1 = mb_substr($flag, 0, 1, 'UTF-8');
        $c2 = mb_substr($flag, 1, 1, 'UTF-8');
        if ($c1 === '' || $c2 === '') {
            return '';
        }

        $o1 = mb_ord($c1, 'UTF-8');
        $o2 = mb_ord($c2, 'UTF-8');
        if ($o1 < 0x1F1E6 || $o1 > 0x1F1FF || $o2 < 0x1F1E6 || $o2 > 0x1F1FF) {
            return '';
        }

        $code = chr($o1 - 0x1F1E6 + 65) . chr($o2 - 0x1F1E6 + 65);

        return $code === 'UK' ? 'GB' : $code;
    }

    /**
     * Extract country/region metadata from the leading token or flag emoji of a node name.
     *
     * @return array{key: string, code: string, label: string, coords: array{0: float, 1: float}|null}
     */
    public static function resolveNodeCountry(string $name): array
    {
        $trimmed = trim($name);

        // Match formats like "US🇺🇸XB BUF|..." or "LA🇺🇸" where a 2-letter ISO code precedes a flag emoji
        if (preg_match('/^[\s\[\(【|\/\-_]*([A-Za-z]{2})([\x{1F1E6}-\x{1F1FF}]{2})/u', $trimmed, $mPrefix)) {
            $prefixIso = strtoupper($mPrefix[1]);
            if ($prefixIso === 'UK') {
                $prefixIso = 'GB';
            }
            $flagIso = self::flagEmojiToIsoCode($mPrefix[2]);
            $resolvedIso = $flagIso !== '' ? $flagIso : (isset(self::COUNTRY_COORDS[$prefixIso]) ? $prefixIso : '');
            if ($resolvedIso !== '') {
                return [
                    'key' => $resolvedIso,
                    'code' => $resolvedIso,
                    'label' => $resolvedIso,
                    'coords' => self::COUNTRY_COORDS[$resolvedIso] ?? null,
                ];
            }
        }

        if (! preg_match('/^[\s\[\(【|\/\-_]*(?:[\x{1F1E6}-\x{1F1FF}]{2}\s*)*([^\s|\[\]()【】\/\-_]+)(?:[\s]+([^\s|\[\]()【】\/\-_]+))?/u', $trimmed, $m)) {
            return ['key' => 'OTHER', 'code' => '', 'label' => 'Other', 'coords' => null];
        }

        $w1 = $m[1];
        $w2 = $m[2] ?? '';
        $twoWordKey = $w2 !== '' ? mb_strtolower($w1 . $w2, 'UTF-8') : '';
        $oneWordKey = mb_strtolower($w1, 'UTF-8');

        $code = '';
        $label = $w1;
        if ($twoWordKey !== '' && isset(self::COUNTRY_ALIASES[$twoWordKey])) {
            $code = self::COUNTRY_ALIASES[$twoWordKey];
            $label = $w1 . ' ' . $w2;
        } elseif (isset(self::COUNTRY_ALIASES[$oneWordKey])) {
            $code = self::COUNTRY_ALIASES[$oneWordKey];
        }

        if ($code !== '') {
            return [
                'key' => $code,
                'code' => $code,
                'label' => $label,
                'coords' => self::COUNTRY_COORDS[$code] ?? null,
            ];
        }

        if (preg_match('/([\x{1F1E6}-\x{1F1FF}]{2})/u', $trimmed, $mFlag)) {
            $flagCode = self::flagEmojiToIsoCode($mFlag[1]);
            if ($flagCode !== '') {
                return [
                    'key' => $flagCode,
                    'code' => $flagCode,
                    'label' => $flagCode,
                    'coords' => self::COUNTRY_COORDS[$flagCode] ?? null,
                ];
            }
        }

        if (preg_match('/^([A-Za-z]{2})\d/u', $w1, $mNum)) {
            $numPrefixKey = strtolower($mNum[1]);
            if (isset(self::COUNTRY_ALIASES[$numPrefixKey])) {
                $code = self::COUNTRY_ALIASES[$numPrefixKey];
                return [
                    'key' => $code,
                    'code' => $code,
                    'label' => $code,
                    'coords' => self::COUNTRY_COORDS[$code] ?? null,
                ];
            }
        }

        return [
            'key' => 'NAME:' . $oneWordKey,
            'code' => '',
            'label' => $label,
            'coords' => null,
        ];
    }

    /**
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $locale = I18n::getCurrentLocale($this->user);
        $nodes = Subscribe::getUserNodes($this->user, true);
        $node_list = [];
        $country_stats = [];
        $ipv6Snapshot = null;
        $ipv6TodayCounts = null;
        $missingIpv6Rows = [];
        $userId = (int) $this->user->id;

        foreach ($nodes as $node) {
            $country = self::resolveNodeCountry((string) $node->name);
            $countryKey = $country['key'];

            if (! isset($country_stats[$countryKey])) {
                $country_stats[$countryKey] = [
                    'key' => $countryKey,
                    'code' => $country['code'],
                    'label' => $country['label'],
                    'coords' => $country['coords'],
                    'count' => 0,
                ];
            }
            $country_stats[$countryKey]['count']++;

            $userIpv6 = '';
            $userIpv6Head = '';
            $userIpv6Tail = '';
            $userIpv6PrefixBits = '';
            $userIpv6Status = UserIPv6::STATUS_UNKNOWN;
            $userIpv6Epoch = 0;
            $userIpv6TodayUsed = 0;
            if (
                ($node->user_ipv6_prefix ?? '') !== ''
                && ($node->password ?? '') !== ''
                && $userId > 0
                && ((int) $this->user->is_admin === 1 || (int) $this->user->class >= (int) $node->node_class)
            ) {
                $parsedPrefix = UserIPv6::parsePrefix((string) $node->user_ipv6_prefix);
                if ($parsedPrefix !== null) {
                    $ipv6Snapshot ??= UserIPv6::getUserNodesSnapshot($userId);
                    $ipv6TodayCounts ??= UserIPv6::getUserTodayRotateCounts($userId);
                    $nodeId = (int) $node->id;
                    $epoch = (int) ($ipv6Snapshot['epochs'][$nodeId] ?? 0);
                    $expectedIp = UserIPv6::deriveUserIPv6($parsedPrefix['cidr'], (string) $node->password, $userId, $epoch);
                    $activeRow = $ipv6Snapshot['active'][$nodeId] ?? null;
                    if (
                        ! ($activeRow instanceof NodeUserIPv6Allocation)
                        || (int) $activeRow->ipv6_epoch !== $epoch
                        || $activeRow->ip !== $expectedIp
                    ) {
                        $missingIpv6Rows[] = [
                            'node_id' => $nodeId,
                            'user_id' => $userId,
                            'ipv6_epoch' => $epoch,
                            'ip' => $expectedIp,
                            'active' => 1,
                            'rotated_at' => 0,
                            'created_at' => 0,
                            'updated_at' => 0,
                        ];
                    }

                    $userIpv6PrefixBits = (string) $parsedPrefix['bits'];
                    $userIpv6Status = (int) ($node->user_ipv6_status ?? UserIPv6::STATUS_UNKNOWN);
                    $userIpv6 = $expectedIp;
                    $userIpv6Epoch = $epoch;
                    $userIpv6TodayUsed = (int) ($ipv6TodayCounts[$nodeId] ?? 0);
                    [$userIpv6Head, $userIpv6Tail] = self::splitIpv6Display($userIpv6, $userIpv6PrefixBits);
                }
            }

            $node_list[] = [
                'id' => $node->id,
                'name' => $node->name,
                'class' => (int) $node->node_class,
                'country_key' => $countryKey,
                'country_label' => $country['label'],
                'color' => $node->color,
                'connection_type' => $node->connection_type,
                'sort' => $node->sort(),
                'online_user' => $node->online_user,
                'online' => $node->getNodeOnlineStatus(),
                'traffic_rate' => $node->traffic_rate,
                'is_dynamic_rate' => $node->is_dynamic_rate,
                'node_bandwidth' => Tools::autoBytes($node->node_bandwidth),
                'node_bandwidth_limit' => $node->node_bandwidth_limit === 0 ? I18n::trans('user.unlimited', $locale) :
                    Tools::autoBytes($node->node_bandwidth_limit),
                'user_ipv6' => $userIpv6,
                'user_ipv6_head' => $userIpv6Head,
                'user_ipv6_tail' => $userIpv6Tail,
                'user_ipv6_prefix_bits' => $userIpv6PrefixBits,
                'user_ipv6_status' => $userIpv6Status,
                'user_ipv6_epoch' => $userIpv6Epoch,
                'user_ipv6_today_used' => $userIpv6TodayUsed,
            ];
        }

        if ($missingIpv6Rows !== []) {
            $now = time();
            $targetNodeIds = array_values(array_unique(array_map(
                static fn (array $row): int => (int) $row['node_id'],
                $missingIpv6Rows
            )));
            sort($targetNodeIds);

            $connection = (new NodeUserIPv6Allocation())->getConnection();
            $connection->transaction(static function () use ($userId, $targetNodeIds, $now): void {
                $lockedNodes = Node::whereIn('id', $targetNodeIds)
                    ->orderBy('id')
                    ->lockForUpdate()
                    ->get()
                    ->keyBy('id');

                $lockedRows = NodeUserIPv6Allocation::where('user_id', $userId)
                    ->whereIn('node_id', $targetNodeIds)
                    ->lockForUpdate()
                    ->get();

                $maxEpochs = [];
                $activeByNode = [];
                foreach ($lockedRows as $row) {
                    $nid = (int) $row->node_id;
                    $ep = (int) $row->ipv6_epoch;
                    if (! isset($maxEpochs[$nid]) || $ep > $maxEpochs[$nid]) {
                        $maxEpochs[$nid] = $ep;
                    }
                    if ((int) $row->active === 1) {
                        $activeByNode[$nid][] = $row;
                    }
                }

                $toDeactivate = [];
                $toInsert = [];
                foreach ($targetNodeIds as $nid) {
                    $lockedNode = $lockedNodes->get($nid);
                    if ($lockedNode === null || ($lockedNode->password ?? '') === '') {
                        continue;
                    }
                    $parsed = UserIPv6::parsePrefix((string) ($lockedNode->user_ipv6_prefix ?? ''));
                    if ($parsed === null) {
                        continue;
                    }
                    $epoch = (int) ($maxEpochs[$nid] ?? 0);
                    $expectedIp = UserIPv6::deriveUserIPv6($parsed['cidr'], (string) $lockedNode->password, $userId, $epoch);
                    $actives = $activeByNode[$nid] ?? [];
                    $keptValid = false;
                    foreach ($actives as $activeRow) {
                        if (! $keptValid && (int) $activeRow->ipv6_epoch === $epoch && $activeRow->ip === $expectedIp) {
                            $keptValid = true;
                        } else {
                            $toDeactivate[] = (int) $activeRow->id;
                        }
                    }
                    if (! $keptValid) {
                        $toInsert[] = [
                            'node_id' => $nid,
                            'user_id' => $userId,
                            'ipv6_epoch' => $epoch,
                            'ip' => $expectedIp,
                            'active' => 1,
                            'rotated_at' => 0,
                            'created_at' => $now,
                            'updated_at' => $now,
                        ];
                    }
                }

                foreach (array_chunk($toDeactivate, 500) as $chunk) {
                    NodeUserIPv6Allocation::whereIn('id', $chunk)->update([
                        'active' => 0,
                        'updated_at' => $now,
                    ]);
                }
                foreach (array_chunk($toInsert, 500) as $chunk) {
                    NodeUserIPv6Allocation::insert($chunk);
                }
            });
        }

        $map_countries = array_values($country_stats);
        usort($map_countries, static function (array $a, array $b): int {
            $cmp = $b['count'] <=> $a['count'];
            return $cmp !== 0 ? $cmp : strcmp($a['label'], $b['label']);
        });

        usort($node_list, function ($a, $b) {
            return $a['class'] <=> $b['class'];
        });

        $grouped = [];
        foreach ($node_list as $node) {
            $grouped[$node['class']][] = $node;
        }
        ksort($grouped, SORT_NUMERIC);

        $userClass = (int) $this->user->class;
        $server_groups = [];
        foreach ($grouped as $class => $group_nodes) {
            $classInt = (int) $class;
            $server_groups[] = [
                'class' => $classInt,
                'count' => count($group_nodes),
                'collapsed' => $userClass < $classInt,
                'nodes' => $group_nodes,
            ];
        }

        return $response->write(
            $this->view()
                ->assign('servers', $node_list)
                ->assign('server_groups', $server_groups)
                ->assign('total_server_count', count($node_list))
                ->assign('map_countries', $map_countries)
                ->assign('map_countries_json', json_encode($map_countries, JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT))
                ->assign('ipv6_rotate_cooldown', UserIPv6::getCooldownSeconds())
                ->assign('ipv6_rotate_daily_limit', UserIPv6::getDailyLimit())
                ->fetch('user/server.tpl')
        );
    }

    /**
     * Split an IPv6 string before its last 3 colon-separated segments so CSS middle-ellipsis preserves ":xxx:xxx:xxx/bits".
     *
     * @return array{0: string, 1: string}
     */
    private static function splitIpv6Display(string $ip, string $prefixBits = ''): array
    {
        $suffix = $prefixBits !== '' ? '/' . $prefixBits : '';
        if (substr_count($ip, ':') < 4) {
            return [$ip, $suffix];
        }

        $pos = strlen($ip);
        for ($i = 0; $i < 3; $i++) {
            $found = strrpos(substr($ip, 0, $pos), ':');
            if ($found === false) {
                return [$ip, $suffix];
            }
            $pos = $found;
        }

        return [substr($ip, 0, $pos), substr($ip, $pos) . $suffix];
    }

    /**
     * Rotate a user's dedicated outbound IPv6 on a single node.
     */
    public function rotateIpv6(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $locale = I18n::getCurrentLocale($this->user);
        $nodeId = (int) ($args['id'] ?? 0);
        $node = $nodeId > 0 ? Node::find($nodeId) : null;

        if ($node === null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.server_rotate_ipv6_unavailable', $locale),
            ]);
        }

        $result = UserIPv6::rotateUserIp($node, $this->user);

        return match ($result['code']) {
            'ok' => $response->withJson([
                'ret' => 1,
                'msg' => I18n::trans('user.server_rotate_ipv6_success', $locale, [
                    'ip' => $result['ip'],
                ]),
                'ip' => $result['ip'],
                'ipv6_epoch' => $result['epoch'],
                'today_used' => $result['today_used'],
            ]),
            'cooldown' => $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.server_rotate_ipv6_cooldown', $locale, [
                    'seconds' => $result['retry_after'],
                ]),
                'retry_after' => $result['retry_after'],
            ]),
            'daily_limit' => $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.server_rotate_ipv6_daily_limit', $locale, [
                    'limit' => $result['limit'],
                ]),
                'limit' => $result['limit'],
            ]),
            default => $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.server_rotate_ipv6_unavailable', $locale),
            ]),
        };
    }
}
