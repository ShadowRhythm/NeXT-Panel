<?php

declare(strict_types=1);

namespace App\Controllers\Admin;

use App\Controllers\BaseController;
use App\Models\EmailQueue;
use App\Models\User;
use App\Services\Mail;
use App\Utils\Tools;
use Exception;
use Illuminate\Database\Eloquent\Builder;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use Throwable;
use function array_filter;
use function array_map;
use function array_unique;
use function array_values;
use function count;
use function explode;
use function in_array;
use function is_array;
use function is_numeric;
use function json_encode;
use function max;
use function mb_strlen;
use function time;
use function trim;
use const JSON_UNESCAPED_UNICODE;

final class MailController extends BaseController
{
    /**
     * 后台群发邮件页面
     *
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $classCounts = User::query()
            ->selectRaw('`class`, COUNT(*) as `cnt`')
            ->groupBy('class')
            ->orderBy('class')
            ->get()
            ->map(static fn ($row): array => [
                'class' => (int) $row->class,
                'count' => (int) $row->cnt,
            ])
            ->all();

        if (empty($classCounts)) {
            $classCounts = [['class' => 0, 'count' => 0]];
        }

        return $response->write(
            $this->view()
                ->assign('class_counts', $classCounts)
                ->assign('default_test_email', (string) ($this->user->email ?? ''))
                ->fetch('admin/mail/index.tpl')
        );
    }

    /**
     * 预览符合筛选条件的用户数量
     */
    public function previewCount(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $count = $this->buildTargetQuery($request)->count();

        return $response->withJson([
            'ret' => 1,
            'count' => $count,
        ]);
    }

    /**
     * 发送测试预览邮件（即时发送）
     */
    public function sendTest(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $testEmail = trim((string) $request->getParam('test_email', ''));
        $subject = trim((string) $request->getParam('subject', ''));
        $content = trim((string) $request->getParam('content', ''));

        if ($testEmail === '' || ! Tools::isEmail($testEmail)) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '请输入有效的测试邮箱地址',
            ]);
        }

        if ($subject === '') {
            return $response->withJson([
                'ret' => 0,
                'msg' => '邮件主题不能为空',
            ]);
        }

        if (mb_strlen($subject, 'UTF-8') > 255) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '邮件主题长度不能超过 255 个字符',
            ]);
        }

        if ($content === '') {
            return $response->withJson([
                'ret' => 0,
                'msg' => '邮件内容不能为空',
            ]);
        }

        try {
            Mail::send(
                $testEmail,
                $subject,
                'warn.tpl',
                [
                    'user' => $this->user,
                    'title' => $subject,
                    'text' => $content,
                ]
            );
        } catch (Throwable $e) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '测试邮件发送失败：' . $e->getMessage(),
            ]);
        }

        return $response->withJson([
            'ret' => 1,
            'msg' => '测试邮件已发送至 ' . $testEmail,
        ]);
    }

    /**
     * 按筛选条件将邮件写入异步发送队列
     */
    public function send(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $subject = trim((string) $request->getParam('subject', ''));
        $content = trim((string) $request->getParam('content', ''));
        $mode = (string) $request->getParam('class_filter_mode', 'all');

        if ($subject === '') {
            return $response->withJson([
                'ret' => 0,
                'msg' => '邮件主题不能为空',
            ]);
        }

        if (mb_strlen($subject, 'UTF-8') > 255) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '邮件主题长度不能超过 255 个字符',
            ]);
        }

        if ($content === '') {
            return $response->withJson([
                'ret' => 0,
                'msg' => '邮件内容不能为空',
            ]);
        }

        if ($mode === 'in' && empty($this->parseSelectedClasses($request))) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '请至少选择一个用户等级',
            ]);
        }

        $query = $this->buildTargetQuery($request);
        $now = time();
        $queued = 0;
        $skipped = 0;

        try {
            $query->select(['id', 'user_name', 'email', 'locale'])
                ->chunkById(200, static function ($users) use ($subject, $content, $now, &$queued, &$skipped): void {
                    $rows = [];
                    foreach ($users as $user) {
                        $email = trim((string) $user->email);
                        if (! Tools::isEmail($email)) {
                            $skipped++;
                            continue;
                        }

                        $payload = json_encode([
                            'user' => [
                                'user_name' => (string) $user->user_name,
                                'locale' => $user->locale,
                            ],
                            'locale' => $user->locale,
                            'title' => $subject,
                            'text' => $content,
                        ], JSON_UNESCAPED_UNICODE);

                        if ($payload === false) {
                            $skipped++;
                            continue;
                        }

                        $rows[] = [
                            'to_email' => $email,
                            'subject' => $subject,
                            'template' => 'warn.tpl',
                            'array' => $payload,
                            'time' => $now,
                            'next_attempt_at' => $now,
                        ];
                    }

                    if (! empty($rows)) {
                        EmailQueue::query()->insert($rows);
                        $queued += count($rows);
                    }
                });
        } catch (Throwable $e) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '加入发送队列失败：' . $e->getMessage(),
            ]);
        }

        if ($queued === 0) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '没有符合条件的有效邮箱用户',
            ]);
        }

        $msg = "已将 {$queued} 封邮件加入发送队列，后台任务将陆续发出";
        if ($skipped > 0) {
            $msg .= "（已跳过 {$skipped} 个无效邮箱）";
        }

        return $response->withJson([
            'ret' => 1,
            'msg' => $msg,
            'queued' => $queued,
            'skipped' => $skipped,
        ]);
    }

    private function buildTargetQuery(ServerRequest $request): Builder
    {
        $mode = (string) $request->getParam('class_filter_mode', 'all');
        if (! in_array($mode, ['all', 'gte', 'in'], true)) {
            $mode = 'all';
        }

        $excludeBanned = $this->parseBool($request->getParam('exclude_banned', true));
        $activeOnly = $this->parseBool($request->getParam('active_only', false));

        $query = User::query()
            ->whereNotNull('email')
            ->where('email', '!=', '');

        if ($excludeBanned) {
            $query->where('is_banned', '=', 0);
        }

        if ($activeOnly) {
            $query->where('class_expire', '>', Tools::toDateTime(time()));
        }

        if ($mode === 'gte') {
            $rawMin = $request->getParam('min_class', 0);
            $minClass = is_numeric($rawMin) ? max(0, (int) $rawMin) : 0;
            $query->where('class', '>=', $minClass);
        } elseif ($mode === 'in') {
            $selectedClasses = $this->parseSelectedClasses($request);
            if (empty($selectedClasses)) {
                $query->whereRaw('1 = 0');
            } else {
                $query->whereIn('class', $selectedClasses);
            }
        }

        return $query;
    }

    /**
     * @return int[]
     */
    private function parseSelectedClasses(ServerRequest $request): array
    {
        $raw = $request->getParam('classes', []);
        if (! is_array($raw)) {
            $raw = $raw === '' || $raw === null ? [] : explode(',', (string) $raw);
        }

        $filtered = array_filter($raw, static fn ($v): bool => is_numeric($v));
        $ints = array_map(static fn ($v): int => (int) $v, $filtered);

        return array_values(array_unique($ints));
    }

    private function parseBool(mixed $value): bool
    {
        return $value === true || $value === 1 || $value === '1' || $value === 'true';
    }
}
