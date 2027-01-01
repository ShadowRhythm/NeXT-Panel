<?php

declare(strict_types=1);

namespace App\Services\Subscribe;

use App\Controllers\User\ServerController;
use App\Models\Config;
use App\Services\I18n;
use Illuminate\Support\Collection;
use Stringable;
use function abs;
use function array_keys;
use function array_unique;
use function array_values;
use function count;
use function explode;
use function implode;
use function in_array;
use function is_array;
use function is_numeric;
use function is_string;
use function mb_chr;
use function min;
use function number_format;
use function ord;
use function preg_match;
use function rtrim;
use function sort;
use function strlen;
use function strtolower;
use function trim;
use function usort;

final class Only implements Stringable
{
    private const MAX_LENGTH = 500;
    private const NOTHING = '-';
    private const RATE_PATTERN = '\d{1,3}(?:\.\d{1,6})?';

    /**
     * @param list<string> $regions
     */
    private function __construct(
        public readonly array $regions = [],
        public readonly ?float $rate = null,
        private readonly bool $isNothing = false
    ) {
    }

    public function __toString(): string
    {
        return $this->toParam();
    }

    public static function of(mixed $value): self
    {
        $given = is_array($value) ? array_values($value) : [$value ?? ''];
        $strings = [];
        foreach ($given as $item) {
            if (! is_string($item)) {
                return new self([], null, true);
            }
            $trimmed = trim($item);
            if ($trimmed !== '') {
                $strings[] = $trimmed;
            }
        }

        $text = implode('-', $strings);
        if (strlen($text) > self::MAX_LENGTH) {
            return new self([], null, true);
        }

        if ($text === '') {
            return new self();
        }

        $words = array_unique(explode('-', $text));
        $regions = [];
        $rates = [];
        $isNothing = false;

        foreach ($words as $word) {
            if (preg_match('/^[A-Z]{2}$/D', $word) === 1) {
                $regions[] = $word;
            } elseif (preg_match('/^(' . self::RATE_PATTERN . ')x$/D', $word, $match) === 1) {
                $rates[] = (float) $match[1];
            } else {
                $isNothing = true;
            }
        }

        sort($regions);

        return new self($regions, $rates === [] ? null : min($rates), $isNothing);
    }

    public function isAll(): bool
    {
        return ! $this->isNothing && $this->regions === [] && $this->rate === null;
    }

    public function isNothing(): bool
    {
        return $this->isNothing;
    }

    public function toParam(): string
    {
        if ($this->isNothing) {
            return self::NOTHING;
        }

        $parts = $this->regions;
        if ($this->rate !== null) {
            $parts[] = self::formatRate($this->rate) . 'x';
        }

        return implode('-', $parts);
    }

    public function querySuffix(): string
    {
        $param = $this->toParam();

        return $param === '' ? '' : '?only=' . $param;
    }

    public function matches(object $node): bool
    {
        if ($this->isNothing) {
            return false;
        }

        if ($this->rate !== null) {
            $rate = (float) ($node->traffic_rate ?? 1);
            if ($rate > $this->rate + 0.000001) {
                return false;
            }
        }

        if ($this->regions !== []) {
            $code = (string) (ServerController::resolveNodeCountry((string) ($node->name ?? ''))['code'] ?? '');
            if ($code === '' || ! in_array($code, $this->regions, true)) {
                return false;
            }
        }

        return true;
    }

    /**
     * Build template-friendly summary for node_choice.tpl.
     *
     * @param Collection<int, object> $nodes
     * @return array<string, mixed>
     */
    public function buildSummary(Collection $nodes): array
    {
        $rawDailyRate = trim((string) Config::obtain('subscribe_daily_rate'));
        $dailyRate = ($rawDailyRate !== '' && is_numeric($rawDailyRate)) ? (float) $rawDailyRate : 1.0;
        $dailyEnabled = $dailyRate > 0.0;
        $dailyKey = $dailyEnabled ? self::formatRate($dailyRate) : '';

        $total = $nodes->count();
        $regionMap = [];
        $rateCounts = [];
        $buckets = [];
        $dailyCount = 0;
        $hasHighRates = false;
        $chosenCount = 0;

        foreach ($nodes as $node) {
            $rate = (float) ($node->traffic_rate ?? 1);
            $rateKey = self::formatRate($rate);
            $rateCounts[$rateKey] = ($rateCounts[$rateKey] ?? 0) + 1;
            if ($dailyEnabled) {
                if ($rate <= $dailyRate + 0.000001) {
                    $dailyCount++;
                } else {
                    $hasHighRates = true;
                }
            }

            $country = ServerController::resolveNodeCountry((string) ($node->name ?? ''));
            $code = (string) ($country['code'] ?? '');
            $name = (string) ($country['label'] ?? $code);
            $validCode = ($code !== '' && preg_match('/^[A-Z]{2}$/D', $code) === 1) ? $code : '';
            if ($validCode !== '') {
                if (! isset($regionMap[$validCode])) {
                    $regionMap[$validCode] = [
                        'value' => $validCode,
                        'code_lower' => strtolower($validCode),
                        'flag' => self::countryCodeToFlagEmoji($validCode),
                        'text' => $name !== '' ? $name : $validCode,
                        'count' => 0,
                        'is_chosen' => in_array($validCode, $this->regions, true),
                    ];
                }
                $regionMap[$validCode]['count']++;
            }

            $bucketKey = $validCode . '|' . $rateKey;
            if (! isset($buckets[$bucketKey])) {
                $buckets[$bucketKey] = [
                    'c' => $validCode,
                    'r' => $rate,
                    'n' => 0,
                ];
            }
            $buckets[$bucketKey]['n']++;

            if ($this->matches($node)) {
                $chosenCount++;
            }
        }

        $regions = array_values($regionMap);
        usort($regions, static function (array $a, array $b): int {
            $cmp = $b['count'] <=> $a['count'];
            return $cmp !== 0 ? $cmp : ($a['value'] <=> $b['value']);
        });

        // Build cumulative "≤ Xx" options sorted ascending
        $rateThresholds = [];
        foreach (array_keys($rateCounts) as $rk) {
            $rateThresholds[] = (float) $rk;
        }
        sort($rateThresholds);
        $rates = [];
        if (count($rateThresholds) > 1) {
            $cumulative = 0;
            foreach ($rateThresholds as $threshold) {
                $key = self::formatRate($threshold);
                $cumulative += $rateCounts[$key];
                $rates[] = [
                    'value' => $key . 'x',
                    'text' => '≤ ' . $key . 'x',
                    'count' => $cumulative,
                    'is_chosen' => $this->rate !== null && abs($this->rate - $threshold) < 0.000001,
                ];
            }
        }

        $isDailyChosen = $dailyEnabled
            && ! $this->isNothing
            && $this->regions === []
            && $this->rate !== null
            && abs($this->rate - $dailyRate) < 0.000001;

        $daily = ($dailyEnabled && $hasHighRates && $dailyCount > 0 && $dailyCount < $total)
            ? [
                'value' => $dailyKey . 'x',
                'text' => '≤ ' . $dailyKey . 'x',
                'count' => $dailyCount,
                'is_chosen' => $isDailyChosen,
            ]
            : null;

        $regionSep = I18n::trans('user.node_choice_region_sep');
        $labelSep = I18n::trans('user.node_choice_label_sep');

        $labelParts = [];
        if ($this->regions !== []) {
            $regionNames = [];
            foreach ($this->regions as $code) {
                $regionNames[] = $regionMap[$code]['text'] ?? $code;
            }
            $labelParts[] = implode($regionSep, $regionNames);
        }
        if ($this->rate !== null) {
            $labelParts[] = '≤ ' . self::formatRate($this->rate) . 'x';
        }

        return [
            'is_shown' => $total > 0 && (count($regions) > 1 || count($rates) > 1),
            'is_all' => $this->isAll(),
            'is_empty' => $this->isNothing || (! $this->isAll() && $chosenCount === 0),
            'is_picked' => ! $this->isAll() && ! $isDailyChosen && ! $this->isNothing,
            'total' => $total,
            'chosen_count' => $chosenCount,
            'daily' => $daily,
            'daily_rate' => $dailyEnabled ? $dailyRate : null,
            'regions' => $regions,
            'rates' => $rates,
            'buckets' => array_values($buckets),
            'has_high_rates' => $hasHighRates,
            'label' => implode($labelSep, $labelParts),
            'param' => $this->toParam(),
            'suffix' => $this->querySuffix(),
            'i18n' => [
                'empty' => I18n::trans('user.node_choice_empty'),
                'empty_short' => I18n::trans('user.node_choice_empty_short'),
                'back_to_all' => I18n::trans('user.node_choice_back_to_all'),
                'status' => I18n::trans('user.node_choice_status'),
                'status_short' => I18n::trans('user.node_choice_status_short'),
                'few_hint' => I18n::trans('user.node_choice_few_hint'),
                'label_sep' => $labelSep,
                'region_sep' => $regionSep,
            ],
        ];
    }

    private static function countryCodeToFlagEmoji(string $code): string
    {
        if (preg_match('/^[A-Z]{2}$/D', $code) !== 1) {
            return '';
        }

        return mb_chr(0x1F1E6 + (ord($code[0]) - 65), 'UTF-8')
            . mb_chr(0x1F1E6 + (ord($code[1]) - 65), 'UTF-8');
    }

    private static function formatRate(float $rate): string
    {
        $str = number_format($rate, 6, '.', '');
        $str = rtrim($str, '0');
        $str = rtrim($str, '.');

        return $str === '' ? '0' : $str;
    }
}
