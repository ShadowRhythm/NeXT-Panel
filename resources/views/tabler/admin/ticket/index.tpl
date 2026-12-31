{include file='admin/header.tpl' page_title='工单列表' page_section='运营' page_subtitle='查看并回复用户工单'}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none">
            <div class="row align-items-center">
                <div class="col next-page-header-moved">
                    <h2 class="page-title">
                        <span class="home-title">工单列表</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">查看并回复用户工单</span>
                    </div>
                </div>
                <div class="col-auto ms-auto d-print-none">
                    <div class="btn-list">
                        <button id="open-create-ticket-btn" type="button" class="btn btn-primary">
                            <i class="icon ti ti-plus"></i>
                            新建工单
                        </button>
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

    <div class="modal modal-blur fade" id="create-ticket-dialog" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-dialog-scrollable" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">为用户创建工单</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label required" for="new-ticket-target">目标用户（ID 或邮箱）</label>
                        <input id="new-ticket-target" type="text" class="form-control"
                               placeholder="例如：123 或 user@example.com">
                    </div>
                    <div class="mb-3">
                        <label class="form-label required" for="new-ticket-title">工单标题</label>
                        <input id="new-ticket-title" type="text" class="form-control"
                               placeholder="请输入工单标题">
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="new-ticket-type">工单类型</label>
                        <select id="new-ticket-type" class="form-select">
                            <option value="account" selected>账户</option>
                            <option value="howto">使用</option>
                            <option value="billing">账单</option>
                            <option value="other">其他</option>
                        </select>
                    </div>
                    <div class="mb-3">
                        <label class="form-label required" for="new-ticket-comment">工单内容</label>
                        <textarea id="new-ticket-comment" class="form-control" rows="8"
                                  placeholder="纯文本内容，支持换行"></textarea>
                        <div class="form-hint">用户侧工单以纯文本显示，不支持 HTML / Markdown。</div>
                    </div>
                    <label class="form-check form-switch mb-0">
                        <input id="new-ticket-notify" class="form-check-input" type="checkbox" checked>
                        <span class="form-check-label">创建后立即通知用户（按用户通知设置发送邮件 / TG）</span>
                    </label>
                    <div id="create-ticket-error" class="alert alert-danger d-none mt-3 mb-0 py-2 px-3"></div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn me-auto" data-bs-dismiss="modal">取消</button>
                    <button id="confirm-create-ticket-btn" type="button" class="btn btn-primary">创建工单</button>
                </div>
            </div>
        </div>
    </div>

    {include file='datatable.tpl'}

    <script>
        tableConfig.ajax = {
            url: '/admin/ticket/ajax',
            type: 'POST',
            dataSrc: 'tickets'
        };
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
        let createTicketDialog = null;

        function getCreateTicketDialog() {
            if (!createTicketDialog) {
                const el = document.getElementById('create-ticket-dialog');
                const ModalCtor = (typeof Modal !== 'undefined' && Modal)
                    || (typeof bootstrap !== 'undefined' && bootstrap.Modal)
                    || (typeof tabler !== 'undefined' && (tabler.Modal || (tabler.bootstrap && tabler.bootstrap.Modal)));
                if (ModalCtor && el) {
                    createTicketDialog = new ModalCtor(el);
                }
            }
            return createTicketDialog;
        }

        function loadTable() {
            table;
        }

        $('#open-create-ticket-btn').on('click', function () {
            $('#create-ticket-error').addClass('d-none').text('');
            const dialog = getCreateTicketDialog();
            if (dialog) {
                dialog.show();
            }
        });

        $('#new-ticket-target, #new-ticket-title, #new-ticket-comment').on('input', function () {
            $('#create-ticket-error').addClass('d-none').text('');
        });

        $('#confirm-create-ticket-btn').on('click', function () {
            const $btn = $(this);
            const target = $('#new-ticket-target').val().trim();
            const title = $('#new-ticket-title').val().trim();
            const type = $('#new-ticket-type').val();
            const comment = $('#new-ticket-comment').val().trim();
            const notify = $('#new-ticket-notify').is(':checked');

            if (!target) {
                $('#create-ticket-error').removeClass('d-none').text('请填写目标用户 ID 或邮箱');
                $('#new-ticket-target').trigger('focus');
                return;
            }
            if (!title) {
                $('#create-ticket-error').removeClass('d-none').text('工单标题不能为空');
                $('#new-ticket-title').trigger('focus');
                return;
            }
            if (!comment) {
                $('#create-ticket-error').removeClass('d-none').text('工单内容不能为空');
                $('#new-ticket-comment').trigger('focus');
                return;
            }
            $('#create-ticket-error').addClass('d-none').text('');

            $btn.prop('disabled', true).text('创建中...');

            $.ajax({
                url: '/admin/ticket',
                type: 'POST',
                dataType: 'json',
                data: {
                    target: target,
                    title: title,
                    type: type,
                    comment: comment,
                    notify: notify ? 1 : 0
                },
                success: function (data) {
                    const dialog = getCreateTicketDialog();
                    if (dialog) {
                        dialog.hide();
                    }
                    if (data.ret === 1) {
                        $('#new-ticket-target').val('');
                        $('#new-ticket-title').val('');
                        $('#new-ticket-comment').val('');
                        $('#new-ticket-type').val('account');
                        $('#new-ticket-notify').prop('checked', true);
                        $('#success-message').text(data.msg);
                        successDialog.show();
                        reloadTableAjax();
                    } else {
                        $('#fail-message').text(data.msg || '工单创建失败');
                        failDialog.show();
                    }
                },
                error: function () {
                    const dialog = getCreateTicketDialog();
                    if (dialog) {
                        dialog.hide();
                    }
                    $('#fail-message').text('请求失败，请稍后重试');
                    failDialog.show();
                },
                complete: function () {
                    $btn.prop('disabled', false).text('创建工单');
                }
            });
        });

        function closeTicket(ticket_id) {
            $('#notice-message').text('确定关闭此工单？');
            noticeDialog.show();
            $('#notice-confirm').off('click').on('click', function () {
                $.ajax({
                    url: "/admin/ticket/" + ticket_id + '/close',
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
                });
            });
        }

        function deleteTicket(ticket_id) {
            $('#notice-message').text('确定删除此工单？');
            noticeDialog.show();
            $('#notice-confirm').off('click').on('click', function () {
                $.ajax({
                    url: "/admin/ticket/" + ticket_id,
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

        function reloadTableAjax() {
            table.ajax.reload(null, false);
        }

        loadTable();
    </script>

{include file='admin/footer.tpl'}
