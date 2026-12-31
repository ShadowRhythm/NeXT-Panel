{include file='user/header.tpl'}

<main class="content">
    <div class="content-header ui-content-header">
        <div class="container">
            <h1 class="content-heading">订单确认</h1>
        </div>
    </div>
    <div class="container">
        <section class="content-inner margin-top-no">
            <div class="row">
                <div class="col-xx-12 col-sm-7">
                    <div class="card">
                        <div class="card-main">
                            <div class="card-inner">
                                <p class="card-heading">订单内容</p>
                                <dl class="detail-list">
                                    <dt>商品名称</dt>
                                    <dd>{$product->name|escape}</dd>
                                    <dt>商品类型</dt>
                                    <dd>{$product->type_text}</dd>
                                    {if $product->type !== 'bandwidth'}
                                        <dt>商品时长</dt>
                                        <dd>{$product->content->time|default:0} 天</dd>
                                        <dt>等级时长</dt>
                                        <dd>{$product->content->class_time|default:0} 天</dd>
                                        <dt>等级</dt>
                                        <dd>VIP {$product->content->class|default:0}</dd>
                                    {/if}
                                    {if $product->type !== 'time'}
                                        <dt>可用流量</dt>
                                        <dd>{$product->content->bandwidth|default:0} GB</dd>
                                    {/if}
                                    {if $product->type !== 'bandwidth'}
                                        <dt>端口速率</dt>
                                        <dd>{if ($product->content->speed_limit|default:'0') === '0' || $product->content->speed_limit === 0}无限制{else}{$product->content->speed_limit} Mbps{/if}</dd>
                                        <dt>同时连接 IP 数</dt>
                                        <dd>{if ($product->content->ip_limit|default:'0') === '0' || $product->content->ip_limit === 0}无限制{else}{$product->content->ip_limit} 个{/if}</dd>
                                    {/if}
                                </dl>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-xx-12 col-sm-5">
                    <div class="card">
                        <div class="card-main">
                            <div class="card-inner">
                                <p class="card-heading">您有优惠码吗？</p>
                                <div class="form-group form-group-label">
                                    <label class="floating-label" for="coupon">有的话，请在这里输入</label>
                                    <input class="form-control maxwidth-edit" id="coupon" type="text">
                                </div>
                                <button class="btn btn-flat btn-brand" type="button"
                                        hx-post="/user/coupon" hx-swap="none"
                                        hx-vals='js:{
                                            coupon: document.getElementById("coupon").value,
                                            product_id: {$product->id},
                                        }'>应用</button>
                            </div>
                            <div class="card-inner">
                                <p class="card-heading">价格明细（元）</p>
                                <dl class="detail-list">
                                    <dt>商品价格</dt>
                                    <dd>{$product->price}</dd>
                                    {if isset($is_upgrade) && $is_upgrade && ($upgrade_credit|default:0) > 0}
                                        <dt>旧套餐折抵</dt>
                                        <dd>-{$upgrade_credit}</dd>
                                    {/if}
                                    <dt>优惠码</dt>
                                    <dd id="coupon-code">无</dd>
                                    <dt>优惠额度</dt>
                                    <dd id="product-buy-discount">0</dd>
                                    <dt>总金额</dt>
                                    <dd class="shop-balance" id="product-buy-total">{if isset($is_upgrade) && $is_upgrade}{$upgrade_payable|default:$product->price}{else}{$product->price}{/if}</dd>
                                </dl>
                                {if $product->type === 'tabp'}
                                    <div class="checkbox switch margin-bottom">
                                        <label for="auto-renew">
                                            <input class="access-hide" id="auto-renew" type="checkbox"><span class="switch-toggle"></span>到期用余额自动续费
                                        </label>
                                    </div>
                                {/if}
                                <button class="btn btn-block btn-brand" type="button"
                                        hx-post="/user/order/create" hx-swap="none" hx-disabled-elt="this"
                                        hx-vals='js:{
                                            type: "product",
                                            coupon: document.getElementById("coupon") ? document.getElementById("coupon").value : "",
                                            product_id: {$product->id},
                                            auto_renew: document.getElementById("auto-renew")?.checked ? 1 : 0,
                                            is_upgrade: {if isset($is_upgrade) && $is_upgrade}1{else}0{/if},
                                        }'>{if isset($is_upgrade) && $is_upgrade}升级套餐{else}确认订单{/if}</button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>
    </div>
</main>

{include file='user/footer.tpl'}
