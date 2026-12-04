<?php

declare(strict_types=1);

namespace App\Controllers\Admin;

use App\Controllers\BaseController;
use App\Models\DetectLog;
use App\Models\DetectRule;
use App\Models\Node;
use App\Utils\Tools;
use Exception;
use Illuminate\Database\Eloquent\Builder;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function ctype_digit;
use function in_array;
use function intdiv;
use function ltrim;
use function max;
use function min;
use function strtolower;
use function trim;

final class DetectLogController extends BaseController
{
    private static array $details =
        [
            'field' => [
                'id' => '事件ID',
                'user_id' => '用户ID',
                'node_id' => '节点ID',
                'node_name' => '节点名',
                'list_id' => '规则ID',
                'rule_name' => '规则名',
                'datetime' => '时间',
            ],
        ];

    /**
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $rules = DetectRule::orderBy('id')->get(['id', 'name']);
        $ruleId = ltrim(trim((string) $request->getQueryParam('rule_id', '')), '#');
        if ($ruleId !== '' && ! ctype_digit($ruleId)) {
            $ruleId = '';
        }

        return $response->write(
            $this->view()
                ->assign('details', self::$details)
                ->assign('rules', $rules)
                ->assign('rule_id', $ruleId)
                ->fetch('admin/log/detect.tpl')
        );
    }

    public static function buildFilteredQuery(string $search, string $ruleId = ''): Builder
    {
        $query = DetectLog::query();
        $search = trim($search);
        $ruleId = ltrim(trim($ruleId), '#');

        if ($ruleId !== '') {
            if (ctype_digit($ruleId)) {
                $query->where('list_id', '=', (int) $ruleId);
            } else {
                $query->whereRaw('1 = 0');
            }
        }

        if ($search !== '') {
            $query->where(static function (Builder $q) use ($search): void {
                $q->where('user_id', '=', $search)
                    ->orWhere('list_id', '=', $search)
                    ->orWhere('node_id', '=', $search);
            });
        }

        return $query;
    }

    public function ajax(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $length = max(1, min(500, (int) $request->getParam('length', 10)));
        $start = max(0, (int) $request->getParam('start', 0));
        $page = intdiv($start, $length) + 1;
        $draw = $request->getParam('draw');

        $search = (string) ($request->getParam('search')['value'] ?? '');
        $ruleId = (string) $request->getParam('rule_id', '');

        $detect_log = self::buildFilteredQuery($search, $ruleId);

        $whitelist = ['id', 'user_id', 'node_id', 'list_id', 'datetime'];
        $orderParam = $request->getParam('order')[0] ?? [];
        $order = strtolower((string) ($orderParam['dir'] ?? 'desc')) === 'asc' ? 'asc' : 'desc';
        $orderColumnIdx = (string) ($orderParam['column'] ?? '0');

        if ($orderColumnIdx !== '0') {
            $column_data = $request->getParam('columns')[$orderParam['column']]['data'] ?? 'id';
            $order_by = in_array($column_data, $whitelist, true) ? $column_data : 'id';

            $detect_log->orderBy($order_by, $order)->orderBy('id', 'desc');
        } else {
            $detect_log->orderBy('id', $order);
        }

        $filtered = $detect_log->count();
        $total = (new DetectLog())->count();

        $logs = $detect_log->paginate($length, '*', '', $page);

        $nodeIds = $logs->pluck('node_id')->unique()->filter()->values();
        $ruleIds = $logs->pluck('list_id')->unique()->filter()->values();

        $nodes = ! $nodeIds->isEmpty() ? Node::whereIn('id', $nodeIds)->get()->keyBy('id') : collect();
        $rules = ! $ruleIds->isEmpty() ? DetectRule::whereIn('id', $ruleIds)->get()->keyBy('id') : collect();

        foreach ($logs as $log) {
            $node = $nodes->get($log->node_id);
            $rule = $rules->get($log->list_id);
            $log->node_name = $node !== null ? $node->name : '节点不存在';
            $log->rule_name = $rule !== null ? $rule->name : '规则不存在';
            $log->datetime = Tools::toDateTime((int) $log->datetime);
        }

        return $response->withJson([
            'draw' => $draw,
            'recordsTotal' => $total,
            'recordsFiltered' => $filtered,
            'logs' => $logs,
        ]);
    }
}
