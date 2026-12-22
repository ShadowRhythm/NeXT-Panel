<?php

declare(strict_types=1);

namespace App\Controllers\Admin;

use App\Controllers\BaseController;
use App\Models\Product;
use App\Utils\Tools;
use Exception;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function htmlspecialchars;
use function json_decode;
use function json_encode;
use function time;
use const ENT_QUOTES;

final class ProductController extends BaseController
{
    private static array $details = [
        'field' => [
            'op' => '操作',
            'id' => '商品ID',
            'type' => '类型',
            'name' => '名称',
            'price' => '售价',
            'status' => '销售状态',
            'create_time' => '创建时间',
            'update_time' => '更新时间',
            'sale_count' => '累计销售',
            'stock' => '库存',
        ],
    ];

    private static array $update_field = [
        'type',
        'name',
        'price',
        'status',
        'stock',
        'time',
        'bandwidth',
        'class',
        'class_time',
        'node_group',
        'speed_limit',
        'ip_limit',
        'plan_group',
        'tier_level',
        'cycle_label',
        'variant_label',
        'class_required',
        'node_group_required',
    ];

    private static string $invalid_data_msg = '无效商品数据';

    /**
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        return $response->write(
            $this->view()
                ->assign('details', self::$details)
                ->fetch('admin/product/index.tpl')
        );
    }

    /**
     * @throws Exception
     */
    public function create(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        return $response->write(
            $this->view()
                ->assign('update_field', self::$update_field)
                ->fetch('admin/product/create.tpl')
        );
    }

    /**
     * @throws Exception
     */
    public function edit(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $id = $args['id'];
        $product = (new Product())->find($id);

        if ($product === null) {
            return $response->withStatus(302)->withHeader('Location', '/admin/product');
        }

        $content = json_decode((string) $product->content) ?: (object) [];
        $limit = json_decode((string) $product->limit) ?: (object) [];

        $content->time = $content->time ?? 0;
        $content->class = $content->class ?? 0;
        $content->class_time = $content->class_time ?? 0;
        $content->bandwidth = $content->bandwidth ?? 0;
        $content->node_group = $content->node_group ?? 0;
        $content->speed_limit = $content->speed_limit ?? 0;
        $content->ip_limit = $content->ip_limit ?? 0;
        $content->plan_group = $content->plan_group ?? '';
        $content->tier_level = $content->tier_level ?? 0;
        $content->cycle_label = $content->cycle_label ?? 'auto';
        $content->variant_label = $content->variant_label ?? '';

        return $response->write(
            $this->view()
                ->assign('product', $product)
                ->assign('content', $content)
                ->assign('limit', $limit)
                ->assign('update_field', self::$update_field)
                ->fetch('admin/product/edit.tpl')
        );
    }

    public function add(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        // base product
        $type = $request->getParam('type') ?? '';
        $name = $request->getParam('name') ?? '';
        $price = $request->getParam('price') ?? 0;
        $status = $request->getParam('status') ?? 1;
        $stock = $request->getParam('stock') ?? -1;
        // content
        $time = $request->getParam('time') ?? 0;
        $bandwidth = $request->getParam('bandwidth') ?? 0;
        $class = $request->getParam('class') ?? 0;
        $class_time = $request->getParam('class_time') ?? 0;
        $node_group = $request->getParam('node_group') ?? 0;
        $speed_limit = $request->getParam('speed_limit') ?? 0;
        $ip_limit = $request->getParam('ip_limit') ?? 0;
        $plan_group = trim((string) ($request->getParam('plan_group') ?? ''));
        $tier_level = (int) ($request->getParam('tier_level') ?? 0);
        $cycle_label = trim((string) ($request->getParam('cycle_label') ?? 'auto'));
        $variant_label = trim((string) ($request->getParam('variant_label') ?? ''));
        // limit
        $class_required = $request->getParam('class_required') ?? '';
        $node_group_required = $request->getParam('node_group_required') ?? '';
        $new_user_required = $request->getParam('new_user_required') === 'true' ? 1 : 0;

        $product = new Product();

        if ($price < 0) {
            return $response->withJson([
                'ret' => 0,
                'msg' => self::$invalid_data_msg,
            ]);
        }

        if ($type === 'tabp') {
            if ($time <= 0 || $class_time <= 0 || $bandwidth <= 0) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => self::$invalid_data_msg,
                ]);
            }

            $content = [
                'time' => $time,
                'bandwidth' => $bandwidth,
                'class' => $class,
                'class_time' => $class_time,
                'node_group' => $node_group,
                'speed_limit' => $speed_limit,
                'ip_limit' => $ip_limit,
                'plan_group' => $plan_group,
                'tier_level' => $tier_level,
                'cycle_label' => $cycle_label,
                'variant_label' => $variant_label,
            ];
        } elseif ($type === 'time') {
            if ($time <= 0 || $class_time === '' || $class_time <= 0) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => self::$invalid_data_msg,
                ]);
            }

            $content = [
                'time' => $time,
                'class' => $class,
                'class_time' => $class_time,
                'node_group' => $node_group,
                'speed_limit' => $speed_limit,
                'ip_limit' => $ip_limit,
                'plan_group' => $plan_group,
                'tier_level' => $tier_level,
                'cycle_label' => $cycle_label,
                'variant_label' => $variant_label,
            ];
        } elseif ($type === 'bandwidth') {
            if ($bandwidth <= 0) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => self::$invalid_data_msg,
                ]);
            }

            $content = [
                'bandwidth' => $bandwidth,
            ];
        } else {
            return $response->withJson([
                'ret' => 0,
                'msg' => self::$invalid_data_msg,
            ]);
        }

        $limit = [
            'class_required' => $class_required,
            'node_group_required' => $node_group_required,
            'new_user_required' => $new_user_required,
        ];

        $product->type = $type;
        $product->name = $name;
        $product->price = $price;
        $product->content = json_encode($content);
        $product->limit = json_encode($limit);
        $product->status = $status;
        $product->create_time = time();
        $product->update_time = time();
        $product->sale_count = 0;
        $product->stock = $stock;
        $product->save();

        return $response->withJson([
            'ret' => 1,
            'msg' => '添加成功',
        ]);
    }

    public function update(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $product_id = $args['id'];
        // base product
        $type = $request->getParam('type') ?? '';
        $name = $request->getParam('name') ?? '';
        $price = $request->getParam('price') ?? 0;
        $status = $request->getParam('status') ?? 1;
        $stock = $request->getParam('stock') ?? -1;
        // content
        $time = $request->getParam('time') ?? 0;
        $bandwidth = $request->getParam('bandwidth') ?? 0;
        $class = $request->getParam('class') ?? 0;
        $class_time = $request->getParam('class_time') ?? 0;
        $node_group = $request->getParam('node_group') ?? 0;
        $speed_limit = $request->getParam('speed_limit') ?? 0;
        $ip_limit = $request->getParam('ip_limit') ?? 0;
        $plan_group = trim((string) ($request->getParam('plan_group') ?? ''));
        $tier_level = (int) ($request->getParam('tier_level') ?? 0);
        $cycle_label = trim((string) ($request->getParam('cycle_label') ?? 'auto'));
        $variant_label = trim((string) ($request->getParam('variant_label') ?? ''));
        // limit
        $class_required = $request->getParam('class_required') ?? '';
        $node_group_required = $request->getParam('node_group_required') ?? '';
        $new_user_required = $request->getParam('new_user_required') === 'true' ? 1 : 0;

        $product = (new Product())->find($product_id);

        if ($product === null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '商品不存在',
            ]);
        }

        if ($price < 0) {
            return $response->withJson([
                'ret' => 0,
                'msg' => self::$invalid_data_msg,
            ]);
        }

        if ($type === 'tabp') {
            if ($time <= 0 || $class_time <= 0 || $bandwidth <= 0) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => self::$invalid_data_msg,
                ]);
            }

            $content = [
                'time' => $time,
                'bandwidth' => $bandwidth,
                'class' => $class,
                'class_time' => $class_time,
                'node_group' => $node_group,
                'speed_limit' => $speed_limit,
                'ip_limit' => $ip_limit,
                'plan_group' => $plan_group,
                'tier_level' => $tier_level,
                'cycle_label' => $cycle_label,
                'variant_label' => $variant_label,
            ];
        } elseif ($type === 'time') {
            if ($time <= 0 || $class_time <= 0) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => self::$invalid_data_msg,
                ]);
            }

            $content = [
                'time' => $time,
                'class' => $class,
                'class_time' => $class_time,
                'node_group' => $node_group,
                'speed_limit' => $speed_limit,
                'ip_limit' => $ip_limit,
                'plan_group' => $plan_group,
                'tier_level' => $tier_level,
                'cycle_label' => $cycle_label,
                'variant_label' => $variant_label,
            ];
        } elseif ($type === 'bandwidth') {
            if ($bandwidth <= 0) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => self::$invalid_data_msg,
                ]);
            }

            $content = [
                'bandwidth' => $bandwidth,
            ];
        } else {
            return $response->withJson([
                'ret' => 0,
                'msg' => self::$invalid_data_msg,
            ]);
        }

        $limit = [
            'class_required' => $class_required,
            'node_group_required' => $node_group_required,
            'new_user_required' => $new_user_required,
        ];

        $product->type = $type;
        $product->name = $name;
        $product->price = $price;
        $product->content = json_encode($content);
        $product->limit = json_encode($limit);
        $product->stock = $stock;
        $product->status = $status;
        $product->update_time = time();
        $product->save();

        return $response->withJson([
            'ret' => 1,
            'msg' => '更新成功',
        ]);
    }

    public function delete(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $product_id = $args['id'];
        $product = (new Product())->find($product_id);

        if ($product === null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '商品不存在',
            ]);
        }

        $product->delete();

        return $response->withJson([
            'ret' => 1,
            'msg' => '删除成功',
        ]);
    }

    public function copy(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $old_product_id = $args['id'];
        $old_product = (new Product())->find($old_product_id);

        if ($old_product === null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '商品不存在',
            ]);
        }

        $new_product = $old_product->replicate([
            'create_time',
            'update_time',
        ]);
        $new_product->name .= ' (副本)';
        $new_product->create_time = time();
        $new_product->update_time = time();
        $new_product->sale_count = 0;
        $new_product->save();

        return $response->withJson([
            'ret' => 1,
            'msg' => '复制成功',
        ]);
    }

    public function ajax(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $products = (new Product())->orderBy('id', 'desc')->get();

        foreach ($products as $product) {
            $product->op = '<button class="btn btn-red" id="delete-product-' . $product->id . '"
             onclick="deleteProduct(' . $product->id . ')">删除</button>
            <button class="btn btn-orange" id="copy-product-' . $product->id . '"
             onclick="copyProduct(' . $product->id . ')">复制</button>
            <a class="btn btn-primary" href="/admin/product/' . $product->id . '/edit">编辑</a>';
            $product->name = htmlspecialchars((string) $product->name, ENT_QUOTES, 'UTF-8');
            $product->type = htmlspecialchars((string) $product->type(), ENT_QUOTES, 'UTF-8');
            $product->status = $product->status();
            $product->create_time = Tools::toDateTime($product->create_time);
            $product->update_time = Tools::toDateTime($product->update_time);
            $product->stock = $product->stock();
        }

        return $response->withJson([
            'products' => $products,
        ]);
    }
}
