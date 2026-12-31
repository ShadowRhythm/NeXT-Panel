{include file='admin/header.tpl' page_title='审计碰撞记录' page_section='审计' page_subtitle='查看审计碰撞记录的内容'}

<div class="page-wrapper">
    <div class="container-xl next-page-header-moved">
        <div class="page-header d-print-none next-page-header-moved">
            <div class="row align-items-center">
                <div class="col">
                    <h2 class="page-title">
                        <span class="home-title">审计碰撞记录</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">查看审计碰撞记录的内容</span>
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
                        <div class="card-body border-bottom py-3">
                            <div class="row g-2 align-items-end">
                                <div class="col-12 col-sm-6 col-lg-4">
                                    <label class="form-label form-label-sm mb-1" for="filter-rule-id">按审计规则</label>
                                    <select id="filter-rule-id" class="form-select form-select-sm">
                                        <option value="">全部规则</option>
                                        {assign var='matched_rule' value=false}
                                        {foreach $rules as $rule}
                                            {if $rule_id !== '' && (int) $rule_id === (int) $rule->id}
                                                {assign var='matched_rule' value=true}
                                            {/if}
                                            <option value="{$rule->id}" {if $rule_id !== '' && (int) $rule_id === (int) $rule->id}selected{/if}>
                                                #{$rule->id} - {$rule->name|escape:'html'}
                                            </option>
                                        {/foreach}
                                        {if $rule_id !== '' && ! $matched_rule}
                                            <option value="{$rule_id|escape:'html'}" selected>#{$rule_id|escape:'html'} (已删除规则)</option>
                                        {/if}
                                    </select>
                                </div>
                                <div class="col-12 col-sm-6 col-lg-3">
                                    <label class="form-label form-label-sm mb-1" for="filter-node">节点 / 节点 ID</label>
                                    <input id="filter-node" type="text" list="detect-node-options"
                                           class="form-control form-control-sm"
                                           placeholder="输入节点名或节点 ID"
                                           value="{$node_filter|escape:'html'}">
                                    <datalist id="detect-node-options">
                                        {foreach $nodes as $node}
                                            <option value="#{$node->id} - {$node->name|escape:'html'}"></option>
                                        {/foreach}
                                    </datalist>
                                </div>
                                <div class="col-6 col-sm-6 col-lg-3">
                                    <label class="form-label form-label-sm mb-1" for="filter-user-id">用户 ID</label>
                                    <input id="filter-user-id" type="text" inputmode="numeric"
                                           class="form-control form-control-sm"
                                           placeholder="输入用户 ID"
                                           value="{$user_id|escape:'html'}">
                                </div>
                                <div class="col-6 col-sm-6 col-lg-2 d-flex align-items-end">
                                    <button type="button" id="btn-reset-filters" class="btn btn-sm btn-outline-secondary w-100"
                                            {if $rule_id === '' && $node_filter === '' && $user_id === ''}disabled{/if}>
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
        function normalizeIdValue(raw) {
            const cleaned = String(raw || '').trim().replace(/^#+/, '');
            return /^\d+$/.test(cleaned) ? cleaned : '';
        }

        function normalizeNodeValue(raw) {
            return String(raw || '').trim();
        }

        const ruleEl = document.getElementById('filter-rule-id');
        const nodeEl = document.getElementById('filter-node');
        const userEl = document.getElementById('filter-user-id');
        const resetBtn = document.getElementById('btn-reset-filters');

        let activeFilters = {
            rule_id: normalizeIdValue(ruleEl?.value || ''),
            node: normalizeNodeValue(nodeEl?.value || ''),
            user_id: normalizeIdValue(userEl?.value || ''),
        };

        function syncFilterUi(next) {
            if (ruleEl && ruleEl.value !== next.rule_id) ruleEl.value = next.rule_id;
            if (nodeEl && nodeEl.value !== next.node) nodeEl.value = next.node;
            if (userEl && userEl.value !== next.user_id) userEl.value = next.user_id;
            if (resetBtn) {
                resetBtn.disabled = next.rule_id === '' && next.node === '' && next.user_id === '';
            }

            if (window.history && typeof window.history.replaceState === 'function') {
                const params = new URLSearchParams(window.location.search);
                if (next.rule_id !== '') params.set('rule_id', next.rule_id); else params.delete('rule_id');
                if (next.node !== '') params.set('node', next.node); else params.delete('node');
                params.delete('node_id');
                if (next.user_id !== '') params.set('user_id', next.user_id); else params.delete('user_id');
                const queryStr = params.toString();
                const nextUrl = window.location.pathname + (queryStr ? '?' + queryStr : '');
                window.history.replaceState(null, '', nextUrl);
            }
        }

        syncFilterUi(activeFilters);

        tableConfig.serverSide = true;
        tableConfig.ajax = {
            url: '/admin/detect/log/ajax',
            type: 'POST',
            data: function (d) {
                d.rule_id = activeFilters.rule_id;
                d.node = activeFilters.node;
                d.user_id = activeFilters.user_id;
            },
            dataSrc: 'logs.data'
        };
        tableConfig.order = [
            [0, 'desc']
        ];
        tableConfig.columnDefs = [
            {
                orderable: false,
                targets: [3, 5]
            },
        ];

        let table = new DataTable('#data-table', tableConfig);
        let filterInputTimer = null;

        function readFiltersFromDom() {
            return {
                rule_id: normalizeIdValue(ruleEl?.value || ''),
                node: normalizeNodeValue(nodeEl?.value || ''),
                user_id: normalizeIdValue(userEl?.value || ''),
            };
        }

        function applyFilters(next) {
            syncFilterUi(next);
            if (
                next.rule_id === activeFilters.rule_id &&
                next.node === activeFilters.node &&
                next.user_id === activeFilters.user_id
            ) {
                return;
            }
            activeFilters = next;
            table.ajax.reload();
        }

        ruleEl?.addEventListener('change', () => {
            clearTimeout(filterInputTimer);
            applyFilters(readFiltersFromDom());
        });

        [nodeEl, userEl].forEach(el => {
            if (!el) return;
            el.addEventListener('input', () => {
                clearTimeout(filterInputTimer);
                filterInputTimer = setTimeout(() => applyFilters(readFiltersFromDom()), 250);
            });
            el.addEventListener('keydown', e => {
                if (e.key === 'Enter') {
                    e.preventDefault();
                    clearTimeout(filterInputTimer);
                    applyFilters(readFiltersFromDom());
                }
            });
            el.addEventListener('change', () => {
                clearTimeout(filterInputTimer);
                applyFilters(readFiltersFromDom());
            });
        });

        resetBtn?.addEventListener('click', () => {
            clearTimeout(filterInputTimer);
            applyFilters({ rule_id: '', node: '', user_id: '' });
        });

        function loadTable() {
            table;
        }

        loadTable();
        {/literal}
    </script>

    {include file='admin/footer.tpl'}
