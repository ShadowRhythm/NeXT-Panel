<?php

declare(strict_types=1);

namespace App\Controllers\Admin;

use App\Controllers\BaseController;
use App\Models\DetectRule;
use App\Utils\DetectRegex;
use Exception;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;

final class DetectRuleController extends BaseController
{
    private static array $details =
        [
            'field' => [
                'op' => '操作',
                'id' => '规则ID',
                'name' => '规则名称',
                'text' => '规则介绍',
                'regex' => '正则表达式',
                'type' => '规则类型',
            ],
            'add_dialog' => [
                [
                    'id' => 'name',
                    'info' => '规则名称',
                    'type' => 'input',
                    'placeholder' => '审计规则名称',
                ],
                [
                    'id' => 'text',
                    'info' => '规则介绍',
                    'type' => 'input',
                    'placeholder' => '简洁明了地描述审计规则',
                ],
                [
                    'id' => 'regex',
                    'info' => '正则表达式',
                    'type' => 'input',
                    'placeholder' => '用以匹配审计内容的正则表达式',
                ],
                [
                    'id' => 'type',
                    'info' => '规则类型',
                    'type' => 'select',
                    'select' => [
                        '1' => '数据包明文匹配',
                        '0' => '数据包十六进制匹配',
                    ],
                ],
            ],
            'edit_dialog' => [
                [
                    'id' => 'name',
                    'info' => '规则名称',
                    'type' => 'input',
                    'placeholder' => '审计规则名称',
                ],
                [
                    'id' => 'text',
                    'info' => '规则介绍',
                    'type' => 'input',
                    'placeholder' => '简洁明了地描述审计规则',
                ],
                [
                    'id' => 'regex',
                    'info' => '正则表达式',
                    'type' => 'input',
                    'placeholder' => '用以匹配审计内容的正则表达式',
                ],
                [
                    'id' => 'type',
                    'info' => '规则类型',
                    'type' => 'select',
                    'select' => [
                        '1' => '数据包明文匹配',
                        '0' => '数据包十六进制匹配',
                    ],
                ],
            ],
        ];

    /**
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        return $response->write(
            $this->view()
                ->assign('details', self::$details)
                ->fetch('admin/detect.tpl')
        );
    }

    public function add(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $name = (string) $request->getParam('name');
        $text = (string) $request->getParam('text');
        $regex = (string) $request->getParam('regex');
        $type = $request->getParam('type');

        if ($name === '') {
            return $response->withJson([
                'ret' => 0,
                'msg' => '规则名称不能为空',
            ]);
        }

        $problem = DetectRegex::problem($regex);
        if ($problem !== null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => $problem,
            ]);
        }

        $rule = new DetectRule();
        $rule->name = $name;
        $rule->text = $text;
        $rule->regex = $regex;
        $rule->type = (int) $type;

        if (! $rule->save()) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '添加失败',
            ]);
        }

        return $response->withJson([
            'ret' => 1,
            'msg' => '添加成功',
        ]);
    }

    public function getRule(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $id = $args['id'];
        $rule = (new DetectRule())->find($id);

        if ($rule === null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '规则不存在',
            ]);
        }

        return $response->withJson([
            'ret' => 1,
            'rule' => [
                'id' => $rule->id,
                'name' => $rule->name,
                'text' => $rule->text,
                'regex' => $rule->regex,
                'type' => (string) $rule->type,
            ],
        ]);
    }

    public function update(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $id = $args['id'];
        $rule = (new DetectRule())->find($id);

        if ($rule === null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '规则不存在',
            ]);
        }

        $name = (string) $request->getParam('name');
        $text = (string) $request->getParam('text');
        $regex = (string) $request->getParam('regex');
        $type = $request->getParam('type');

        if ($name === '' || $regex === '') {
            return $response->withJson([
                'ret' => 0,
                'msg' => '规则名称和正则表达式不能为空',
            ]);
        }

        $problem = DetectRegex::problem($regex);
        if ($problem !== null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => $problem,
            ]);
        }

        $rule->name = $name;
        $rule->text = $text;
        $rule->regex = $regex;
        $rule->type = (int) $type;

        if (! $rule->save()) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '修改失败',
            ]);
        }

        return $response->withJson([
            'ret' => 1,
            'msg' => '修改成功',
        ]);
    }

    public function delete(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $id = $args['id'];
        $rule = (new DetectRule())->find($id);

        if ($rule === null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '规则不存在',
            ]);
        }

        if (! $rule->delete()) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '删除失败',
            ]);
        }

        return $response->withJson([
            'ret' => 1,
            'msg' => '删除成功',
        ]);
    }

    public function ajax(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $rules = (new DetectRule())->orderBy('id', 'desc')->get();

        foreach ($rules as $rule) {
            $rule->op = '<button class="btn btn-primary" id="edit-rule-' . $rule->id .
                '" onclick="editRule(' . $rule->id . ')">编辑</button>
                <button class="btn btn-red" id="delete-rule-' . $rule->id .
                '" onclick="deleteRule(' . $rule->id . ')">删除</button>';
            $rule->type = $rule->type();
        }

        return $response->withJson([
            'rules' => $rules,
        ]);
    }
}
