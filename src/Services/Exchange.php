<?php

declare(strict_types=1);

namespace App\Services;

use GuzzleHttp\Client;
use GuzzleHttp\Exception\GuzzleException;
use RedisException;
use RuntimeException;
use function is_array;
use function is_numeric;
use function json_decode;
use function round;
use function strtoupper;
use function trim;

final class Exchange
{
    /**
     * @throws GuzzleException
     * @throws RedisException
     * @throws RuntimeException
     */
    public function exchange(float $amount, string $from, string $to): float
    {
        return round($amount * $this->getExchangeRate($from, $to), 2);
    }

    /**
     * @throws GuzzleException
     * @throws RedisException
     * @throws RuntimeException
     */
    public function getExchangeRate(string $from, string $to): float
    {
        $from = strtoupper(trim($from));
        $to = strtoupper(trim($to));
        if ($from === $to) {
            return 1.0;
        }
        $redis = (new Cache())->initRedis();
        $cacheKey = 'exchange_rate:' . $from . '_' . $to;
        $rate = $redis->get($cacheKey);

        if (! $rate || ! is_numeric($rate) || (float) $rate <= 0.0) {
            $client = new Client([
                'timeout' => 10,
                'connect_timeout' => 5,
            ]);
            $response = $client->get('https://cdn.moneyconvert.net/api/latest.json');
            $data = json_decode($response->getBody()->getContents(), true);
            if (! is_array($data) || ! is_array($data['rates'] ?? null)) {
                throw new RuntimeException('Invalid exchange rate response payload.');
            }

            $fromRate = $data['rates'][$from] ?? null;
            $toRate = $data['rates'][$to] ?? null;
            if (! is_numeric($fromRate) || ! is_numeric($toRate) || (float) $fromRate <= 0.0 || (float) $toRate <= 0.0) {
                throw new RuntimeException("Invalid exchange rate for {$from} -> {$to}.");
            }

            $rate = (float) $toRate / (float) $fromRate;
            $redis->setex($cacheKey, 3600, (string) $rate);
        }

        return (float) $rate;
    }
}
