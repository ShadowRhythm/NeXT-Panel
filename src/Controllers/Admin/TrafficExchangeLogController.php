<?php

declare(strict_types=1);

namespace App\Controllers\Admin;

use App\Controllers\BaseController;
use App\Models\User;
use App\Models\UserTrafficExchangeLog;
use App\Services\DataTable;
use App\Utils\Tools;
use Exception;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;

final class TrafficExchangeLogController extends BaseController
{
    private static array $details = [
        'field' => [
            'id' => '事件ID',
            'user_id' => '用户ID',
            'user_name' => '用户名',
            'from_class' => '兑换前等级',
            'target_class' => '目标等级',
            'days' => '兑换天数',
            'cost_bytes' => '消耗流量',
            'transfer_before' => '兑换前总流量',
            'transfer_after' => '兑换后总流量',
            'to_expire' => '新到期时间',
            'created_at' => '兑换时间',
        ],
    ];

    /**
     * 后台流量兑换等级记录页面
     *
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        return $response->write(
            $this->view()
                ->assign('details', self::$details)
                ->fetch('admin/log/traffic_exchange.tpl')
        );
    }

    /**
     * 后台流量兑换等级记录页面 AJAX
     */
    public function ajax(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $logs = DataTable::paginate(
            (new UserTrafficExchangeLog())->newQuery(),
            $request,
            ['id', 'user_id', 'target_class'],
            ['id', 'user_id', 'from_class', 'target_class', 'days', 'cost_bytes', 'transfer_before', 'transfer_after', 'to_expire', 'created_at']
        );

        $userIds = $logs['data']->pluck('user_id')->unique()->filter()->values();
        $userNames = $userIds->isNotEmpty()
            ? User::whereIn('id', $userIds)->pluck('user_name', 'id')->all()
            : [];

        foreach ($logs['data'] as $log) {
            $uid = (int) $log->user_id;
            $log->user_name = (string) ($userNames[$uid] ?? '已注销');
            $log->from_class = 'Lv. ' . (int) $log->from_class;
            $log->target_class = 'Lv. ' . (int) $log->target_class;
            $log->days = (int) $log->days . ' 天';
            $log->cost_bytes = Tools::autoBytes((int) $log->cost_bytes);
            $log->transfer_before = Tools::autoBytes((int) $log->transfer_before);
            $log->transfer_after = Tools::autoBytes((int) $log->transfer_after);
            $log->to_expire = (string) $log->to_expire;
            $log->created_at = Tools::toDateTime((int) $log->created_at);
        }

        $logs['exchange_logs'] = $logs['data'];
        unset($logs['data']);

        return $response->withJson($logs);
    }
}
