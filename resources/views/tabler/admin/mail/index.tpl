{include file='admin/header.tpl' page_title='群发邮件' page_section='运营' page_subtitle='按等级筛选用户并发送邮件通知（异步队列，不创建站内公告）'}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none">
            <div class="row align-items-center">
                <div class="col next-page-header-moved">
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
                                <label class="form-label" for="template-select">邮件模板</label>
                                <div class="row g-2 align-items-center">
                                    <div class="col">
                                        <select id="template-select" class="form-select">
                                            <option value="">选择已保存的模板...</option>
                                        </select>
                                    </div>
                                    <div class="col-auto">
                                        <div class="btn-list flex-nowrap">
                                            <button id="load-template-btn" type="button" class="btn btn-outline-primary" disabled>
                                                <i class="icon ti ti-download"></i>
                                                载入
                                            </button>
                                            <button id="open-save-template-btn" type="button" class="btn btn-outline-secondary">
                                                <i class="icon ti ti-device-floppy"></i>
                                                保存为模板
                                            </button>
                                            <button id="open-delete-template-btn" type="button" class="btn btn-outline-danger btn-icon" title="删除选中模板" disabled>
                                                <i class="icon ti ti-trash"></i>
                                            </button>
                                        </div>
                                    </div>
                                </div>
                                <div id="template-hint" class="form-hint">可将常用主题和正文保存为模板，下次一键载入。</div>
                            </div>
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
                                    <label class="form-check">
                                        <input class="form-check-input filter-input" type="radio"
                                               name="class_filter_mode" value="targets">
                                        <span class="form-check-label">指定用户（ID 或邮箱）</span>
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

                            <div class="mb-3 d-none" id="filter-targets-wrap">
                                <label class="form-label" for="target_users">指定用户列表</label>
                                <textarea id="target_users" class="form-control filter-input" rows="4"
                                          placeholder="输入用户 ID 或邮箱，支持逗号、空格或换行分隔&#10;例如：12, 34, user@example.com"></textarea>
                                <div class="form-hint">同时支持用户 ID 与邮箱混填，自动去重。</div>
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
                <div class="text-secondary small">确认后将写入异步邮件队列，由后台定时任务自动发出。</div>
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

<div class="modal modal-blur fade" id="save-template-dialog" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-sm modal-dialog-centered" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">保存邮件模板</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <div class="mb-3 d-none" id="save-template-mode-wrap">
                    <label class="form-label">保存方式</label>
                    <div class="form-selectgroup d-flex flex-column gap-2">
                        <label class="form-check">
                            <input class="form-check-input" type="radio" name="save_template_mode" value="new" checked>
                            <span class="form-check-label">另存为新模板</span>
                        </label>
                        <label class="form-check">
                            <input class="form-check-input" type="radio" name="save_template_mode" value="overwrite">
                            <span class="form-check-label">覆盖当前模板：<strong id="save-template-current-name"></strong></span>
                        </label>
                    </div>
                </div>
                <div class="mb-0">
                    <label class="form-label required" for="template-name">模板名称</label>
                    <input id="template-name" type="text" class="form-control" maxlength="100"
                           placeholder="例如：假客户端安全提醒">
                    <div id="save-template-error" class="invalid-feedback"></div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn me-auto" data-bs-dismiss="modal">取消</button>
                <button type="button" id="confirm-save-template-btn" class="btn btn-primary">保存</button>
            </div>
        </div>
    </div>
</div>

<div class="modal modal-blur fade" id="delete-template-dialog" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-sm modal-dialog-centered" role="document">
        <div class="modal-content">
            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            <div class="modal-status bg-danger"></div>
            <div class="modal-body py-4">
                <h3 class="mb-2">确认删除模板？</h3>
                <div class="text-secondary">
                    将删除模板 <strong id="delete-template-name"></strong>，此操作不可恢复。
                </div>
            </div>
            <div class="modal-footer">
                <div class="w-100">
                    <div class="row g-2">
                        <div class="col">
                            <button type="button" class="btn w-100" data-bs-dismiss="modal">取消</button>
                        </div>
                        <div class="col">
                            <button type="button" id="confirm-delete-template-btn" class="btn btn-danger w-100">删除</button>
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
    let modalInstances = {};
    let previewTimer = null;
    let templateList = [];

    function getModal(id) {
        if (!modalInstances[id]) {
            const el = document.getElementById(id);
            const ModalCtor = (typeof Modal !== 'undefined' && Modal)
                || (typeof bootstrap !== 'undefined' && bootstrap.Modal)
                || (typeof tabler !== 'undefined' && (tabler.Modal || (tabler.bootstrap && tabler.bootstrap.Modal)));
            if (ModalCtor && el) {
                modalInstances[id] = new ModalCtor(el);
            }
        }
        return modalInstances[id] || null;
    }

    function getSelectedTemplate() {
        const selectedId = parseInt($('#template-select').val(), 10);
        if (!selectedId) return null;
        return templateList.find(t => t.id === selectedId) || null;
    }

    function syncTemplateButtons() {
        const hasSelection = !!getSelectedTemplate();
        $('#load-template-btn').prop('disabled', !hasSelection);
        $('#open-delete-template-btn').prop('disabled', !hasSelection);
    }

    function renderTemplateOptions(preserveId) {
        const $select = $('#template-select');
        const currentVal = preserveId ? String(preserveId) : $select.val();
        $select.empty();
        $select.append($('<option>', { value: '', text: '选择已保存的模板...' }));

        templateList.forEach(function (tpl) {
            const label = tpl.updated_at ? (tpl.name + '（' + tpl.updated_at + '）') : tpl.name;
            $select.append($('<option>', { value: String(tpl.id), text: label }));
        });

        if (currentVal && templateList.some(t => String(t.id) === currentVal)) {
            $select.val(currentVal);
        } else {
            $select.val('');
        }
        syncTemplateButtons();
    }

    function loadTemplates(preserveId) {
        return $.ajax({
            url: '/admin/mail/templates',
            type: 'GET',
            dataType: 'json',
            success: function (data) {
                if (data.ret === 1 && Array.isArray(data.templates)) {
                    templateList = data.templates;
                    renderTemplateOptions(preserveId);
                    $('#template-hint').text(
                        templateList.length > 0
                            ? '共 ' + templateList.length + ' 个已保存模板，选择后点击「载入」填入当前编辑器。'
                            : '可将常用主题和正文保存为模板，下次一键载入。'
                    );
                } else {
                    templateList = [];
                    renderTemplateOptions();
                    $('#template-hint').text(data.msg || '暂时无法加载模板列表（请确认已执行数据库迁移）。');
                }
            },
            error: function () {
                templateList = [];
                renderTemplateOptions();
                $('#template-hint').text('加载模板列表失败，请稍后重试。');
            }
        });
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
            targets: ($('#target_users').val() || '').trim(),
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
        } else if (data.class_filter_mode === 'targets') {
            const tokens = data.targets ? data.targets.split(/[\s,;，；]+/).filter(Boolean) : [];
            summary = '指定用户（' + tokens.length + ' 项）';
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
        $('#filter-targets-wrap').toggleClass('d-none', mode !== 'targets');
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

    function setEditorContent(html) {
        if (tinyMCE.activeEditor) {
            tinyMCE.activeEditor.setContent(html || '');
            return true;
        }
        return false;
    }

    $(function () {
        toggleFilterInputs();
        refreshRecipientCount();
        loadTemplates();

        $('#template-select').on('change', syncTemplateButtons);

        $('#load-template-btn').click(function () {
            const tpl = getSelectedTemplate();
            if (!tpl) return;
            $('#mail-subject').val(tpl.subject);
            if (!setEditorContent(tpl.content)) {
                $('#fail-message').text('编辑器尚未就绪，请稍后再试');
                failDialog.show();
                return;
            }
            $('#success-message').text('已载入模板：' + tpl.name);
            successDialog.show();
        });

        $('#open-save-template-btn').click(function () {
            const subject = $('#mail-subject').val().trim();
            const content = getEditorContent();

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

            const selected = getSelectedTemplate();
            if (selected) {
                $('#save-template-mode-wrap').removeClass('d-none');
                $('#save-template-current-name').text(selected.name);
                $('input[name="save_template_mode"][value="overwrite"]').prop('checked', true);
                $('#template-name').val(selected.name);
            } else {
                $('#save-template-mode-wrap').addClass('d-none');
                $('input[name="save_template_mode"][value="new"]').prop('checked', true);
                $('#template-name').val(subject.slice(0, 100));
            }

            $('#template-name').removeClass('is-invalid');
            $('#save-template-error').text('');

            const dialog = getModal('save-template-dialog');
            if (dialog) dialog.show();
        });

        $('#template-name').on('input', function () {
            $(this).removeClass('is-invalid');
            $('#save-template-error').text('');
        });

        $(document).on('change', 'input[name="save_template_mode"]', function () {
            const selected = getSelectedTemplate();
            if ($(this).val() === 'overwrite' && selected) {
                $('#template-name').val(selected.name);
            } else {
                $('#template-name').val($('#mail-subject').val().trim().slice(0, 100));
            }
        });

        $('#confirm-save-template-btn').click(function () {
            const $btn = $(this);
            const name = $('#template-name').val().trim();
            const subject = $('#mail-subject').val().trim();
            const content = getEditorContent();
            const selected = getSelectedTemplate();
            const mode = $('input[name="save_template_mode"]:checked').val();
            const id = (mode === 'overwrite' && selected) ? selected.id : 0;

            if (!name) {
                $('#template-name').addClass('is-invalid').trigger('focus');
                $('#save-template-error').text('模板名称不能为空');
                return;
            }

            $btn.prop('disabled', true).text('保存中...');

            $.ajax({
                url: '/admin/mail/templates',
                type: 'POST',
                dataType: 'json',
                data: {
                    id: id,
                    name: name,
                    subject: subject,
                    content: content,
                },
                success: function (data) {
                    const dialog = getModal('save-template-dialog');
                    if (dialog) dialog.hide();
                    if (data.ret === 1) {
                        const savedId = data.template ? data.template.id : '';
                        loadTemplates(savedId);
                        $('#success-message').text(data.msg);
                        successDialog.show();
                    } else {
                        $('#fail-message').text(data.msg || '保存模板失败');
                        failDialog.show();
                    }
                },
                error: function () {
                    const dialog = getModal('save-template-dialog');
                    if (dialog) dialog.hide();
                    $('#fail-message').text('请求失败，请稍后重试');
                    failDialog.show();
                },
                complete: function () {
                    $btn.prop('disabled', false).text('保存');
                }
            });
        });

        $('#open-delete-template-btn').click(function () {
            const selected = getSelectedTemplate();
            if (!selected) return;
            $('#delete-template-name').text(selected.name);
            const dialog = getModal('delete-template-dialog');
            if (dialog) dialog.show();
        });

        $('#confirm-delete-template-btn').click(function () {
            const selected = getSelectedTemplate();
            if (!selected) return;
            const $btn = $(this);
            $btn.prop('disabled', true).text('删除中...');

            $.ajax({
                url: '/admin/mail/templates/' + selected.id,
                type: 'DELETE',
                dataType: 'json',
                success: function (data) {
                    const dialog = getModal('delete-template-dialog');
                    if (dialog) dialog.hide();
                    if (data.ret === 1) {
                        loadTemplates();
                        $('#success-message').text(data.msg);
                        successDialog.show();
                    } else {
                        $('#fail-message').text(data.msg || '删除模板失败');
                        failDialog.show();
                    }
                },
                error: function () {
                    const dialog = getModal('delete-template-dialog');
                    if (dialog) dialog.hide();
                    $('#fail-message').text('请求失败，请稍后重试');
                    failDialog.show();
                },
                complete: function () {
                    $btn.prop('disabled', false).text('删除');
                }
            });
        });

        $(document).on('change', 'input[name="class_filter_mode"]', function () {
            toggleFilterInputs();
            refreshRecipientCount();
        });

        $(document).on('change', '.class-checkbox, #exclude_banned, #active_only', function () {
            refreshRecipientCount();
        });

        $('#min_class, #target_users').on('input change', function () {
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
            if (filterData.class_filter_mode === 'targets' && !filterData.targets) {
                $('#fail-message').text('请输入至少一个用户 ID 或邮箱');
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
                    const dialog = getModal('confirm-send-dialog');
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
                    const dialog = getModal('confirm-send-dialog');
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
                    const dialog = getModal('confirm-send-dialog');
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
