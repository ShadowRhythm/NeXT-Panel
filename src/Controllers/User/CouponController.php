<?php

declare(strict_types=1);

namespace App\Controllers\User;

use App\Controllers\BaseController;
use App\Models\Order;
use App\Models\Product;
use App\Models\UserCoupon;
use App\Services\I18n;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function array_map;
use function explode;
use function in_array;
use function is_object;
use function json_decode;
use function max;
use function property_exists;
use function round;
use function time;
use function trim;

final class CouponController extends BaseController
{
    public function check(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $locale = I18n::getCurrentLocale($this->user);
        $coupon_raw = trim((string) $this->antiXss->xss_clean($request->getParam('coupon')));
        $product_id = trim((string) $this->antiXss->xss_clean($request->getParam('product_id')));
        $invalid_coupon_msg = I18n::trans('user.coupon_invalid', $locale);

        if ($coupon_raw === '' || $product_id === '') {
            return $response->withJson([
                'ret' => 0,
                'msg' => $invalid_coupon_msg,
            ]);
        }

        $coupon = (new UserCoupon())->where('code', $coupon_raw)->first();

        if ($coupon === null || ((int) $coupon->expire_time !== 0 && (int) $coupon->expire_time < time())) {
            return $response->withJson([
                'ret' => 0,
                'msg' => $invalid_coupon_msg,
            ]);
        }

        if (! $coupon->allowsUser($this->user)) {
            return $response->withJson([
                'ret' => 0,
                'msg' => $invalid_coupon_msg,
            ]);
        }

        $product = (new Product())->where('id', $product_id)->first();

        if ($product === null) {
            return $response->withJson([
                'ret' => 0,
                'msg' => $invalid_coupon_msg,
            ]);
        }

        $limit = json_decode((string) $coupon->limit);
        if (! is_object($limit)) {
            return $response->withJson([
                'ret' => 0,
                'msg' => $invalid_coupon_msg,
            ]);
        }

        if (property_exists($limit, 'disabled') && (int) $limit->disabled === 1) {
            return $response->withJson([
                'ret' => 0,
                'msg' => $invalid_coupon_msg,
            ]);
        }

        $allowedProductIds = trim((string) ($limit->product_id ?? ''));
        if ($allowedProductIds !== '') {
            $productList = array_map('trim', explode(',', $allowedProductIds));
            if (! in_array($product_id, $productList, true)) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => $invalid_coupon_msg,
                ]);
            }
        }

        $user = $this->user;
        $use_limit = property_exists($limit, 'use_time') ? (int) $limit->use_time : -1;

        if ($use_limit > 0) {
            $user_use_count = (new Order())->where('user_id', $user->id)
                ->where('coupon', $coupon->code)
                ->where('status', '!=', 'cancelled')
                ->count();
            if ($user_use_count >= $use_limit) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => $invalid_coupon_msg,
                ]);
            }
        }

        $total_use_limit = property_exists($limit, 'total_use_time') ? (int) $limit->total_use_time : -1;

        if ($total_use_limit > 0 && $coupon->use_count >= $total_use_limit) {
            return $response->withJson([
                'ret' => 0,
                'msg' => $invalid_coupon_msg,
            ]);
        }

        $content = json_decode((string) $coupon->content);
        if (! is_object($content)) {
            return $response->withJson([
                'ret' => 0,
                'msg' => $invalid_coupon_msg,
            ]);
        }

        $value = (float) ($content->value ?? 0);
        if (($content->type ?? '') === 'percentage') {
            $discount = round((float) $product->price * $value / 100, 2);
        } else {
            $discount = round($value, 2);
        }

        $buy_price = max(0.0, round((float) $product->price - $discount, 2));

        return $response->withJson([
            'ret' => 1,
            'msg' => I18n::trans('user.coupon_available', $locale),
            'data' => [
                'coupon-code' => $coupon->code,
                'product-buy-discount' => $discount,
                'product-buy-total' => $buy_price,
            ],
        ]);
    }
}
