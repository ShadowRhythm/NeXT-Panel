<?php

declare(strict_types=1);

namespace App\Controllers\Admin;

use App\Controllers\BaseController;
use App\Models\UserCoupon;
use App\Utils\Tools;
use Exception;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function in_array;
use function is_numeric;
use function is_object;
use function json_decode;
use function json_encode;
use function property_exists;
use function time;
use function trim;

final class CouponController extends BaseController
{
    private static array $details = [
        'field' => [
            'op' => '操作',
            'id' => 'ID',
            'code' => '优惠码',
            'type' => '类型',
            'value' => '额度',
            'product_id' => '可用商品ID',
            'use_time' => '使用次数（每用户）',
            'total_use_time' => '使用次数（累计）',
            'new_user' => '仅限新用户使用',
            'disabled' => '已禁用',
            'use_count' => '总使用次数',
            'create_time' => '创建时间',
            'expire_time' => '过期时间',
        ],
        'create_dialog' => [
            [
                'id' => 'code',
                'info' => '优惠码',
                'type' => 'input',
                'placeholder' => '',
            ],
            [
                'id' => 'type',
                'info' => '优惠码类型',
                'type' => 'select',
                'select' => [
                    'percentage' => '百分比',
                    'fixed' => '固定金额',
                ],
            ],
            [
                'id' => 'value',
                'info' => '优惠码额度',
                'type' => 'input',
                'placeholder' => '',
            ],
            [
                'id' => 'product_id',
                'info' => '可用商品ID（多个ID以英文半角逗号分隔）',
                'type' => 'input',
                'placeholder' => '',
            ],
            [
                'id' => 'use_time',
                'info' => '每个用户可使用次数限制（小于0为不限）',
                'type' => 'input',
                'placeholder' => '-1',
            ],
            [
                'id' => 'total_use_time',
                'info' => '累计可使用次数限制（小于0为不限）',
                'type' => 'input',
                'placeholder' => '-1',
            ],
            [
                'id' => 'new_user',
                'info' => '仅限新用户使用',
                'type' => 'select',
                'select' => [
                    '1' => '启用',
                    '0' => '禁用',
                ],
            ],
            [
                'id' => 'generate_method',
                'info' => '生成方式',
                'type' => 'select',
                'select' => [
                    'char' => '指定字符',
                    'random' => '随机字符（无视优惠码参数）',
                    'char_random' => '指定字符+随机字符',
                ],
            ],
        ],
        'edit_dialog' => [
            [
                'id' => 'code',
                'info' => '优惠码',
                'type' => 'input',
                'placeholder' => '',
            ],
            [
                'id' => 'type',
                'info' => '优惠码类型',
                'type' => 'select',
                'select' => [
                    'percentage' => '百分比',
                    'fixed' => '固定金额',
                ],
            ],
            [
                'id' => 'value',
                'info' => '优惠码额度',
                'type' => 'input',
                'placeholder' => '',
            ],
            [
                'id' => 'product_id',
                'info' => '可用商品ID（多个ID以英文半角逗号分隔）',
                'type' => 'input',
                'placeholder' => '',
            ],
            [
                'id' => 'use_time',
                'info' => '每个用户可使用次数限制（小于0为不限）',
                'type' => 'input',
                'placeholder' => '-1',
            ],
            [
                'id' => 'total_use_time',
                'info' => '累计可使用次数限制（小于0为不限）',
                'type' => 'input',
                'placeholder' => '-1',
            ],
            [
                'id' => 'new_user',
                'info' => '仅限新用户使用',
                'type' => 'select',
                'select' => [
                    '1' => '启用',
                    '0' => '禁用',
                ],
            ],
            [
                'id' => 'disabled',
                'info' => '是否禁用',
                'type' => 'select',
                'select' => [
                    '0' => '否',
                    '1' => '是',
                ],
            ],
        ],
    ];

    /**
     * 后台优惠码页面
     *
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        return $response->write(
            $this->view()
                ->assign('details', self::$details)
                ->fetch('admin/coupon.tpl')
        );
    }

    /**
     * 添加优惠码
     */
    public function add(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $code = trim((string) $request->getParam('code'));
        $type = trim((string) $request->getParam('type'));
        $value = $request->getParam('value');
        $product_id = trim((string) $request->getParam('product_id'));
        $use_time = $request->getParam('use_time');
        $total_use_time = $request->getParam('total_use_time');
        $new_user = (int) $request->getParam('new_user');
        $generate_method = (string) $request->getParam('generate_method');
        $expire_time = $request->getParam('expire_time');

        if ($code === '' && in_array($generate_method, ['char', 'char_random'], true)) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '优惠码不能为空',
            ]);
        }

        $hasExpire = ($expire_time !== '' && $expire_time !== null && (! is_numeric($expire_time) || (int) $expire_time !== 0));
        if (! in_array($type, ['percentage', 'fixed'], true) ||
            ! is_numeric($value) ||
            (float) $value < 0 ||
            ($hasExpire && (! is_numeric($expire_time) || (int) $expire_time < time()))
        ) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '无效的优惠码参数',
            ]);
        }

        if ($generate_method === 'char' && (new UserCoupon())->where('code', $code)->count() !== 0) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '优惠码已存在',
            ]);
        }

        if ($generate_method === 'char_random') {
            $code .= Tools::genRandomChar();

            if ((new UserCoupon())->where('code', $code)->count() !== 0) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => '出现了一些问题，请稍后重试',
                ]);
            }
        }

        if ($generate_method === 'random') {
            $code = Tools::genRandomChar();

            if ((new UserCoupon())->where('code', $code)->count() !== 0) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => '出现了一些问题，请稍后重试',
                ]);
            }
        }

        $content = [
            'type' => $type,
            'value' => $value,
        ];

        $limit = [
            'product_id' => $product_id,
            'use_time' => $use_time,
            'total_use_time' => $total_use_time,
            'new_user' => $new_user,
            'disabled' => 0,
        ];

        $coupon = new UserCoupon();
        $coupon->code = $code;
        $coupon->content = json_encode($content);
        $coupon->limit = json_encode($limit);
        $coupon->create_time = time();
        $coupon->expire_time = $hasExpire ? (int) $expire_time : 0;

        $coupon->save();

        return $response->withJson([
            'ret' => 1,
            'msg' => '优惠码 ' . $code . ' 添加成功',
        ]);
    }

    public function getCoupon(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $coupon_id = $args['id'];
        $coupon = (new UserCoupon())->find($coupon_id);

        if ($coupon === null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '优惠码不存在',
            ]);
        }

        $content = json_decode((string) $coupon->content);
        if (! is_object($content)) {
            $content = (object) [];
        }
        $limit = json_decode((string) $coupon->limit);
        if (! is_object($limit)) {
            $limit = (object) [];
        }

        return $response->withJson([
            'ret' => 1,
            'coupon' => [
                'id' => $coupon->id,
                'code' => $coupon->code,
                'type' => $content->type ?? 'percentage',
                'value' => (string) ($content->value ?? ''),
                'product_id' => (string) ($limit->product_id ?? ''),
                'use_time' => (string) ($limit->use_time ?? '-1'),
                'total_use_time' => (string) ($limit->total_use_time ?? '-1'),
                'new_user' => (string) ($limit->new_user ?? 0),
                'disabled' => (string) ($limit->disabled ?? 0),
                'expire_time' => (int) $coupon->expire_time,
            ],
        ]);
    }

    public function update(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $coupon_id = $args['id'];
        $coupon = (new UserCoupon())->find($coupon_id);

        if ($coupon === null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '优惠码不存在',
            ]);
        }

        $code = trim((string) $request->getParam('code'));
        $type = (string) $request->getParam('type');
        $value = $request->getParam('value');
        $product_id = trim((string) $request->getParam('product_id'));
        $use_time = $request->getParam('use_time');
        $total_use_time = $request->getParam('total_use_time');
        $new_user = (int) $request->getParam('new_user');
        $disabled = (int) $request->getParam('disabled');
        $expire_time = $request->getParam('expire_time');

        if ($code === '') {
            return $response->withJson([
                'ret' => 0,
                'msg' => '优惠码不能为空',
            ]);
        }

        if (! in_array($type, ['percentage', 'fixed'], true) || ! is_numeric($value) || (float) $value < 0) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '无效的优惠码参数',
            ]);
        }

        if ((new UserCoupon())->where('code', $code)->where('id', '<>', $coupon_id)->count() !== 0) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '优惠码已存在',
            ]);
        }

        $content = [
            'type' => $type,
            'value' => $value,
        ];

        $limit = [
            'product_id' => $product_id,
            'use_time' => $use_time === '' ? -1 : $use_time,
            'total_use_time' => $total_use_time === '' ? -1 : $total_use_time,
            'new_user' => $new_user,
            'disabled' => $disabled,
        ];

        $coupon->code = $code;
        $coupon->content = json_encode($content);
        $coupon->limit = json_encode($limit);

        if ($expire_time !== '' && $expire_time !== null && (int) $expire_time > 0) {
            $coupon->expire_time = (int) $expire_time;
        } else {
            $coupon->expire_time = 0;
        }

        if (! $coupon->save()) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '修改失败',
            ]);
        }

        return $response->withJson([
            'ret' => 1,
            'msg' => '优惠码 ' . $code . ' 修改成功',
        ]);
    }

    public function delete(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $coupon_id = $args['id'];
        $coupon = (new UserCoupon())->find($coupon_id);

        if ($coupon === null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '优惠码不存在',
            ]);
        }

        $coupon->delete();

        return $response->withJson([
            'ret' => 1,
            'msg' => '删除成功',
        ]);
    }

    public function disable(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $coupon_id = $args['id'];
        $coupon = (new UserCoupon())->find($coupon_id);

        if ($coupon === null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '优惠码不存在',
            ]);
        }

        $limit = json_decode((string) $coupon->limit);
        if (! is_object($limit)) {
            $limit = (object) [];
        }
        $limit->disabled = 1;
        $coupon->limit = json_encode($limit);
        $coupon->save();

        return $response->withJson([
            'ret' => 1,
            'msg' => '禁用成功',
        ]);
    }

    /**
     * 后台商品优惠码页面 AJAX
     */
    public function ajax(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $coupons = (new UserCoupon())->orderBy('id', 'desc')->get();

        foreach ($coupons as $coupon) {
            $content = json_decode((string) $coupon->content);
            if (! is_object($content)) {
                $content = (object) [];
            }
            $limit = json_decode((string) $coupon->limit);
            if (! is_object($limit)) {
                $limit = (object) [];
            }

            $coupon->op = '<button class="btn btn-primary" id="edit-coupon-' . $coupon->id . '"
                onclick="editCoupon(' . $coupon->id . ')">编辑</button>
                <button class="btn btn-red" id="delete-coupon-' . $coupon->id . '"
                onclick="deleteCoupon(' . $coupon->id . ')">删除</button>' .
                ((int) ($limit->disabled ?? 0) !== 1 ? '
                <button class="btn btn-orange" id="disable-coupon-' .
                    $coupon->id . '" onclick="disableCoupon(' . $coupon->id . ')">禁用</button>' : '');

            $coupon->type = $coupon->type();
            $coupon->value = $content->value ?? '';
            $coupon->product_id = $limit->product_id ?? '';
            $coupon->use_time = (int) ($limit->use_time ?? -1) < 0 ? '不限次数' : $limit->use_time;
            $coupon->total_use_time = ! property_exists($limit, 'total_use_time') ||
            (int) $limit->total_use_time < 0 ? '不限次数' : $limit->total_use_time;
            $coupon->new_user = $coupon->isNewUserOnly() ? '是' : '否';
            $coupon->disabled = (int) ($limit->disabled ?? 0) === 1 ? '是' : '否';
            $coupon->create_time = Tools::toDateTime((int) $coupon->create_time);
            $coupon->expire_time = (int) $coupon->expire_time === 0 ? '永久有效' : Tools::toDateTime((int) $coupon->expire_time);
        }

        return $response->withJson([
            'coupons' => $coupons,
        ]);
    }
}
