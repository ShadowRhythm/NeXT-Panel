{include file='admin/header.tpl'}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none text-white">
            <div class="row align-items-center">
                <div class="col">
                    <h2 class="page-title">
                        <span class="home-title">群发邮件</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">按等级筛选用户并发送邮件通知（异步队列，不创建站内公告）</span>
                    </div>
                </div>
                <div class="col-auto ms-auto d-print-none">
                    <div class="btn-list">
                        <button id="open-send-confirm" type="button" class="btn btn-primary">
                            <i class="icon ti ti-send"></i>
                            发送邮件
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            <div class="row row-cards">
                <div class="col-md-9 col-sm-12">
                    <div class="card">
                        <div class="card-body">
                            <div class="mb-3">
                                <label class="form-label required" for="mail-subject">邮件主题</label>
                                <input id="mail-subject" type="text" class="form-control" maxlength="255"
                                       placeholder="请输入邮件主题">
                            </div>
                            <div class="mb-2">
                                <label class="form-label required" for="tinymce">邮件内容</label>
                                <form method="post">
                                    <textarea id="tinymce"></textarea>
                                </form>
                            </div>
                            <div class="form-hint">
                                邮件将套用系统通知模板（包含站点头部与收件人用户名）发送。
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-md-3 col-sm-12">
                    <div class="card mb-3">
                        <div class="card-body">
                            <h3 class="card-title">收件人筛选</h3>
                            <div class="mb-3">
                                <label class="form-label">用户等级</label>
                                <div class="form-selectgroup form-selectgroup-boxes d-flex flex-column gap-2">
                                    <label class="form-check">
                                        <input class="form-check-input filter-input" type="radio"
                                               name="class_filter_mode" value="all" checked>
                                        <span class="form-check-label">全部等级</span>
                                    </label>
                                    <label class="form-check">
                                        <input class="form-check-input filter-input" type="radio"
                                               name="class_filter_mode" value="in">
                                        <span class="form-check-label">指定等级（可多选）</span>
                                    </label>
                                    <label class="form-check">
                                        <input class="form-check-input filter-input" type="radio"
                                               name="class_filter_mode" value="gte">
                                        <span class="form-check-label">大于等于指定等级</span>
                                    </label>
                                </div>
                            </div>

                            <div class="mb-3 d-none" id="filter-classes-wrap">
                                <label class="form-label">选择等级</label>
                                <div class="d-flex flex-column gap-1">
                                    {foreach $class_counts as $item}
                                    <label class="form-check d-flex align-items-center justify-content-between mb-1">
                                        <span>
                                            <input class="form-check-input filter-input class-checkbox" type="checkbox"
                                                   value="{$item['class']}">
                                            <span class="form-check-label">LV.{$item['class']}</span>
                                        </span>
                                        <span class="badge bg-secondary-lt">{$item['count']} 人</span>
                                    </label>
                                    {/foreach}
                                </div>
                            </div>

                            <div class="mb-3 d-none" id="filter-min-class-wrap">
                                <label class="form-label" for="min_class">最低用户等级</label>
                                <input id="min_class" type="number" min="0" step="1" class="form-control filter-input"
                                       value="0">
                            </div>

                            <div class="hr-text my-3">
                                <span>状态过滤</span>
                            </div>

                            <div class="form-group mb-3 row align-items-center">
                                <span class="col">排除已封禁用户</span>
                                <span class="col-auto">
                                    <label class="form-check form-check-single form-switch mb-0">
                                        <input id="exclude_banned" class="form-check-input filter-input"
                                               type="checkbox" checked>
                                    </label>
                                </span>
                            </div>
                            <div class="form-group mb-3 row align-items-center">
                                <span class="col">仅未过期用户</span>
                                <span class="col-auto">
                                    <label class="form-check form-check-single form-switch mb-0">
                                        <input id="active_only" class="form-check-input filter-input"
                                               type="checkbox">
                                    </label>
                                </span>
                            </div>

                            <div class="alert alert-info mb-0 py-2 px-3">
                                <div class="d-flex align-items-center justify-content-between">
                                    <span>预计收件人数：</span>
                                    <span class="d-flex align-items-center gap-1">
                                        <strong id="recipient-count">-</strong> 人
                                        <button type="button" id="refresh-count"
                                                class="btn btn-sm btn-ghost-secondary btn-icon"
                                                title="刷新人数">
                                            <i class="ti ti-refresh"></i>
                                        </button>
                                    </span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="card">
                        <div class="card-body">
                            <h3 class="card-title">测试预览发送</h3>
                            <div class="mb-3">
                                <label class="form-label" for="test_email">接收测试邮箱</label>
                                <input id="test_email" type="email" class="form-control"
                                       value="{$default_test_email|escape:'html'}" placeholder="name@example.com">
                                <div class="form-hint">即时发送一封预览邮件，不会影响正式群发队列。</div>
                            </div>
                            <button id="send-test-mail" type="button" class="btn btn-outline-primary w-100">
                                <i class="icon ti ti-mail-forward"></i>
                                发送测试邮件
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="modal modal-blur fade" id="confirm-send-dialog" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-sm modal-dialog-centered" role="document">
        <div class="modal-content">
            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            <div class="modal-status bg-primary"></div>
            <div class="modal-body py-4">
                <h3 class="mb-2">确认群发邮件？</h3>
                <div class="text-secondary mb-2">
                    <div><strong>主题：</strong><span id="confirm-subject"></span></div>
                    <div><strong>筛选：</strong><span id="confirm-filter"></span></div>
                    <div><strong>预计发送：</strong><span id="confirm-count" class="text-primary fw-bold"></span> 人</div>
                </div>
                <div class="text-muted small">确认后将写入异步邮件队列，由后台定时任务自动发出。</div>
            </div>
            <div class="modal-footer">
                <div class="w-100">
                    <div class="row g-2">
                        <div class="col">
                            <button type="button" class="btn w-100" data-bs-dismiss="modal">取消</button>
                        </div>
                        <div class="col">
                            <button type="button" id="confirm-send-btn" class="btn btn-primary w-100">确认发送</button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

{include file='tinymce.tpl'}

<script>
{literal}
    let confirmSendDialog = null;
    let previewTimer = null;

    function getConfirmDialog() {
        if (!confirmSendDialog) {
            const ModalCtor = (typeof Modal !== 'undefined' && Modal)
                || (typeof bootstrap !== 'undefined' && bootstrap.Modal)
                || (typeof tabler !== 'undefined' && (tabler.Modal || (tabler.bootstrap && tabler.bootstrap.Modal)));
            if (ModalCtor) {
                confirmSendDialog = new ModalCtor(document.getElementById('confirm-send-dialog'));
            }
        }
        return confirmSendDialog;
    }

    function getFilterData() {
        const mode = $('input[name="class_filter_mode"]:checked').val();
        const classes = [];
        $('.class-checkbox:checked').each(function () {
            classes.push($(this).val());
        });

        return {
            class_filter_mode: mode,
            min_class: $('#min_class').val(),
            classes: classes,
            exclude_banned: $('#exclude_banned').is(':checked'),
            active_only: $('#active_only').is(':checked'),
        };
    }

    function getFilterSummary() {
        const data = getFilterData();
        let summary = '';
        if (data.class_filter_mode === 'all') {
            summary = '全部等级';
        } else if (data.class_filter_mode === 'gte') {
            summary = 'LV.' + (data.min_class || 0) + ' 及以上';
        } else {
            summary = data.classes.length > 0
                ? data.classes.map(c => 'LV.' + c).join(', ')
                : '未选择等级';
        }
        if (data.exclude_banned) summary += ' / 排除封禁';
        if (data.active_only) summary += ' / 仅未过期';
        return summary;
    }

    function toggleFilterInputs() {
        const mode = $('input[name="class_filter_mode"]:checked').val();
        $('#filter-classes-wrap').toggleClass('d-none', mode !== 'in');
        $('#filter-min-class-wrap').toggleClass('d-none', mode !== 'gte');
    }

    function refreshRecipientCount() {
        $('#recipient-count').text('...');
        return $.ajax({
            url: '/admin/mail/preview-count',
            type: 'POST',
            dataType: 'json',
            data: getFilterData(),
            success: function (data) {
                if (data.ret === 1) {
                    $('#recipient-count').text(data.count);
                } else {
                    $('#recipient-count').text('-');
                }
            },
            error: function () {
                $('#recipient-count').text('-');
            }
        });
    }

    function getEditorContent() {
        return tinyMCE.activeEditor ? tinyMCE.activeEditor.getContent() : '';
    }

    $(function () {
        toggleFilterInputs();
        refreshRecipientCount();

        $(document).on('change', 'input[name="class_filter_mode"]', function () {
            toggleFilterInputs();
            refreshRecipientCount();
        });

        $(document).on('change', '.class-checkbox, #exclude_banned, #active_only', function () {
            refreshRecipientCount();
        });

        $('#min_class').on('input change', function () {
            clearTimeout(previewTimer);
            previewTimer = setTimeout(refreshRecipientCount, 250);
        });

        $('#refresh-count').click(function () {
            refreshRecipientCount();
        });

        $('#send-test-mail').click(function () {
            const $btn = $(this);
            const testEmail = $('#test_email').val().trim();
            const subject = $('#mail-subject').val().trim();
            const content = getEditorContent();

            if (!testEmail) {
                $('#fail-message').text('请输入接收测试的邮箱地址');
                failDialog.show();
                return;
            }
            if (!subject) {
                $('#fail-message').text('邮件主题不能为空');
                failDialog.show();
                return;
            }
            if (!content || content.trim() === '') {
                $('#fail-message').text('邮件内容不能为空');
                failDialog.show();
                return;
            }

            $btn.prop('disabled', true);
            const origHtml = $btn.html();
            $btn.html('<span class="spinner-border spinner-border-sm me-2" role="status"></span>发送中...');

            $.ajax({
                url: '/admin/mail/test',
                type: 'POST',
                dataType: 'json',
                data: {
                    test_email: testEmail,
                    subject: subject,
                    content: content,
                },
                success: function (data) {
                    if (data.ret === 1) {
                        $('#success-message').text(data.msg);
                        successDialog.show();
                    } else {
                        $('#fail-message').text(data.msg);
                        failDialog.show();
                    }
                },
                error: function () {
                    $('#fail-message').text('请求失败，请稍后重试');
                    failDialog.show();
                },
                complete: function () {
                    $btn.prop('disabled', false).html(origHtml);
                }
            });
        });

        $('#open-send-confirm').click(function () {
            const subject = $('#mail-subject').val().trim();
            const content = getEditorContent();
            const filterData = getFilterData();

            if (!subject) {
                $('#fail-message').text('邮件主题不能为空');
                failDialog.show();
                return;
            }
            if (!content || content.trim() === '') {
                $('#fail-message').text('邮件内容不能为空');
                failDialog.show();
                return;
            }
            if (filterData.class_filter_mode === 'in' && filterData.classes.length === 0) {
                $('#fail-message').text('请至少选择一个用户等级');
                failDialog.show();
                return;
            }

            $('#confirm-subject').text(subject);
            $('#confirm-filter').text(getFilterSummary());
            $('#confirm-count').text('计算中...');

            refreshRecipientCount().done(function (data) {
                if (data.ret === 1) {
                    $('#confirm-count').text(data.count);
                    if (data.count === 0) {
                        $('#confirm-send-btn').prop('disabled', true);
                    } else {
                        $('#confirm-send-btn').prop('disabled', false);
                    }
                    const dialog = getConfirmDialog();
                    if (dialog) {
                        dialog.show();
                    }
                } else {
                    $('#fail-message').text('获取收件人数量失败');
                    failDialog.show();
                }
            });
        });

        $('#confirm-send-btn').click(function () {
            const $btn = $(this);
            const payload = Object.assign(getFilterData(), {
                subject: $('#mail-subject').val().trim(),
                content: getEditorContent(),
            });

            $btn.prop('disabled', true).text('正在入队...');

            $.ajax({
                url: '/admin/mail/send',
                type: 'POST',
                dataType: 'json',
                data: payload,
                success: function (data) {
                    const dialog = getConfirmDialog();
                    if (dialog) {
                        dialog.hide();
                    }
                    if (data.ret === 1) {
                        $('#success-message').text(data.msg);
                        successDialog.show();
                    } else {
                        $('#fail-message').text(data.msg);
                        failDialog.show();
                    }
                },
                error: function () {
                    const dialog = getConfirmDialog();
                    if (dialog) {
                        dialog.hide();
                    }
                    $('#fail-message').text('请求失败，请稍后重试');
                    failDialog.show();
                },
                complete: function () {
                    $btn.prop('disabled', false).text('确认发送');
                }
            });
        });
    });
{/literal}
</script>

{include file='admin/footer.tpl'}
