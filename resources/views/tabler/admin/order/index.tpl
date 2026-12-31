{include file='admin/header.tpl' page_title='订单列表' page_section='财务' page_subtitle='管理客户订单'}

<div class="page-wrapper">
    <div class="modal modal-blur fade" id="search-gateway" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-dialog-scrollable" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">查找订单</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="form-group mb-3 row">
                        <label class="form-label col-3 col-form-label">网关订单号</label>
                        <div class="col">
                            <input id="gateway_order_id" type="text" class="form-control"
                                   placeholder="">
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn me-auto" data-bs-dismiss="modal">取消</button>
                    <button id="create-button" 
                        type="button" 
                        class="btn btn-primary" 
                        hx-post="/admin/order/search" 
                        hx-swap="none"
                        hx-vals='js:{
                            gateway_order_id: document.getElementById("gateway_order_id").value
                        }'>查找
                    </button>
                </div>
            </div>
        </div>
    </div>

    <div class="container-xl">
        <div class="page-header d-print-none">
            <div class="row align-items-center">
                <div class="col next-page-header-moved">
                    <h2 class="page-title">
                        <span class="home-title">订单列表</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">管理客户订单</span>
                    </div>
                </div>
                <div class="col-auto">
                    <div class="btn-list">
                        <a href="#" class="btn btn-primary" data-bs-toggle="modal"
                           data-bs-target="#search-gateway">
                            <i class="icon ti ti-search"></i>
                            查找
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            <div class="row row-deck row-cards">
                <div class="col-12">
                    <div class="card">
                        <div class="table-responsive">
                            <table id="data-table" class="table card-table table-vcenter text-nowrap datatable">
                                <thead>
                                <tr>
                                    {foreach $details['field'] as $key => $value}
                                        <th>{$value}</th>
                                    {/foreach}
                                </tr>
                                </thead>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    {include file='datatable.tpl'}

    <script>
        tableConfig.ajax = {
            url: '/admin/order/ajax',
            type: 'POST',
            dataSrc: function (json) { return json.orders; }
        };
        tableConfig.serverSide = true;
        tableConfig.order = [
            [1, 'desc']
        ];
        tableConfig.columnDefs = [
            {
                targets: [0],
                orderable: false
            }
        ];

        let table = new DataTable('#data-table', tableConfig);

        function loadTable() {
            table;
        }

        function deleteOrder(order_id) {
            $('#notice-message').text('确定删除此订单？');
            noticeDialog.show();
            $('#notice-confirm').off('click').on('click', function () {
                $.ajax({
                    url: "/admin/order/" + order_id,
                    type: 'DELETE',
                    dataType: "json",
                    success: function (data) {
                        if (data.ret === 1) {
                            $('#success-message').text(data.msg);
                            successDialog.show();
                            reloadTableAjax();
                        } else {
                            $('#fail-message').text(data.msg);
                            failDialog.show();
                        }
                    }
                })
            });
        }

        function activateOrder(order_id) {
            $('#notice-message').text('确定立即激活此订单？如果该用户已有未过期的生效中 TABP 套餐，将被标记为「已被取代」并关闭自动续费。');
            noticeDialog.show();
            $('#notice-confirm').off('click').on('click', function () {
                $.ajax({
                    url: "/admin/order/" + order_id + "/activate",
                    type: 'POST',
                    dataType: "json",
                    success: function (data) {
                        if (data.ret === 1) {
                            $('#success-message').text(data.msg);
                            successDialog.show();
                            reloadTableAjax();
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
        }

        function cancelOrder(order_id) {
            $('#notice-message').text('确定取消此订单？如果关联账单已支付，将会退款至用户余额。');
            noticeDialog.show();
            $('#notice-confirm').off('click').on('click', function () {
                $.ajax({
                    url: "/admin/order/" + order_id + "/cancel",
                    type: 'POST',
                    dataType: "json",
                    success: function (data) {
                        if (data.ret === 1) {
                            $('#success-message').text(data.msg);
                            successDialog.show();
                            reloadTableAjax();
                        } else {
                            $('#fail-message').text(data.msg);
                            failDialog.show();
                        }
                    }
                })
            });
        }

        function reloadTableAjax() {
            table.ajax.reload(null, false);
        }
		table.page.len(100).draw(); // 设置为100并刷新表格
        loadTable();
    </script>

    {include file='admin/footer.tpl'}
