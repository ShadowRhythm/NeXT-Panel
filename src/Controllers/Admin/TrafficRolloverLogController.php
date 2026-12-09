<?php

declare(strict_types=1);

namespace App\Controllers\Admin;

use App\Controllers\BaseController;
use App\Models\User;
use App\Models\UserTrafficRolloverLog;
use App\Services\DataTable;
use App\Utils\Tools;
use Exception;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function round;

final class TrafficRolloverLogController extends BaseController
{
    private static array $details = [
        'field' => [
            'id' => '事件ID',
            'user_id' => '用户ID',
            'user_name' => '用户名',
            'from_order_id' => '来源订单',
            'to_order_id' => '目标订单',
            'eligible_bytes' => '可结转剩余',
            'rate' => '结转倍率',
            'rollover_bytes' => '实际结转',
            'created_at' => '结转时间',
        ],
    ];

    /**
     * 后台流量结转记录页面
     *
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        return $response->write(
            $this->view()
                ->assign('details', self::$details)
                ->fetch('admin/log/traffic_rollover.tpl')
        );
    }

    /**
     * 后台流量结转记录页面 AJAX
     */
    public function ajax(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $logs = DataTable::paginate(
            (new UserTrafficRolloverLog())->newQuery(),
            $request,
            ['id', 'user_id', 'from_order_id', 'to_order_id'],
            ['id', 'user_id', 'from_order_id', 'to_order_id', 'eligible_bytes', 'rate', 'rollover_bytes', 'created_at']
        );

        $userIds = $logs['data']->pluck('user_id')->unique()->filter()->values();
        $userNames = $userIds->isNotEmpty()
            ? User::whereIn('id', $userIds)->pluck('user_name', 'id')->all()
            : [];

        $rows = [];
        foreach ($logs['data'] as $log) {
            $uid = (int) $log->user_id;
            $fromOrderId = (int) $log->from_order_id;
            $toOrderId = (int) $log->to_order_id;
            $rows[] = [
                'id' => (int) $log->id,
                'user_id' => $uid,
                'user_name' => (string) ($userNames[$uid] ?? '已注销'),
                'from_order_id' => $fromOrderId > 0 ? '#' . $fromOrderId : '-',
                'to_order_id' => $toOrderId > 0 ? '#' . $toOrderId : '-',
                'eligible_bytes' => Tools::autoBytes((int) $log->eligible_bytes),
                'rate' => round((float) $log->rate * 100, 2) . '%',
                'rollover_bytes' => Tools::autoBytes((int) $log->rollover_bytes),
                'created_at' => Tools::toDateTime((int) $log->created_at),
            ];
        }

        return $response->withJson([
            'draw' => $logs['draw'],
            'recordsTotal' => $logs['recordsTotal'],
            'recordsFiltered' => $logs['recordsFiltered'],
            'rollover_logs' => $rows,
        ]);
    }
}
