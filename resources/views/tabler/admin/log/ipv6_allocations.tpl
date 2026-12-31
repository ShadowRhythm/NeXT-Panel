{include file='admin/header.tpl' page_title='IPv6 分配记录' page_section='日志' page_subtitle='按用户查询独立 IPv6 分配历史，或按 IPv6 地址反查归属用户（含历史已失效及未落表实时派生兜底）'}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none">
            <div class="row align-items-center">
                <div class="col next-page-header-moved">
                    <h2 class="page-title">
                        <span class="home-title">IPv6 分配记录</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">按用户查询独立 IPv6 分配历史，或按 IPv6 地址反查归属用户（含历史已失效及未落表实时派生兜底）</span>
                    </div>
                </div>
                <div class="col-auto ms-auto d-print-none">
                    <div class="btn-list">
                        <button type="button" id="btn-sync-allocations" class="btn btn-primary">
                            <i class="icon ti ti-refresh me-1"></i>同步开启节点分配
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
                    <div class="card mb-3">
                        <div class="card-header">
                            <h3 class="card-title">按 IPv6 反查用户</h3>
                        </div>
                        <div class="card-body">
                            <div class="row g-2 align-items-end">
                                <div class="col-12 col-md-8">
                                    <label class="form-label form-label-sm mb-1" for="reverse-ip-input">目标 IPv6 地址</label>
                                    <input id="reverse-ip-input" type="text" class="form-control font-monospace"
                                           placeholder="输入完整或压缩格式的 IPv6 地址，例如 2a13:edc0:1:7:c431:35d3:a913:3944"
                                           value="{$ip|escape:'html'}">
                                </div>
                                <div class="col-12 col-md-4 d-flex gap-2">
                                    <button type="button" id="btn-reverse-lookup" class="btn btn-primary flex-fill">
                                        <i class="icon ti ti-search me-1"></i>反查归属用户
                                    </button>
                                    <button type="button" id="btn-reverse-clear" class="btn btn-outline-secondary">
                                        清除
                                    </button>
                                </div>
                            </div>
                            <div id="reverse-lookup-result" class="mt-3 d-none"></div>
                        </div>
                    </div>
                </div>

                <div class="col-12">
                    <div class="card">
                        <div class="card-body border-bottom py-3">
                            <div class="row g-2 align-items-end">
                                <div class="col-6 col-sm-4 col-lg-2">
                                    <label class="form-label form-label-sm mb-1" for="filter-user-id">用户 ID</label>
                                    <input id="filter-user-id" type="text" inputmode="numeric"
                                           class="form-control form-control-sm"
                                           placeholder="输入用户 ID（自动补全开启节点）"
                                           value="{$user_id|escape:'html'}">
                                </div>
                                <div class="col-6 col-sm-4 col-lg-3">
                                    <label class="form-label form-label-sm mb-1" for="filter-node-id">节点</label>
                                    <select id="filter-node-id" class="form-select form-select-sm">
                                        <option value="">全部节点</option>
                                        {foreach $nodes as $node}
                                            <option value="{$node->id}" {if $node_id !== '' && (int) $node_id === (int) $node->id}selected{/if}>
                                                #{$node->id} - {$node->name|escape:'html'}{if $node->user_ipv6_prefix} ({$node->user_ipv6_prefix|escape:'html'}){/if}
                                            </option>
                                        {/foreach}
                                    </select>
                                </div>
                                <div class="col-6 col-sm-4 col-lg-2">
                                    <label class="form-label form-label-sm mb-1" for="filter-active">状态</label>
                                    <select id="filter-active" class="form-select form-select-sm">
                                        <option value="">全部状态</option>
                                        <option value="1">仅当前有效</option>
                                        <option value="0">仅历史记录</option>
                                    </select>
                                </div>
                                <div class="col-6 col-sm-8 col-lg-3">
                                    <label class="form-label form-label-sm mb-1" for="filter-ip">分配 IPv6</label>
                                    <input id="filter-ip" type="text" class="form-control form-control-sm font-monospace"
                                           placeholder="按 IPv6 精确过滤"
                                           value="{$ip|escape:'html'}">
                                </div>
                                <div class="col-12 col-sm-4 col-lg-2 d-flex align-items-end">
                                    <button type="button" id="btn-reset-filters" class="btn btn-sm btn-outline-secondary w-100"
                                            {if $user_id === '' && $node_id === '' && $ip === ''}disabled{/if}>
                                        <i class="icon ti ti-filter-off me-1"></i>重置筛选
                                    </button>
                                </div>
                            </div>
                        </div>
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
        {literal}
        function escapeHtml(str) {
            return String(str ?? '')
                .replace(/&/g, '&amp;')
                .replace(/</g, '&lt;')
                .replace(/>/g, '&gt;')
                .replace(/"/g, '&quot;');
        }

        function normalizeIntFilter(raw) {
            const cleaned = String(raw || '').trim().replace(/^#+/, '');
            return /^\d+$/.test(cleaned) ? cleaned : '';
        }

        const userEl = document.getElementById('filter-user-id');
        const nodeEl = document.getElementById('filter-node-id');
        const activeEl = document.getElementById('filter-active');
        const ipEl = document.getElementById('filter-ip');
        const resetBtn = document.getElementById('btn-reset-filters');

        let activeFilters = {
            user_id: normalizeIntFilter(userEl?.value || ''),
            node_id: normalizeIntFilter(nodeEl?.value || ''),
            active: String(activeEl?.value || ''),
            ip: String(ipEl?.value || '').trim(),
        };

        function syncFilterUi(next) {
            if (userEl && userEl.value !== next.user_id) userEl.value = next.user_id;
            if (nodeEl && nodeEl.value !== next.node_id) nodeEl.value = next.node_id;
            if (activeEl && activeEl.value !== next.active) activeEl.value = next.active;
            if (ipEl && ipEl.value !== next.ip) ipEl.value = next.ip;
            if (resetBtn) {
                resetBtn.disabled = next.user_id === '' && next.node_id === '' && next.active === '' && next.ip === '';
            }
        }

        syncFilterUi(activeFilters);

        tableConfig.serverSide = true;
        tableConfig.ajax = {
            url: '/admin/ipv6_allocations/ajax',
            type: 'POST',
            data: function (d) {
                d.user_id = activeFilters.user_id;
                d.node_id = activeFilters.node_id;
                d.active = activeFilters.active;
                d.ip = activeFilters.ip;
            },
            dataSrc: 'allocations'
        };
        tableConfig.order = [
            [0, 'desc']
        ];

        let table = new DataTable('#data-table', tableConfig);
        let filterTimer = null;

        function applyTableFilters() {
            activeFilters = {
                user_id: normalizeIntFilter(userEl?.value || ''),
                node_id: normalizeIntFilter(nodeEl?.value || ''),
                active: String(activeEl?.value || ''),
                ip: String(ipEl?.value || '').trim(),
            };
            syncFilterUi(activeFilters);
            table.ajax.reload();
        }

        [nodeEl, activeEl].forEach(function (el) {
            if (el) {
                el.addEventListener('change', applyTableFilters);
            }
        });

        [userEl, ipEl].forEach(function (el) {
            if (el) {
                el.addEventListener('input', function () {
                    clearTimeout(filterTimer);
                    filterTimer = setTimeout(applyTableFilters, 300);
                });
                el.addEventListener('keydown', function (e) {
                    if (e.key === 'Enter') {
                        clearTimeout(filterTimer);
                        applyTableFilters();
                    }
                });
            }
        });

        if (resetBtn) {
            resetBtn.addEventListener('click', function () {
                if (userEl) userEl.value = '';
                if (nodeEl) nodeEl.value = '';
                if (activeEl) activeEl.value = '';
                if (ipEl) ipEl.value = '';
                applyTableFilters();
            });
        }

        const reverseInput = document.getElementById('reverse-ip-input');
        const reverseBtn = document.getElementById('btn-reverse-lookup');
        const reverseClearBtn = document.getElementById('btn-reverse-clear');
        const reverseResultEl = document.getElementById('reverse-lookup-result');

        function renderReverseMatches(data) {
            if (!reverseResultEl) return;
            reverseResultEl.classList.remove('d-none');

            if (data.ret !== 1) {
                reverseResultEl.innerHTML = '<div class="alert alert-danger mb-0">' + escapeHtml(data.msg || '查询失败') + '</div>';
                return;
            }

            const matches = Array.isArray(data.matches) ? data.matches : [];
            if (matches.length === 0) {
                reverseResultEl.innerHTML = '<div class="alert alert-warning mb-0">未在分配记录或当前启用节点的实时派生结果中找到匹配用户（若该节点已更换通讯密钥或已更改前缀且从未落表，则无法反推）。</div>';
                return;
            }

            let rowsHtml = '';
            matches.forEach(function (item) {
                const statusBadge = item.source === 'derived'
                    ? '<span class="badge bg-azure-lt">实时派生命中（未落表）</span>'
                    : (Number(item.active) === 1
                        ? '<span class="badge bg-green-lt">当前有效</span>'
                        : '<span class="badge bg-secondary-lt">历史失效记录</span>');

                rowsHtml += '<tr>' +
                    '<td>#' + escapeHtml(item.user_id) + ' - ' + escapeHtml(item.user_name) +
                        (item.user_email ? ' <span class="text-secondary">(' + escapeHtml(item.user_email) + ')</span>' : '') + '</td>' +
                    '<td>#' + escapeHtml(item.node_id) + ' - ' + escapeHtml(item.node_name) + '</td>' +
                    '<td>' + escapeHtml(item.ipv6_epoch) + '</td>' +
                    '<td><code>' + escapeHtml(item.ip) + '</code></td>' +
                    '<td>' + statusBadge + '</td>' +
                    '<td>' + escapeHtml(item.created_at_text) + '</td>' +
                    '</tr>';
            });

            reverseResultEl.innerHTML =
                '<div class="table-responsive border rounded">' +
                '<table class="table table-sm table-vcenter mb-0">' +
                '<thead><tr><th>用户</th><th>节点</th><th>Epoch</th><th>IPv6</th><th>来源/状态</th><th>记录时间</th></tr></thead>' +
                '<tbody>' + rowsHtml + '</tbody>' +
                '</table></div>';
        }

        function runReverseLookup() {
            const ipVal = String(reverseInput?.value || '').trim();
            if (ipVal === '') {
                return;
            }

            if (reverseBtn) {
                reverseBtn.disabled = true;
            }

            $.ajax({
                url: '/admin/ipv6_allocations/lookup',
                type: 'POST',
                dataType: 'json',
                data: { ip: ipVal },
                success: function (data) {
                    renderReverseMatches(data);
                    if (data.ret === 1 && data.ip && ipEl) {
                        ipEl.value = data.ip;
                        applyTableFilters();
                    }
                },
                error: function () {
                    renderReverseMatches({ ret: 0, msg: '请求失败，请稍后重试' });
                },
                complete: function () {
                    if (reverseBtn) {
                        reverseBtn.disabled = false;
                    }
                }
            });
        }

        if (reverseBtn) {
            reverseBtn.addEventListener('click', runReverseLookup);
        }
        if (reverseInput) {
            reverseInput.addEventListener('keydown', function (e) {
                if (e.key === 'Enter') {
                    runReverseLookup();
                }
            });
        }
        if (reverseClearBtn) {
            reverseClearBtn.addEventListener('click', function () {
                if (reverseInput) reverseInput.value = '';
                if (reverseResultEl) {
                    reverseResultEl.classList.add('d-none');
                    reverseResultEl.innerHTML = '';
                }
                if (ipEl && ipEl.value !== '') {
                    ipEl.value = '';
                    applyTableFilters();
                }
            });
        }

        const syncBtn = document.getElementById('btn-sync-allocations');
        if (syncBtn) {
            syncBtn.addEventListener('click', function () {
                syncBtn.disabled = true;
                $.ajax({
                    url: '/admin/ipv6_allocations/sync',
                    type: 'POST',
                    dataType: 'json',
                    success: function (data) {
                        if (data && data.ret === 1) {
                            $('#success-message').text(data.msg);
                            successDialog.show();
                            table.ajax.reload(null, false);
                        } else {
                            $('#fail-message').text((data && data.msg) ? data.msg : '同步失败');
                            failDialog.show();
                        }
                    },
                    error: function () {
                        $('#fail-message').text('请求失败，请稍后重试');
                        failDialog.show();
                    },
                    complete: function () {
                        syncBtn.disabled = false;
                    }
                });
            });
        }
        {/literal}
    </script>

    {include file='admin/footer.tpl'}
