{include file='user/header.tpl'}

<main class="content">
    <div class="content-header ui-content-header">
        <div class="container">
            <h1 class="content-heading">账单 #{$invoice->id}</h1>
        </div>
    </div>
    <div class="container">
        <section class="content-inner margin-top-no">
            {$payable = $invoice->status === 'unpaid' || $invoice->status === 'partially_paid'}
            <div class="row">
                <div class="col-xx-12{if $payable} col-sm-7{/if}">
                    <div class="card">
                        <div class="card-main">
                            <div class="card-inner">
                                <p class="card-heading">基本信息</p>
                                <dl class="detail-list">
                                    <dt>订单 ID</dt>
                                    <dd>{$invoice->order_id}</dd>
                                    <dt>账单金额</dt>
                                    <dd class="shop-balance">{$invoice->price}</dd>
                                    <dt>账单状态</dt>
                                    <dd>{$invoice->status_text}</dd>
                                    <dt>创建时间</dt>
                                    <dd>{$invoice->create_time}</dd>
                                    <dt>更新时间</dt>
                                    <dd>{$invoice->update_time}</dd>
                                    {if ! $payable}
                                        <dt>支付时间</dt>
                                        <dd>{$invoice->pay_time}</dd>
                                    {/if}
                                    {if $paylist}
                                        <dt>支付网关单号</dt>
                                        <dd>{$paylist->tradeno}</dd>
                                    {/if}
                                </dl>
                                {if $payable}
                                    <button class="btn btn-flat" type="button" hx-post="/user/order/{$invoice->order_id}/cancel" hx-swap="none"
                                            hx-confirm="确定要取消这个订单吗？">取消订单</button>
                                {/if}
                            </div>
                            <div class="card-inner">
                                <p class="card-heading">账单详情</p>
                                <div class="table-responsive table-user">
                                    <table class="table table-hover">
                                        <tr>
                                            <th>名称</th>
                                            <th>价格</th>
                                        </tr>
                                        {foreach $invoice_content as $invoice_content_detail}
                                            <tr>
                                                <td>{$invoice_content_detail->name|escape}</td>
                                                <td>{$invoice_content_detail->price}</td>
                                            </tr>
                                        {/foreach}
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                {if $payable}
                    <div class="col-xx-12 col-sm-5">
                        {if $invoice->type !== 'topup'}
                            <div class="card">
                                <div class="card-main">
                                    <div class="card-inner">
                                        <p class="card-heading">余额支付</p>
                                        <p><i class="icon icon-lg">attach_money</i>当前余额：<span class="shop-balance">{$user->money}</span> 元</p>
                                        <button class="btn btn-block btn-brand" type="button"
                                                hx-post="/user/invoice/pay_balance" hx-swap="none" hx-disabled-elt="this"
                                                hx-vals='js:{
                                                    invoice_id: {$invoice->id},
                                                }'>用余额支付</button>
                                    </div>
                                </div>
                            </div>
                        {/if}
                        {foreach $payments as $payment}
                            {$payment_name = $payment::_name()}
                            <div class="card">
                                <div class="card-main">
                                    {include file="gateway/$payment_name.tpl"}
                                </div>
                            </div>
                        {foreachelse}
                            {if $invoice->type === 'topup'}
                                <div class="card">
                                    <div class="card-main">
                                        <div class="card-inner">
                                            <p>暂无可用支付方式</p>
                                        </div>
                                    </div>
                                </div>
                            {/if}
                        {/foreach}
                    </div>
                {/if}
            </div>
        </section>
    </div>
</main>

{include file='user/footer.tpl'}

{if $awaits_payment}
<script>
    const _invoiceStatusUrl = '/user/invoice/{$invoice->id}/status';
    {literal}
    (function () {
        let checks = 0;
        const maxChecks = 120;
        const timer = setInterval(function () {
            if (document.hidden) return;
            if (++checks > maxChecks) {
                clearInterval(timer);
                return;
            }
            fetch(_invoiceStatusUrl, { credentials: 'same-origin' })
                .then(function (r) { return r.ok ? r.json() : null; })
                .then(function (data) {
                    if (data && data.waiting === false) {
                        clearInterval(timer);
                        window.location.reload();
                    }
                })
                .catch(function () {});
        }, 5000);
    })();
    {/literal}
</script>
{/if}
