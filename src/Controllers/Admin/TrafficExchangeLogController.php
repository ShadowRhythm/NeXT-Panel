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
            ['id', 'user_id', 'target_class', 'days', 'cost_bytes', 'transfer_before', 'transfer_after', 'to_expire', 'created_at']
        );

        $userIds = $logs['data']->pluck('user_id')->unique()->filter()->values();
        $userNames = $userIds->isNotEmpty()
            ? User::whereIn('id', $userIds)->pluck('user_name', 'id')->all()
            : [];

        $rows = [];
        foreach ($logs['data'] as $log) {
            $uid = (int) $log->user_id;
            $rows[] = [
                'id' => (int) $log->id,
                'user_id' => $uid,
                'user_name' => (string) ($userNames[$uid] ?? '已注销'),
                'target_class' => 'Lv. ' . (int) $log->target_class,
                'days' => (int) $log->days . ' 天',
                'cost_bytes' => Tools::autoBytes((int) $log->cost_bytes),
                'transfer_before' => Tools::autoBytes((int) $log->transfer_before),
                'transfer_after' => Tools::autoBytes((int) $log->transfer_after),
                'to_expire' => (string) $log->to_expire,
                'created_at' => Tools::toDateTime((int) $log->created_at),
            ];
        }

        return $response->withJson([
            'draw' => $logs['draw'],
            'recordsTotal' => $logs['recordsTotal'],
            'recordsFiltered' => $logs['recordsFiltered'],
            'exchange_logs' => $rows,
        ]);
    }
}
