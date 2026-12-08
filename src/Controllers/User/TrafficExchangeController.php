<?php

declare(strict_types=1);

namespace App\Controllers\User;

use App\Controllers\BaseController;
use App\Models\Config;
use App\Models\UserTrafficExchangeLog;
use App\Services\I18n;
use App\Services\TrafficExchange;
use App\Utils\Tools;
use Exception;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function array_values;
use function filter_var;
use function is_array;
use function json_decode;
use function json_encode;
use function trim;
use const FILTER_VALIDATE_INT;
use const JSON_UNESCAPED_UNICODE;

final class TrafficExchangeController extends BaseController
{
    /**
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $locale = I18n::getCurrentLocale($this->user);
        $state = TrafficExchange::getStatusForUser($this->user);
        $config = $state['config'];
        $eligibility = $state['eligibility'];
        $enabled = (bool) $eligibility['enabled'];
        $reason = $eligibility['reason_key'] !== null
            ? I18n::trans(
                (string) $eligibility['reason_key'],
                $locale,
                $eligibility['reason_params']
            )
            : '';

        $logs = [];
        if ($enabled) {
            $rawLogs = UserTrafficExchangeLog::where('user_id', (int) $this->user->id)
                ->orderBy('id', 'desc')
                ->limit(10)
                ->get();
            foreach ($rawLogs as $log) {
                $logs[] = (object) [
                    'id' => (int) $log->id,
                    'target_class' => (int) $log->target_class,
                    'days' => (int) $log->days,
                    'cost_text' => Tools::autoBytes((int) $log->cost_bytes),
                    'to_expire' => (string) $log->to_expire,
                    'created_at' => Tools::toDateTime((int) $log->created_at),
                ];
            }
        }

        $resetTrafficConfig = (int) Config::obtain('class_expire_reset_traffic');

        return $response->write(
            $this->view()
                ->assign('traffic_exchange_enabled', $enabled)
                ->assign('traffic_exchange_rates', array_values($config['rates']))
                ->assign('traffic_exchange_rates_json', json_encode(array_values($config['rates']), JSON_UNESCAPED_UNICODE) ?: '[]')
                ->assign('traffic_exchange_min_days', (int) $config['min_days'])
                ->assign('traffic_exchange_max_days', (int) $config['max_days'])
                ->assign('traffic_exchange_min_remain_gb', (int) $config['min_remain_gb'])
                ->assign('traffic_exchange_cooldown_days', (int) $config['cooldown_days'])
                ->assign('traffic_exchange_eligible', (bool) $eligibility['eligible'])
                ->assign('traffic_exchange_reason', $reason)
                ->assign('traffic_exchange_unused_gb', (float) $eligibility['unused_gb'])
                ->assign('traffic_exchange_exchangeable_gb', (float) $eligibility['exchangeable_gb'])
                ->assign('traffic_exchange_logs', $logs)
                ->assign('traffic_exchange_reset_traffic', $resetTrafficConfig)
                ->fetch('user/traffic_exchange.tpl')
        );
    }

    public function exchange(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $locale = I18n::getCurrentLocale($this->user);
        $rawClassParam = $request->getParam('target_class');
        $rawDaysParam = $request->getParam('days');

        if ($rawClassParam === null || $rawDaysParam === null) {
            $jsonBody = json_decode((string) $request->getBody(), true);
            if (is_array($jsonBody)) {
                $rawClassParam ??= $jsonBody['target_class'] ?? null;
                $rawDaysParam ??= $jsonBody['days'] ?? null;
            }
        }

        $rawClass = trim((string) ($rawClassParam ?? ''));
        $rawDays = trim((string) ($rawDaysParam ?? ''));

        $targetClass = filter_var($rawClass, FILTER_VALIDATE_INT);
        $days = filter_var($rawDays, FILTER_VALIDATE_INT);

        if ($targetClass === false || $targetClass <= 0) {
            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.traffic_exchange_invalid_class', $locale),
            ]);
        }

        if ($days === false || $days <= 0) {
            $config = TrafficExchange::getConfig();

            return $response->withJson([
                'ret' => 0,
                'msg' => I18n::trans('user.traffic_exchange_invalid_days', $locale, [
                    'min' => $config['min_days'],
                    'max' => $config['max_days'],
                ]),
            ]);
        }

        $result = TrafficExchange::exchange((int) $this->user->id, (int) $targetClass, (int) $days, $locale);

        return $response->withJson($result);
    }
}
