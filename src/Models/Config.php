<?php

declare(strict_types=1);

namespace App\Models;

use App\Services\Cache;
use Illuminate\Database\Query\Builder;
use Illuminate\Database\QueryException;
use function array_key_exists;
use function array_values;
use function defined;
use function dirname;
use function file_exists;
use function file_get_contents;
use function in_array;
use function is_array;
use function is_bool;
use function json_decode;
use function json_encode;
use function preg_match;
use function preg_split;
use function rtrim;
use function trim;
use const JSON_UNESCAPED_SLASHES;
use const JSON_UNESCAPED_UNICODE;

/**
 * @property int    $id
 * @property string $item
 * @property string $value
 * @property string $class
 * @property string $is_public
 * @property string $type
 * @property string $default
 * @property string $mark
 *
 * @mixin Builder
 */
final class Config extends Model
{
    protected $connection = 'default';
    protected $table = 'config';

    private static array $cache = [];
    private static array $rawCache = [];
    private static ?array $settingsJsonCache = null;

    public static function parseArrayValue(mixed $value): array
    {
        if (is_array($value)) {
            return array_values($value);
        }

        if ($value === null || $value === '') {
            return [];
        }

        $str = trim((string) $value);
        if ($str === '' || $str === '[]') {
            return [];
        }

        $decoded = json_decode($str, true);
        if (is_array($decoded)) {
            return array_values($decoded);
        }

        if (preg_match('/^array\s*\((.*)\)$/is', $str, $matches)) {
            $str = $matches[1];
        }

        $parts = preg_split('/[,，\r\n]+/u', $str);
        if ($parts === false) {
            return [];
        }

        $result = [];
        foreach ($parts as $part) {
            $cleaned = trim(trim($part), "'\"");
            if ($cleaned !== '') {
                $result[] = $cleaned;
            }
        }

        return $result;
    }

    private static function getJsonSettings(): array
    {
        if (self::$settingsJsonCache !== null) {
            return self::$settingsJsonCache;
        }

        $basePath = defined('BASE_PATH') ? BASE_PATH : dirname(__DIR__, 2);
        $filePath = $basePath . '/config/settings.json';
        if (file_exists($filePath)) {
            $content = file_get_contents($filePath);
            $decoded = json_decode((string) $content, true);
            if (is_array($decoded)) {
                return self::$settingsJsonCache = $decoded;
            }
        }

        return self::$settingsJsonCache = [];
    }

    private static function findDefaultConfig(string $item): ?array
    {
        foreach (self::getJsonSettings() as $setting) {
            if (($setting['item'] ?? '') === $item) {
                return $setting;
            }
        }

        return null;
    }

    public static function obtain($item): bool|int|array|string
    {
        if (array_key_exists($item, self::$cache)) {
            return self::$cache[$item];
        }

        $cacheKey = 'config_' . $item;
        $cached = Cache::get($cacheKey);
        if ($cached !== null) {
            self::$cache[$item] = $cached;
            return $cached;
        }

        $config = (new Config())->where('item', $item)->first();

        if ($config === null) {
            $default = self::findDefaultConfig($item);
            if ($default !== null) {
                $type = $default['type'] ?? 'string';
                $defaultVal = $default['default'] ?? $default['value'] ?? '';
                $val = match ($type) {
                    'bool' => (bool) $defaultVal,
                    'int' => (int) $defaultVal,
                    'array' => self::parseArrayValue($defaultVal),
                    default => (string) $defaultVal,
                };
            } else {
                $val = '';
            }

            self::$cache[$item] = $val;
            Cache::set($cacheKey, $val, 300);
            return $val;
        }

        $val = match ($config->type) {
            'bool' => (bool) $config->value,
            'int' => (int) $config->value,
            'array' => self::parseArrayValue($config->value),
            default => (string) ($config->value ?? ''),
        };

        self::$cache[$item] = $val;
        Cache::set($cacheKey, $val, 300);

        return $val;
    }

    /**
     * Read a config item from DB when explicitly saved; otherwise fall back to $_ENV[$envKey] or $fallback.
     */
    public static function obtainOrEnv(
        string $item,
        string $envKey,
        bool|int|array|string $fallback
    ): bool|int|array|string {
        $present = null;
        if (array_key_exists($item, self::$rawCache)) {
            $present = self::$rawCache[$item];
        } else {
            $cached = Cache::get('config_raw_' . $item);
            if (is_array($cached)) {
                $present = $cached;
                self::$rawCache[$item] = $present;
            } else {
                $config = (new Config())->where('item', $item)->first();
                if ($config !== null) {
                    $val = match ($config->type) {
                        'bool' => (bool) $config->value,
                        'int' => (int) $config->value,
                        'array' => self::parseArrayValue($config->value),
                        default => (string) ($config->value ?? ''),
                    };
                    $present = ['found' => true, 'val' => $val];
                } else {
                    $present = ['found' => false];
                }
                self::$rawCache[$item] = $present;
                Cache::set('config_raw_' . $item, $present, 300);
            }
        }

        if (($present['found'] ?? false) === true) {
            $val = $present['val'];
            if (is_bool($fallback) || $val !== '') {
                return $val;
            }
        }

        if (array_key_exists($envKey, $_ENV)) {
            $envVal = $_ENV[$envKey];
            if (is_bool($fallback)) {
                return (bool) $envVal;
            }
            if (is_int($fallback)) {
                return (int) $envVal;
            }
            if (is_array($fallback)) {
                return self::parseArrayValue($envVal);
            }
            $strVal = trim((string) $envVal);
            if ($strVal !== '') {
                return $strVal;
            }
        }

        return $fallback;
    }

    public static function getAppName(): string
    {
        return (string) self::obtainOrEnv('appName', 'appName', 'SSPanel-UIM');
    }

    public static function getSubUrl(): string
    {
        $url = trim((string) self::obtain('sub_url'));
        if ($url === '') {
            $url = trim((string) ($_ENV['subUrl'] ?? $_ENV['baseUrl'] ?? ''));
        }

        return rtrim($url, '/');
    }

    public static function getClass($class): array
    {
        $configs = [];
        $all_configs = (new Config())->where('class', $class)->get();

        foreach ($all_configs as $config) {
            $configs[$config->item] = match ($config->type) {
                'bool' => (bool) $config->value,
                'int' => (int) $config->value,
                'array' => self::parseArrayValue($config->value),
                default => (string) ($config->value ?? ''),
            };
        }

        foreach (self::getJsonSettings() as $setting) {
            $item = $setting['item'] ?? '';
            if (($setting['class'] ?? '') === $class && $item !== '' && ! array_key_exists($item, $configs)) {
                $type = $setting['type'] ?? 'string';
                $default = $setting['default'] ?? $setting['value'] ?? '';
                $configs[$item] = match ($type) {
                    'bool' => (bool) $default,
                    'int' => (int) $default,
                    'array' => self::parseArrayValue($default),
                    default => (string) $default,
                };
            }
        }

        return $configs;
    }

    public static function getItemListByClass($class): array
    {
        $items = [];
        $all_configs = (new Config())->where('class', $class)->get();

        foreach ($all_configs as $config) {
            $items[] = $config->item;
        }

        foreach (self::getJsonSettings() as $setting) {
            if (($setting['class'] ?? '') === $class && ! in_array($setting['item'], $items, true)) {
                $items[] = $setting['item'];
            }
        }

        return $items;
    }

    public static function getPublicConfig(): array
    {
        $cached = Cache::get('config_public');
        if (is_array($cached)) {
            return $cached;
        }

        $configs = [];
        $all_configs = (new Config())->where('is_public', '1')->get();

        foreach ($all_configs as $config) {
            $configs[$config->item] = match ($config->type) {
                'bool' => (bool) $config->value,
                'int' => (int) $config->value,
                'array' => self::parseArrayValue($config->value),
                default => (string) ($config->value ?? ''),
            };
        }

        Cache::set('config_public', $configs, 300);

        return $configs;
    }

    public static function set(string $item, mixed $value): bool
    {
        $config = (new Config())->where('item', $item)->first();

        if ($config === null) {
            $default = self::findDefaultConfig($item);
            $config = new Config();
            $config->item = $item;
            $config->class = (string) ($default['class'] ?? 'system');
            $config->is_public = (int) ($default['is_public'] ?? 0);
            $config->type = (string) ($default['type'] ?? (is_array($value) ? 'array' : 'string'));
            $config->default = (string) ($default['default'] ?? '');
            $config->mark = (string) ($default['mark'] ?? '');
        }

        if ($config->type === 'array') {
            $parsed = self::parseArrayValue($value);
            $config->value = json_encode($parsed, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
        } elseif ($config->type === 'bool') {
            $config->value = (bool) $value ? '1' : '0';
        } elseif ($config->type === 'int') {
            $config->value = (string) (int) $value;
        } else {
            $config->value = (string) ($value ?? '');
        }

        try {
            $config->save();
            unset(self::$cache[$item], self::$rawCache[$item]);
            Cache::forget('config_' . $item);
            Cache::forget('config_raw_' . $item);
            Cache::forget('config_public');
        } catch (QueryException $e) {
            return false;
        }

        return true;
    }

    public static function clearCache(): void
    {
        self::$cache = [];
        self::$rawCache = [];
        self::$settingsJsonCache = null;
        Cache::forget('config_public');
    }
}
