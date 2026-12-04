{include file='admin/header.tpl'}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none text-white">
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
                                <div class="col-12 col-sm-5 col-lg-4">
                                    <label class="form-label form-label-sm mb-1" for="filter-rule-select">按审计规则</label>
                                    <select id="filter-rule-select" class="form-select form-select-sm">
                                        <option value="">全部规则</option>
                                        {foreach $rules as $rule}
                                            <option value="{$rule->id}" {if $rule_id !== '' && (int) $rule_id === (int) $rule->id}selected{/if}>
                                                #{$rule->id} - {$rule->name|escape:'html'}
                                            </option>
                                        {/foreach}
                                    </select>
                                </div>
                                <div class="col-6 col-sm-4 col-lg-3">
                                    <label class="form-label form-label-sm mb-1" for="filter-rule-id">规则 ID</label>
                                    <input id="filter-rule-id" type="number" min="1" step="1"
                                           class="form-control form-control-sm"
                                           placeholder="输入规则 ID，如 12"
                                           value="{$rule_id|escape:'html'}">
                                </div>
                                <div class="col-6 col-sm-3 col-lg-2 d-flex align-items-end">
                                    <button type="button" id="btn-reset-filters" class="btn btn-sm btn-outline-secondary w-100" {if $rule_id === ''}disabled{/if}>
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
        function normalizeRuleIdValue(raw) {
            const cleaned = String(raw || '').trim().replace(/^#+/, '');
            return /^\d+$/.test(cleaned) ? cleaned : '';
        }

        function syncRuleFilterUi(ruleId) {
            const selectEl = document.getElementById('filter-rule-select');
            const inputEl = document.getElementById('filter-rule-id');
            const resetBtn = document.getElementById('btn-reset-filters');

            if (inputEl && inputEl.value !== ruleId) {
                inputEl.value = ruleId;
            }
            if (selectEl) {
                const hasOpt = ruleId !== '' && Array.from(selectEl.options).some(opt => opt.value === ruleId);
                selectEl.value = hasOpt ? ruleId : '';
            }
            if (resetBtn) {
                resetBtn.disabled = ruleId === '';
            }

            if (window.history && typeof window.history.replaceState === 'function') {
                const params = new URLSearchParams(window.location.search);
                if (ruleId !== '') {
                    params.set('rule_id', ruleId);
                } else {
                    params.delete('rule_id');
                }
                const queryStr = params.toString();
                const nextUrl = window.location.pathname + (queryStr ? '?' + queryStr : '');
                window.history.replaceState(null, '', nextUrl);
            }
        }

        let activeRuleId = normalizeRuleIdValue(document.getElementById('filter-rule-id')?.value || '');
        syncRuleFilterUi(activeRuleId);

        tableConfig.serverSide = true;
        tableConfig.ajax = {
            url: '/admin/detect/log/ajax',
            type: 'POST',
            data: function (d) {
                d.rule_id = activeRuleId;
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
        let ruleInputTimer = null;

        function applyRuleFilter(nextVal) {
            const normalized = normalizeRuleIdValue(nextVal);
            syncRuleFilterUi(normalized);
            if (normalized === activeRuleId) {
                return;
            }
            activeRuleId = normalized;
            table.ajax.reload();
        }

        document.getElementById('filter-rule-select')?.addEventListener('change', function () {
            clearTimeout(ruleInputTimer);
            applyRuleFilter(this.value);
        });

        document.getElementById('filter-rule-id')?.addEventListener('input', function () {
            clearTimeout(ruleInputTimer);
            const raw = this.value;
            ruleInputTimer = setTimeout(() => applyRuleFilter(raw), 250);
        });

        document.getElementById('filter-rule-id')?.addEventListener('keydown', function (e) {
            if (e.key === 'Enter') {
                e.preventDefault();
                clearTimeout(ruleInputTimer);
                applyRuleFilter(this.value);
            }
        });

        document.getElementById('filter-rule-id')?.addEventListener('change', function () {
            clearTimeout(ruleInputTimer);
            applyRuleFilter(this.value);
        });

        document.getElementById('btn-reset-filters')?.addEventListener('click', function () {
            clearTimeout(ruleInputTimer);
            applyRuleFilter('');
        });

        function loadTable() {
            table;
        }

        loadTable();
        {/literal}
    </script>

    {include file='admin/footer.tpl'}
