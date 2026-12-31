{include file='user/header.tpl' page_title='user.tab_traffic_exchange'|trans page_section='common.shop'|trans page_subtitle='user.traffic_exchange_title'|trans}

<div class="page-wrapper">
    <div class="container-xl next-page-header-moved">
        <div class="page-header d-print-none next-page-header-moved">
            <div class="row align-items-center">
                <div class="col">
                    <h2 class="page-title">
                        <span class="home-title">{trans key='user.tab_traffic_exchange'}</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">{trans key='user.traffic_exchange_title'}</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            {if ! $traffic_exchange_enabled}
                <div class="card">
                    <div class="card-body">
                        <div class="alert alert-warning mb-0" role="alert">
                            <i class="ti ti-alert-triangle icon me-1"></i>
                            {$traffic_exchange_reason|escape}
                        </div>
                    </div>
                </div>
            {else}
                <div id="traffic-exchange"
                     data-exchange-root
                     data-rates="{$traffic_exchange_rates_json|escape:'html'}"
                     data-min-days="{$traffic_exchange_min_days}"
                     data-max-days="{$traffic_exchange_max_days}"
                     data-unused-gb="{$traffic_exchange_unused_gb}"
                     data-min-remain-gb="{$traffic_exchange_min_remain_gb}"
                     data-eligible="{if $traffic_exchange_eligible}1{else}0{/if}">
                    <div class="row row-cards mb-3">
                        <div class="col-md-4">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="text-secondary small">{trans key='user.traffic_exchange_current_unused'}</div>
                                    <div class="h2 mb-0 mt-1">{$traffic_exchange_unused_gb} GB</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="text-secondary small">{trans key='user.traffic_exchange_available_quota'}</div>
                                    <div class="h2 mb-0 mt-1 text-primary">{$traffic_exchange_exchangeable_gb} GB</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="text-secondary small">{trans key='user.user_class'}</div>
                                    <div class="h2 mb-0 mt-1">Lv. {$user->class}</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="alert alert-info mb-3">
                        <div>{trans key='user.traffic_exchange_desc'}</div>
                        <div class="small text-secondary mt-1">
                            {trans key='user.traffic_exchange_min_remain_notice' min_remain=$traffic_exchange_min_remain_gb}
                            {if $traffic_exchange_reset_traffic < 0}
                                · {trans key='user.traffic_exchange_expire_reset_preserve'}
                            {else}
                                · {trans key='user.traffic_exchange_expire_reset_warn' gb=$traffic_exchange_reset_traffic}
                            {/if}
                        </div>
                    </div>

                    {if ! $traffic_exchange_eligible && $traffic_exchange_reason !== ''}
                        <div class="alert alert-warning mb-3" role="alert">
                            <i class="ti ti-alert-triangle icon me-1"></i>
                            {$traffic_exchange_reason|escape}
                        </div>
                    {/if}

                    <div class="row row-cards">
                        <div class="col-lg-7">
                            <div class="card h-100">
                                <div class="card-header">
                                    <h3 class="card-title">{trans key='user.traffic_exchange_title'}</h3>
                                </div>
                                <div class="card-body">
                                    <div class="mb-3">
                                        <label class="form-label">{trans key='user.traffic_exchange_select_class'}</label>
                                        <div class="row g-2" id="exchange-class-options">
                                            {foreach $traffic_exchange_rates as $idx => $rate}
                                                <div class="col-sm-6">
                                                    <label class="form-selectgroup-item flex-fill w-100">
                                                        <input type="radio"
                                                               name="exchange_target_class"
                                                               value="{$rate.class}"
                                                               class="form-selectgroup-input"
                                                               {if $idx === 0}checked{/if}
                                                               {if ! $traffic_exchange_eligible}disabled{/if}>
                                                        <div class="form-selectgroup-label d-flex align-items-center p-3">
                                                            <div class="me-3">
                                                                <span class="form-selectgroup-check"></span>
                                                            </div>
                                                            <div class="text-start">
                                                                <div class="fw-bold">Lv. {$rate.class}</div>
                                                                <div class="text-secondary small">
                                                                    {trans key='user.traffic_exchange_rate_per_day' gb=$rate.gb_per_day}
                                                                    · {if $rate.speed_limit === 0}{trans key='user.unlimited'}{else}{$rate.speed_limit} Mbps{/if}
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </label>
                                                </div>
                                            {/foreach}
                                        </div>
                                    </div>

                                    <div class="mb-3">
                                        <div class="d-flex justify-content-between align-items-center mb-1">
                                            <label class="form-label mb-0" for="exchange-days-input">
                                                {trans key='user.traffic_exchange_days_label'}
                                            </label>
                                            <span class="text-secondary small">
                                                {trans key='user.traffic_exchange_days_range_hint' min=$traffic_exchange_min_days max=$traffic_exchange_max_days}
                                            </span>
                                        </div>
                                        <div class="input-group mb-2">
                                            <input type="number"
                                                   id="exchange-days-input"
                                                   class="form-control"
                                                   min="{$traffic_exchange_min_days}"
                                                   max="{$traffic_exchange_max_days}"
                                                   step="1"
                                                   value="{if $traffic_exchange_min_days <= 7 && $traffic_exchange_max_days >= 7}7{else}{$traffic_exchange_min_days}{/if}"
                                                   {if ! $traffic_exchange_eligible}disabled{/if}>
                                            <span class="input-group-text">{trans key='user.traffic_exchange_days_unit'}</span>
                                        </div>
                                        <div class="btn-group btn-group-sm flex-wrap" role="group" id="exchange-day-presets">
                                            {foreach [1, 3, 7, 15, 30] as $preset}
                                                {if $preset >= $traffic_exchange_min_days && $preset <= $traffic_exchange_max_days}
                                                    <button type="button"
                                                            class="btn btn-outline-primary"
                                                            data-preset-days="{$preset}"
                                                            {if ! $traffic_exchange_eligible}disabled{/if}>
                                                        {trans key='user.duration_days' days=$preset}
                                                    </button>
                                                {/if}
                                            {/foreach}
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="col-lg-5">
                            <div class="card h-100">
                                <div class="card-header">
                                    <h3 class="card-title">{trans key='user.traffic_exchange_cost_preview'}</h3>
                                </div>
                                <div class="card-body d-flex flex-column">
                                    <div class="list-group list-group-flush mb-3">
                                        <div class="list-group-item d-flex justify-content-between px-0">
                                            <span class="text-secondary">{trans key='user.level'}</span>
                                            <span class="fw-bold" id="exchange-preview-class">Lv. {$traffic_exchange_rates[0].class}</span>
                                        </div>
                                        <div class="list-group-item d-flex justify-content-between px-0">
                                            <span class="text-secondary">{trans key='user.traffic_exchange_cost_traffic'}</span>
                                            <span class="fw-bold text-warning" id="exchange-preview-cost">-- GB</span>
                                        </div>
                                        <div class="list-group-item d-flex justify-content-between px-0">
                                            <span class="text-secondary">{trans key='user.traffic_exchange_after_remain'}</span>
                                            <span class="fw-medium" id="exchange-preview-remain">-- GB</span>
                                        </div>
                                        <div class="list-group-item d-flex justify-content-between px-0">
                                            <span class="text-secondary">{trans key='user.traffic_exchange_estimated_expire'}</span>
                                            <span class="fw-medium" id="exchange-preview-expire">--</span>
                                        </div>
                                    </div>

                                    <div class="mt-auto">
                                        <button type="button"
                                                id="exchange-submit-btn"
                                                class="btn btn-primary w-100"
                                                {if ! $traffic_exchange_eligible}disabled{/if}>
                                            <i class="ti ti-arrows-exchange icon me-1"></i>
                                            {trans key='user.traffic_exchange_submit'}
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="card mt-3">
                        <div class="card-header">
                            <h3 class="card-title">{trans key='user.traffic_exchange_history_title'}</h3>
                        </div>
                        <div class="table-responsive">
                            <table class="table card-table table-vcenter text-nowrap">
                                <thead>
                                <tr>
                                    <th>{trans key='user.level'}</th>
                                    <th>{trans key='user.class_duration'}</th>
                                    <th>{trans key='user.traffic_exchange_cost_traffic'}</th>
                                    <th>{trans key='user.expire_time'}</th>
                                    <th>{trans key='user.traffic_exchange_exchange_time'}</th>
                                </tr>
                                </thead>
                                <tbody>
                                {if count($traffic_exchange_logs) > 0}
                                    {foreach $traffic_exchange_logs as $log}
                                        <tr>
                                            <td><span class="badge bg-azure-lt">Lv. {$log->target_class}</span></td>
                                            <td>{trans key='user.duration_days' days=$log->days}</td>
                                            <td>{$log->cost_text|escape}</td>
                                            <td>{$log->to_expire|escape}</td>
                                            <td>{$log->created_at|escape}</td>
                                        </tr>
                                    {/foreach}
                                {else}
                                    <tr>
                                        <td colspan="5" class="text-center text-secondary py-4">
                                            {trans key='user.traffic_exchange_no_history'}
                                        </td>
                                    </tr>
                                {/if}
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            {/if}
        </div>
    </div>

    {if $traffic_exchange_enabled}
        <script>
            (function () {
                const exchangeRoot = document.querySelector('[data-exchange-root]');
                if (!exchangeRoot) return;

                const rates = JSON.parse(exchangeRoot.getAttribute('data-rates') || '[]');
                const minDays = Number(exchangeRoot.getAttribute('data-min-days')) || 1;
                const maxDays = Number(exchangeRoot.getAttribute('data-max-days')) || 30;
                const unusedGb = Number(exchangeRoot.getAttribute('data-unused-gb')) || 0;
                const minRemainGb = Number(exchangeRoot.getAttribute('data-min-remain-gb')) || 0;
                const eligible = exchangeRoot.getAttribute('data-eligible') === '1';

                const daysInput = document.getElementById('exchange-days-input');
                const submitBtn = document.getElementById('exchange-submit-btn');
                const previewClass = document.getElementById('exchange-preview-class');
                const previewCost = document.getElementById('exchange-preview-cost');
                const previewRemain = document.getElementById('exchange-preview-remain');
                const previewExpire = document.getElementById('exchange-preview-expire');
                const confirmModalEl = document.getElementById('traffic-exchange-confirm-modal');
                const confirmTextEl = document.getElementById('traffic-exchange-confirm-text');
                const confirmBtn = document.getElementById('traffic-exchange-confirm-btn');

                const EXCHANGE_I18N = {
                    confirmDesc: '{trans key="user.traffic_exchange_confirm_desc" cost="__COST__" class="__CLASS__" days="__DAYS__" escape="js"}',
                    insufficient: '{trans key="user.traffic_exchange_insufficient_traffic" min_remain="__MIN__" escape="js"}',
                    invalidDays: '{trans key="user.traffic_exchange_invalid_days" min="__MIN__" max="__MAX__" escape="js"}',
                    unexpected: '{trans key="common.unexpected_error" escape="js"}'
                };

                function getSelectedRate() {
                    const checked = exchangeRoot.querySelector('input[name="exchange_target_class"]:checked');
                    const cls = checked ? Number(checked.value) : (rates[0] ? rates[0].class : 0);
                    return rates.find(function (r) { return Number(r.class) === cls; }) || rates[0] || null;
                }

                function formatLocalDateTime(tsMs) {
                    const d = new Date(tsMs);
                    const pad = function (n) { return String(n).padStart(2, '0'); };
                    return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()) + ' ' +
                        pad(d.getHours()) + ':' + pad(d.getMinutes()) + ':' + pad(d.getSeconds());
                }

                function updateExchangePreview() {
                    const rate = getSelectedRate();
                    const days = Number(daysInput ? daysInput.value : 0);
                    const validDays = Number.isInteger(days) && days >= minDays && days <= maxDays;

                    if (!rate || !validDays) {
                        if (previewCost) previewCost.textContent = '-- GB';
                        if (previewRemain) previewRemain.textContent = '-- GB';
                        if (previewExpire) previewExpire.textContent = '--';
                        if (submitBtn) submitBtn.disabled = true;
                        return;
                    }

                    const costGb = Math.round(Number(rate.gb_per_day) * days * 100) / 100;
                    const remainAfterGb = Math.round((unusedGb - costGb) * 100) / 100;
                    const enough = remainAfterGb >= minRemainGb;

                    if (previewClass) previewClass.textContent = 'Lv. ' + rate.class;
                    if (previewCost) previewCost.textContent = costGb + ' GB';
                    if (previewRemain) {
                        previewRemain.textContent = remainAfterGb + ' GB';
                        previewRemain.classList.toggle('text-danger', !enough);
                    }
                    if (previewExpire) {
                        previewExpire.textContent = formatLocalDateTime(Date.now() + days * 86400 * 1000);
                    }
                    if (submitBtn) {
                        submitBtn.disabled = !eligible || !enough;
                    }
                }

                exchangeRoot.querySelectorAll('input[name="exchange_target_class"]').forEach(function (radio) {
                    radio.addEventListener('change', updateExchangePreview);
                });

                if (daysInput) {
                    daysInput.addEventListener('input', updateExchangePreview);
                }

                exchangeRoot.querySelectorAll('[data-preset-days]').forEach(function (btn) {
                    btn.addEventListener('click', function () {
                        if (!daysInput || daysInput.disabled) return;
                        daysInput.value = btn.getAttribute('data-preset-days') || String(minDays);
                        updateExchangePreview();
                    });
                });

                let confirmModal = null;
                function getConfirmModal() {
                    if (!confirmModal && confirmModalEl && typeof tabler !== 'undefined') {
                        const Modal = tabler.Modal || (tabler.bootstrap && tabler.bootstrap.Modal);
                        if (Modal) {
                            confirmModal = new Modal(confirmModalEl);
                        }
                    }
                    return confirmModal;
                }

                if (submitBtn) {
                    submitBtn.addEventListener('click', function () {
                        const rate = getSelectedRate();
                        const days = Number(daysInput ? daysInput.value : 0);
                        if (!eligible || !rate) return;

                        if (!Number.isInteger(days) || days < minDays || days > maxDays) {
                            document.getElementById('fail-message').textContent = EXCHANGE_I18N.invalidDays
                                .replace('__MIN__', String(minDays))
                                .replace('__MAX__', String(maxDays));
                            if (window.failDialog) window.failDialog.show();
                            return;
                        }

                        const costGb = Math.round(Number(rate.gb_per_day) * days * 100) / 100;
                        if (unusedGb - costGb < minRemainGb) {
                            document.getElementById('fail-message').textContent = EXCHANGE_I18N.insufficient
                                .replace('__MIN__', String(minRemainGb));
                            if (window.failDialog) window.failDialog.show();
                            return;
                        }

                        const msg = EXCHANGE_I18N.confirmDesc
                            .replace('__COST__', String(costGb))
                            .replace('__CLASS__', String(rate.class))
                            .replace('__DAYS__', String(days));

                        const modal = getConfirmModal();
                        if (modal && confirmTextEl) {
                            confirmTextEl.textContent = msg;
                            modal.show();
                        } else if (window.confirm(msg)) {
                            executeExchange(rate.class, days);
                        }
                    });
                }

                function executeExchange(targetClass, days) {
                    if (confirmBtn) confirmBtn.disabled = true;
                    if (submitBtn) submitBtn.disabled = true;

                    fetch('/user/traffic_exchange', {
                        method: 'POST',
                        body: new URLSearchParams({
                            target_class: String(targetClass),
                            days: String(days)
                        })
                    })
                        .then(function (resp) { return resp.json(); })
                        .then(function (data) {
                            const modal = getConfirmModal();
                            if (modal) modal.hide();

                            if (data && data.ret === 1) {
                                document.getElementById('success-message').textContent = data.msg;
                                const successEl = document.getElementById('success-dialog');
                                if (successEl) {
                                    successEl.addEventListener('hidden.bs.modal', function () {
                                        window.location.reload();
                                    }, { once: true });
                                }
                                if (window.successDialog) {
                                    window.successDialog.show();
                                } else {
                                    window.location.reload();
                                }
                            } else {
                                document.getElementById('fail-message').textContent = (data && data.msg) ? data.msg : EXCHANGE_I18N.unexpected;
                                if (window.failDialog) window.failDialog.show();
                                updateExchangePreview();
                            }
                        })
                        .catch(function () {
                            const modal = getConfirmModal();
                            if (modal) modal.hide();
                            document.getElementById('fail-message').textContent = EXCHANGE_I18N.unexpected;
                            if (window.failDialog) window.failDialog.show();
                            updateExchangePreview();
                        })
                        .finally(function () {
                            if (confirmBtn) confirmBtn.disabled = false;
                        });
                }

                if (confirmBtn) {
                    confirmBtn.addEventListener('click', function () {
                        const rate = getSelectedRate();
                        const days = Number(daysInput ? daysInput.value : 0);
                        if (!rate || !Number.isInteger(days)) return;
                        executeExchange(rate.class, days);
                    });
                }

                updateExchangePreview();
            })();
        </script>

        <div class="modal modal-blur fade" id="traffic-exchange-confirm-modal" tabindex="-1" role="dialog" aria-hidden="true">
            <div class="modal-dialog modal-sm modal-dialog-centered" role="document">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">{trans key='user.traffic_exchange_confirm_title'}</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <p id="traffic-exchange-confirm-text" class="text-secondary mb-0"></p>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn me-auto" data-bs-dismiss="modal">{trans key='common.cancel'}</button>
                        <button type="button" class="btn btn-primary" id="traffic-exchange-confirm-btn">{trans key='common.confirm'}</button>
                    </div>
                </div>
            </div>
        </div>
    {/if}

    {include file='user/footer.tpl'}
