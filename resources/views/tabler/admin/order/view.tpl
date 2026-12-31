{include file='admin/header.tpl' page_title='订单 #'|cat:$order->id page_section='财务' page_subtitle='订单详情'}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none">
            <div class="row align-items-center">
                <div class="col next-page-header-moved">
                    <h2 class="page-title">
                        <span class="home-title">订单 #{$order->id}</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">订单详情</span>
                    </div>
                </div>
                <div class="col-auto">
                    <div class="btn-list">
                        <a href="/admin/user/{$order->user_id}/edit" target="_blank" rel="noopener noreferrer" class="btn btn-primary">
                            <i class="icon ti ti-user"></i>
                            查看关联用户
                        </a>
                        <a href="/admin/invoice/{$invoice->id}/view" target="_blank" rel="noopener noreferrer" class="btn btn-primary">
                            <i class="icon ti ti-file-dollar"></i>
                            查看关联账单
                        </a>
                        {if $order->product_type === 'tabp' || $order->product_type === 'time'}
                            <button id="admin-toggle-renew-btn" class="btn {if $order->auto_renew === 1}btn-red{else}btn-primary{/if}"
                                    hx-post="/admin/order/{$order->id}/toggle-renew"
                                    hx-swap="none">
                                <i class="icon ti ti-refresh"></i>
                                {if $order->auto_renew === 1}关闭自动续费{else}开启自动续费{/if}
                            </button>
                        {/if}
                        {if $can_activate}
                            <button type="button" class="btn btn-green" data-bs-toggle="modal"
                                    data-bs-target="#activate_order_confirm_dialog">
                                <i class="icon ti ti-player-play"></i>
                                {if $active_tabp_order !== null}强制激活{else}激活订单{/if}
                            </button>
                        {/if}
                        {if $order->status === 'pending_payment' || $order->status === 'pending_activation'}
                            <button href="#" class="btn btn-red" data-bs-toggle="modal"
                                    data-bs-target="#cancel_order_confirm_dialog">
                                <i class="icon ti ti-x"></i>
                                取消订单
                            </button>
                        {/if}
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            <div class="card">
                <div class="card-header">
                    <h3 class="card-title">基本信息</h3>
                </div>
                <div class="card-body">
                    <div class="datagrid">
                        <div class="datagrid-item">
                            <div class="datagrid-title">提交用户</div>
                            <div class="datagrid-content">{$order->user_id}</div>
                        </div>
                        <div class="datagrid-item">
                            <div class="datagrid-title">商品ID</div>
                            <div class="datagrid-content">{$order->product_id}</div>
                        </div>
                        <div class="datagrid-item">
                            <div class="datagrid-title">商品类型</div>
                            <div class="datagrid-content">{$order->product_type_text}</div>
                        </div>
                        <div class="datagrid-item">
                            <div class="datagrid-title">商品名称</div>
                            <div class="datagrid-content">{$order->product_name|escape}</div>
                        </div>
                        <div class="datagrid-item">
                            <div class="datagrid-title">订单优惠码</div>
                            <div class="datagrid-content">{$order->coupon|escape}</div>
                        </div>
                        <div class="datagrid-item">
                            <div class="datagrid-title">订单金额</div>
                            <div class="datagrid-content">{$order->price}</div>
                        </div>
                        <div class="datagrid-item">
                            <div class="datagrid-title">订单状态</div>
                            <div class="datagrid-content">{$order->status_text}</div>
                        </div>
                        {if $order->product_type === 'tabp' || $order->product_type === 'time'}
                            <div class="datagrid-item">
                                <div class="datagrid-title">自动续费</div>
                                <div class="datagrid-content">
                                    <span id="auto-renew-badge-container">
                                        <span id="auto-renew-badge" class="badge {if $order->auto_renew === 1}bg-green text-green-fg{elseif $order->auto_renew === 2}bg-danger text-danger-fg{else}bg-secondary text-secondary-fg{/if}">
                                            {$order->auto_renew_text}
                                        </span>
                                    </span>
                                </div>
                            </div>
                        {/if}
                        <div class="datagrid-item">
                            <div class="datagrid-title">创建时间</div>
                            <div class="datagrid-content">{$order->create_time}</div>
                        </div>
                        <div class="datagrid-item">
                            <div class="datagrid-title">更新时间</div>
                            <div class="datagrid-content">{$order->update_time}</div>
                        </div>
                    </div>
                </div>
            </div>
            <div class="card my-3">
                <div class="card-header">
                    <h3 class="card-title">商品内容</h3>
                </div>
                <div class="card-body">
                    <div class="datagrid">
                        {if $order->product_type === 'tabp' || $order->product_type === 'time'}
                            <div class="datagrid-item">
                                <div class="datagrid-title">商品时长 (天)</div>
                                <div class="datagrid-content">{$order->content->time}</div>
                            </div>
                            <div class="datagrid-item">
                                <div class="datagrid-title">等级时长 (天)</div>
                                <div class="datagrid-content">{$order->content->class_time}</div>
                            </div>
                            <div class="datagrid-item">
                                <div class="datagrid-title">等级</div>
                                <div class="datagrid-content">{$order->content->class}</div>
                            </div>
                        {/if}
                        {if $order->product_type === 'tabp' || $order->product_type === 'bandwidth'}
                            <div class="datagrid-item">
                                <div class="datagrid-title">可用流量 (GB)</div>
                                <div class="datagrid-content">{$order->content->bandwidth}</div>
                            </div>
                        {/if}
                        {if $order->product_type === 'tabp' || $order->product_type === 'time'}
                            <div class="datagrid-item">
                                <div class="datagrid-title">用户分组</div>
                                <div class="datagrid-content">{$order->content->node_group}</div>
                            </div>
                            <div class="datagrid-item">
                                <div class="datagrid-title">速率限制 (Mbps)</div>
                                <div class="datagrid-content">
                                    {if $order->content->speed_limit === '0'}
                                        不限制
                                    {else}
                                        {$order->content->speed_limit}
                                    {/if}
                                </div>
                            </div>
                            <div class="datagrid-item">
                                <div class="datagrid-title">同时连接IP限制</div>
                                <div class="datagrid-content">
                                    {if $order->content->ip_limit === '0'}
                                        不限制
                                    {else}
                                        {$order->content->ip_limit}
                                    {/if}
                                </div>
                            </div>
                        {/if}
                    </div>
                </div>
            </div>
            <div class="card my-3">
                <div class="card-header">
                    <h3 class="card-title">关联账单</h3>
                </div>
                <div class="card-body">
                    <div class="datagrid">
                        <div class="datagrid-item">
                            <div class="datagrid-title">账单内容</div>
                            <div class="datagrid-content">
                                <div class="table-responsive">
                                    <table id="invoice_content_table" class="table table-vcenter card-table">
                                        <thead>
                                        <tr>
                                            <th>名称</th>
                                            <th>价格</th>
                                        </tr>
                                        </thead>
                                        <tbody>
                                        {foreach $invoice->content as $invoice_content}
                                            <tr>
                                                <td>{$invoice_content->name|escape}</td>
                                                <td>{$invoice_content->price}</td>
                                            </tr>
                                        {/foreach}
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                        {if $invoice->raw_status === 'partially_paid'}
                            <div class="datagrid-item">
                                <div class="datagrid-title">已收金额</div>
                                <div class="datagrid-content">{$invoice->already_collected}</div>
                            </div>
                            <div class="datagrid-item">
                                <div class="datagrid-title">待付金额</div>
                                <div class="datagrid-content">{$invoice->price}</div>
                            </div>
                        {else}
                            <div class="datagrid-item">
                                <div class="datagrid-title">账单金额</div>
                                <div class="datagrid-content">{$invoice->price}</div>
                            </div>
                        {/if}
                        <div class="datagrid-item">
                            <div class="datagrid-title">账单状态</div>
                            <div class="datagrid-content">{$invoice->status}</div>
                        </div>
                        <div class="datagrid-item">
                            <div class="datagrid-title">创建时间</div>
                            <div class="datagrid-content">{$invoice->create_time}</div>
                        </div>
                        <div class="datagrid-item">
                            <div class="datagrid-title">更新时间</div>
                            <div class="datagrid-content">{$invoice->update_time}</div>
                        </div>
                        <div class="datagrid-item">
                            <div class="datagrid-title">支付时间</div>
                            <div class="datagrid-content">{$invoice->pay_time}</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="modal modal-blur fade" id="activate_order_confirm_dialog" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-dialog-scrollable" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">{if $active_tabp_order !== null}强制激活订单{else}激活订单{/if}</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        {if $active_tabp_order !== null}
                            <p class="text-danger">
                                该用户当前已有生效中的 TABP 订单 #{$active_tabp_order->id}（{$active_tabp_order->product_name|escape}）。强制激活将把当前订单标记为「已被取代」并关闭其自动续费，立即启用本订单。
                            </p>
                            <p>确认强制激活此订单？</p>
                        {else}
                            <p>确认立即激活此订单？</p>
                        {/if}
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn me-auto" data-bs-dismiss="modal">取消</button>
                    <button id="confirm_activate" type="button" class="btn btn-green" data-bs-dismiss="modal">确认
                    </button>
                </div>
            </div>
        </div>
    </div>

    <div class="modal modal-blur fade" id="cancel_order_confirm_dialog" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-dialog-scrollable" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">取消订单</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <p>
                            确认取消此订单？
                        <p>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn me-auto" data-bs-dismiss="modal">取消</button>
                    <button id="confirm_cancel" type="button" class="btn btn-primary" data-bs-dismiss="modal">确认
                    </button>
                </div>
            </div>
        </div>
    </div>

    <script>
        $("#confirm_activate").click(function () {
            $.ajax({
                url: "/admin/order/{$order->id}/activate",
                type: 'POST',
                dataType: "json",
                success: function (data) {
                    if (data.ret === 1) {
                        $('#success-message').text(data.msg);
                        successDialog.show();
                    } else {
                        $('#fail-message').text(data.msg);
                        failDialog.show();
                    }
                },
                error: function (xhr) {
                    const msg = (xhr.responseJSON && xhr.responseJSON.msg) ? xhr.responseJSON.msg : '请求失败，请稍后重试';
                    $('#fail-message').text(msg);
                    failDialog.show();
                }
            })
        });

        $("#confirm_cancel").click(function () {
            $.ajax({
                url: "/admin/order/{$order->id}/cancel",
                type: 'POST',
                dataType: "json",
                success: function (data) {
                    if (data.ret === 1) {
                        $('#success-message').text(data.msg);
                        successDialog.show();
                    } else {
                        $('#fail-message').text(data.msg);
                        failDialog.show();
                    }
                }
            })
        });

        htmx.on("htmx:afterRequest", function (evt) {
            let btn = document.getElementById('admin-toggle-renew-btn');
            if (btn && evt.detail.successful) {
                if (btn.innerText.includes('关闭自动续费')) {
                    btn.classList.remove('btn-primary');
                    btn.classList.add('btn-red');
                } else if (btn.innerText.includes('开启自动续费')) {
                    btn.classList.remove('btn-red');
                    btn.classList.add('btn-primary');
                }
            }
        });
    </script>

    {include file='admin/footer.tpl'}
