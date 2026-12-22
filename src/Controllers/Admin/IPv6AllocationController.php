<?php

declare(strict_types=1);

namespace App\Controllers\Admin;

use App\Controllers\BaseController;
use App\Models\Node;
use App\Models\NodeUserIPv6Allocation;
use App\Models\User;
use App\Services\DataTable;
use App\Services\UserIPv6;
use App\Utils\Tools;
use Exception;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function ctype_digit;
use function htmlspecialchars;
use function is_array;
use function is_string;
use function trim;
use const ENT_QUOTES;

final class IPv6AllocationController extends BaseController
{
    private static array $details = [
        'field' => [
            'id' => 'ID',
            'node_id' => '节点',
            'user_id' => '用户',
            'ipv6_epoch' => 'Epoch',
            'ip' => '分配 IPv6',
            'active' => '状态',
            'rotated_at' => '更换时间',
            'created_at' => '分配时间',
        ],
    ];

    /**
     * 后台 IPv6 分配记录查询页
     *
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $nodes = Node::orderBy('id', 'asc')->get(['id', 'name', 'user_ipv6_prefix']);
        $userId = trim((string) ($request->getQueryParam('user_id') ?? ''));
        $nodeId = trim((string) ($request->getQueryParam('node_id') ?? ''));
        $ip = trim((string) ($request->getQueryParam('ip') ?? ''));

        return $response->write(
            $this->view()
                ->assign('details', self::$details)
                ->assign('nodes', $nodes)
                ->assign('user_id', ctype_digit($userId) ? $userId : '')
                ->assign('node_id', ctype_digit($nodeId) ? $nodeId : '')
                ->assign('ip', $ip)
                ->fetch('admin/log/ipv6_allocations.tpl')
        );
    }

    /**
     * 后台 IPv6 分配记录 AJAX
     */
    public function ajax(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $userIdParam = trim((string) ($request->getParam('user_id') ?? ''));
        $nodeIdParam = trim((string) ($request->getParam('node_id') ?? ''));
        $activeParam = trim((string) ($request->getParam('active') ?? ''));
        $ipParam = trim((string) ($request->getParam('ip') ?? ''));

        $query = (new NodeUserIPv6Allocation())->newQuery();

        if ($userIdParam !== '' && ctype_digit($userIdParam)) {
            $query->where('user_id', (int) $userIdParam);
        }

        if ($nodeIdParam !== '' && ctype_digit($nodeIdParam)) {
            $query->where('node_id', (int) $nodeIdParam);
        }

        if ($activeParam === '1' || $activeParam === '0') {
            $query->where('active', (int) $activeParam);
        }

        if ($ipParam !== '') {
            $normalizedIp = UserIPv6::normalizeIp($ipParam);
            if ($normalizedIp !== null && $normalizedIp !== $ipParam) {
                $query->whereIn('ip', [$normalizedIp, $ipParam]);
            } else {
                $query->where('ip', $normalizedIp ?? $ipParam);
            }
        }

        $searchParam = $request->getParam('search');
        $rawSearch = is_array($searchParam) && is_string($searchParam['value'] ?? null)
            ? trim($searchParam['value'])
            : '';
        if ($rawSearch !== '') {
            $normalizedSearchIp = UserIPv6::normalizeIp($rawSearch);
            $query->where(static function ($q) use ($rawSearch, $normalizedSearchIp): void {
                if (ctype_digit($rawSearch)) {
                    $num = (int) $rawSearch;
                    $q->where('id', $num)
                        ->orWhere('node_id', $num)
                        ->orWhere('user_id', $num);
                } elseif ($normalizedSearchIp !== null) {
                    if ($normalizedSearchIp !== $rawSearch) {
                        $q->whereIn('ip', [$normalizedSearchIp, $rawSearch]);
                    } else {
                        $q->where('ip', $normalizedSearchIp);
                    }
                } else {
                    $escapedSearch = str_replace(['\\', '%', '_'], ['\\\\', '\\%', '\\_'], $rawSearch);
                    $q->whereRaw('ip LIKE ? ESCAPE ?', [$escapedSearch . '%', '\\']);
                }
            });
        }

        $logs = DataTable::paginate(
            $query,
            $request,
            [],
            ['id', 'node_id', 'user_id', 'ipv6_epoch', 'ip', 'active', 'rotated_at', 'created_at']
        );

        $nodeIds = $logs['data']->pluck('node_id')->unique()->filter()->values();
        $userIds = $logs['data']->pluck('user_id')->unique()->filter()->values();
        $nodes = $nodeIds->isNotEmpty() ? Node::whereIn('id', $nodeIds)->pluck('name', 'id')->all() : [];
        $users = $userIds->isNotEmpty()
            ? User::whereIn('id', $userIds)->get(['id', 'user_name', 'email'])->keyBy('id')
            : null;

        $rows = [];
        foreach ($logs['data'] as $log) {
            $nid = (int) $log->node_id;
            $uid = (int) $log->user_id;
            $user = $users?->get($uid);
            $nodeName = htmlspecialchars((string) ($nodes[$nid] ?? '已删除节点'), ENT_QUOTES, 'UTF-8');
            $userLabel = $user !== null
                ? '#' . $uid . ' - ' . htmlspecialchars((string) $user->user_name, ENT_QUOTES, 'UTF-8')
                    . ' <span class="text-secondary">(' . htmlspecialchars((string) $user->email, ENT_QUOTES, 'UTF-8') . ')</span>'
                : '#' . $uid . ' <span class="text-secondary">(已注销)</span>';
            $isActive = (int) $log->active === 1;
            $rotatedAt = (int) $log->rotated_at;

            $rows[] = [
                'id' => (int) $log->id,
                'node_id' => '#' . $nid . ' - ' . $nodeName,
                'user_id' => $userLabel,
                'ipv6_epoch' => (int) $log->ipv6_epoch,
                'ip' => '<code class="user-select-all">' . htmlspecialchars((string) $log->ip, ENT_QUOTES, 'UTF-8') . '</code>',
                'active' => $isActive
                    ? '<span class="badge bg-green-lt">当前有效</span>'
                    : '<span class="badge bg-secondary-lt">历史记录</span>',
                'rotated_at' => $rotatedAt > 0 ? Tools::toDateTime($rotatedAt) : '<span class="text-secondary">自动分配</span>',
                'created_at' => Tools::toDateTime((int) $log->created_at),
            ];
        }

        return $response->withJson([
            'draw' => $logs['draw'],
            'recordsTotal' => $logs['recordsTotal'],
            'recordsFiltered' => $logs['recordsFiltered'],
            'allocations' => $rows,
        ]);
    }

    /**
     * 按 IPv6 地址反查用户（先查分配表含历史记录，未命中则遍历启用节点实时派生兜底）
     */
    public function lookup(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $rawIp = trim((string) ($request->getParam('ip') ?? ''));
        $result = UserIPv6::reverseLookupIp($rawIp);

        if (! $result['valid']) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '请输入合法的 IPv6 地址',
            ]);
        }

        $formatItem = static function (array $item, string $source): array {
            $item['source'] = $source;
            $item['created_at_text'] = isset($item['created_at']) && (int) $item['created_at'] > 0
                ? Tools::toDateTime((int) $item['created_at'])
                : '-';
            $item['rotated_at_text'] = isset($item['rotated_at']) && (int) $item['rotated_at'] > 0
                ? Tools::toDateTime((int) $item['rotated_at'])
                : '-';

            return $item;
        };

        $items = [];
        foreach ($result['db_matches'] as $match) {
            $items[] = $formatItem($match, 'recorded');
        }
        foreach ($result['derived_matches'] as $match) {
            $items[] = $formatItem($match, 'derived');
        }

        return $response->withJson([
            'ret' => 1,
            'ip' => $result['ip'],
            'matches' => $items,
        ]);
    }

    /**
     * 手动全量同步所有开启独立 IPv6 节点的当前有效分配记录
     */
    public function sync(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $inserted = UserIPv6::syncAllEnabledNodes();

        return $response->withJson([
            'ret' => 1,
            'msg' => $inserted > 0
                ? "已同步补充 {$inserted} 条最新分配记录"
                : '所有开启节点当前有效分配记录均已为最新',
            'inserted' => $inserted,
        ]);
    }
}
