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
use function htmlspecialchars;
use function in_array;
use function intdiv;
use function ltrim;
use function max;
use function min;
use function preg_match;
use function str_replace;
use function strtolower;
use function trim;
use const ENT_QUOTES;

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
        $nodes = Node::orderBy('id')->get(['id', 'name']);

        $ruleId = ltrim(trim((string) $request->getQueryParam('rule_id', '')), '#');
        if ($ruleId !== '' && ! ctype_digit($ruleId)) {
            $ruleId = '';
        }

        $nodeFilter = trim((string) $request->getQueryParam('node', ''));
        if ($nodeFilter === '') {
            $nodeFilter = trim((string) $request->getQueryParam('node_id', ''));
        }

        $userId = ltrim(trim((string) $request->getQueryParam('user_id', '')), '#');
        if ($userId !== '' && ! ctype_digit($userId)) {
            $userId = '';
        }

        return $response->write(
            $this->view()
                ->assign('details', self::$details)
                ->assign('rules', $rules)
                ->assign('nodes', $nodes)
                ->assign('rule_id', $ruleId)
                ->assign('node_filter', $nodeFilter)
                ->assign('user_id', $userId)
                ->fetch('admin/log/detect.tpl')
        );
    }

    public static function buildFilteredQuery(
        string $search,
        string $ruleId = '',
        string $nodeFilter = '',
        string $userId = ''
    ): Builder {
        $query = DetectLog::query();
        $search = trim($search);
        $ruleId = ltrim(trim($ruleId), '#');
        $nodeFilter = trim($nodeFilter);
        $userId = ltrim(trim($userId), '#');

        if ($ruleId !== '') {
            if (ctype_digit($ruleId)) {
                $query->where('list_id', '=', (int) $ruleId);
            } else {
                $query->whereRaw('1 = 0');
            }
        }

        if ($nodeFilter !== '') {
            if (preg_match('/^#?(\d+)(?:\s+-\s+.*)?$/', $nodeFilter, $matches) === 1) {
                $query->where('node_id', '=', (int) $matches[1]);
            } else {
                $escaped = str_replace(['\\', '%', '_'], ['\\\\', '\\%', '\\_'], $nodeFilter);
                $matchingNodeIds = Node::where('name', 'LIKE', '%' . $escaped . '%')->pluck('id')->all();
                if ($matchingNodeIds === []) {
                    $query->whereRaw('1 = 0');
                } else {
                    $query->whereIn('node_id', $matchingNodeIds);
                }
            }
        }

        if ($userId !== '') {
            if (ctype_digit($userId)) {
                $query->where('user_id', '=', (int) $userId);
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
        $draw = max(0, (int) $request->getParam('draw', 0));

        $search = (string) ($request->getParam('search')['value'] ?? '');
        $ruleId = (string) $request->getParam('rule_id', '');
        $nodeFilter = (string) $request->getParam('node', '');
        if ($nodeFilter === '') {
            $nodeFilter = (string) $request->getParam('node_id', '');
        }
        $userId = (string) $request->getParam('user_id', '');

        $detect_log = self::buildFilteredQuery($search, $ruleId, $nodeFilter, $userId);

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
            $log->node_name = htmlspecialchars($node !== null ? (string) $node->name : '节点不存在', ENT_QUOTES, 'UTF-8');
            $log->rule_name = htmlspecialchars($rule !== null ? (string) $rule->name : '规则不存在', ENT_QUOTES, 'UTF-8');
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
