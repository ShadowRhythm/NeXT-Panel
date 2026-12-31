{capture name='next_page_title'}{trans key='user.invoice_no' id=$invoice->id}{/capture}
{include file='user/header.tpl' page_title=$smarty.capture.next_page_title page_section='common.shop'|trans page_subtitle='user.invoice_details'|trans}

{literal}
<style>
    .gateway-masonry {
        padding: 2px;
        margin: -2px;
    }

    @media (min-width: 992px) {
        .gateway-masonry {
            column-count: 2;
            column-gap: var(--tblr-gutter-x, 1rem);
        }
    }

    .gateway-masonry-item {
        display: inline-block;
        width: 100%;
        vertical-align: top;
        break-inside: avoid;
        -webkit-column-break-inside: avoid;
        page-break-inside: avoid;
        margin-bottom: var(--tblr-gutter-y, 1rem);
    }
</style>
{/literal}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none">
            <div class="row align-items-center">
                <div class="col next-page-header-moved">
                    <h2 class="page-title">
                        <span class="home-title my-3">{trans key='user.invoice_no' id=$invoice->id}</span>
                    </h2>
                    <div class="page-pretitle">
                        <span class="home-subtitle">{trans key='user.invoice_details'}</span>
                    </div>
                </div>
                <div class="col-auto ms-auto d-print-none">
                    <div class="btn-list">
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            <div class="row row-cards">
                {if $invoice->status === 'unpaid' || $invoice->status === 'partially_paid'}
                <div class="col-sm-12 col-md-6 col-lg-6">
                {else}
                <div class="col-md-12">
                {/if}
                    <div class="card">
                        <div class="card-header">
                            <h3 class="card-title">{trans key='user.basic_info'}</h3>
                        </div>
                        <div class="card-body">
                            <div class="datagrid">
                                <div class="datagrid-item">
                                    <div class="datagrid-title">{trans key='user.order_id'}</div>
                                    <div class="datagrid-content">{$invoice->order_id}</div>
                                </div>
                                <div class="datagrid-item">
                                    <div class="datagrid-title">{trans key='user.order_amount'}</div>
                                    <div class="datagrid-content">{$invoice->price}</div>
                                </div>
                                <div class="datagrid-item">
                                    <div class="datagrid-title">{trans key='user.order_status'}</div>
                                    <div class="datagrid-content">{$invoice->status_text}</div>
                                </div>
                                <div class="datagrid-item">
                                    <div class="datagrid-title">{trans key='user.create_time'}</div>
                                    <div class="datagrid-content">{$invoice->create_time}</div>
                                </div>
                                <div class="datagrid-item">
                                    <div class="datagrid-title">{trans key='user.update_time'}</div>
                                    <div class="datagrid-content">{$invoice->update_time}</div>
                                </div>
                                <div class="datagrid-item">
                                    <div class="datagrid-title">{trans key='user.payment_time'}</div>
                                    <div class="datagrid-content">{$invoice->pay_time}</div>
                                </div>
                                {if $invoice->status === 'paid_gateway'}
                                <div class="datagrid-item">
                                    <div class="datagrid-title">{trans key='user.gateway_trade_no'}</div>
                                    <div class="datagrid-content">{$paylist->tradeno}</div>
                                </div>
                                {/if}
                            </div>
                        </div>
                    </div>
                    <div class="card my-3">
                        <div class="card-header">
                            <h3 class="card-title">{trans key='user.invoice_details'}</h3>
                        </div>
                        <div class="card-body">
                            <div class="table-responsive">
                                <table id="invoice_content_table" class="table table-vcenter card-table">
                                    <thead>
                                    <tr>
                                        <th>{trans key='user.name'}</th>
                                        <th>{trans key='user.price'}</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                        {foreach $invoice_content as $invoice_content_detail}
                                        <tr>
                                            <td>{$invoice_content_detail->name}</td>
                                            <td>{$invoice_content_detail->price}</td>
                                        </tr>
                                        {/foreach}
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
                {if $invoice->status === 'unpaid' || $invoice->status === 'partially_paid'}
                <div class="col-sm-12 col-md-6 col-lg-6">
                    {if $invoice->type === 'topup' && count($payments) === 0}
                    <div class="card">
                        <div class="card-body text-secondary">
                            {trans key='user.no_payment_method'}
                        </div>
                    </div>
                    {else}
                    <div class="gateway-masonry" id="gateway">
                        {if $invoice->type !== 'topup'}
                        <div class="gateway-masonry-item">
                            <div class="card" id="balance">
                                <div class="card-body">
                                    <h4 class="mb-2">
                                        <i class="ti ti-coins icon me-1"></i>
                                        {trans key='user.balance_payment'}
                                    </h4>
                                    <p class="text-secondary small mb-3">
                                        {trans key='user.current_available_balance'}<code>{$user->money}</code> {trans key='user.cny'}
                                    </p>
                                    <button class="btn btn-primary w-100" type="button"
                                            hx-post="/user/invoice/pay_balance" hx-swap="none"
                                            hx-vals='js:{
                                                invoice_id: {$invoice->id},
                                            }'>
                                        <i class="icon ti ti-coin me-1"></i> {trans key='user.pay'}
                                    </button>
                                </div>
                            </div>
                        </div>
                        {/if}
                        {foreach from=$payments item=payment}
                        <div class="gateway-masonry-item">
                            <div class="card">
                                <div class="card-body">
                                    {$payment_name = $payment::_name()}
                                    {include file="../../gateway/$payment_name.tpl"}
                                </div>
                            </div>
                        </div>
                        {/foreach}
                    </div>
                    {/if}
                </div>
                {/if}
            </div>
        </div>
    </div>

    {include file='user/footer.tpl'}

    {if $awaits_payment}
    <script>
        const _invoiceStatusUrl = '/user/invoice/{$invoice->id}/status';
        {literal}
        (function () {
            let checks = 0;
            const maxChecks = 120;
            const timer = setInterval(function () {
                if (document.hidden) {
                    return;
                }
                checks++;
                if (checks > maxChecks) {
                    clearInterval(timer);
                    return;
                }
                fetch(_invoiceStatusUrl, {
                    credentials: 'same-origin',
                    headers: { 'Accept': 'application/json' },
                })
                    .then(function (resp) { return resp.ok ? resp.json() : null; })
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
