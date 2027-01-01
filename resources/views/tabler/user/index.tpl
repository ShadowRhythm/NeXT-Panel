{include file='user/header.tpl' page_title='user.dashboard_title'|trans page_section='common.my_account'|trans page_subtitle='user.dashboard_subtitle'|trans}

<style>
/* Animation classes for collapsible sections */
.collapsible-section {
    transition: all 0.35s ease;
    overflow: hidden;
}

.collapsible-section.collapsing {
    opacity: 0.3;
    transform: scale(0.98);
}

.collapsible-section.expanded {
    opacity: 1;
    transform: scale(1);
}

/* Client item hover effects */
.client-item:hover {
    border-color: var(--tblr-primary) !important;
    box-shadow: 0 0.125rem 0.25rem rgba(0, 0, 0, 0.075);
}

/* Copy button feedback */
.copy.copied {
    background-color: var(--tblr-success) !important;
    border-color: var(--tblr-success) !important;
}

.recommended-section {
    background: color-mix(in oklab, var(--tblr-primary) 10%, transparent);
    border: 1px solid color-mix(in oklab, var(--tblr-primary) 20%, transparent);
}

.client-item {
    transition: all 0.3s;
}

.client-item:hover {
    background: var(--tblr-bg-surface-secondary);
}

.client-action-btn {
    white-space: nowrap;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    text-align: center;
    padding: 0.35rem 0.65rem;
    font-size: 0.8125rem;
    min-width: 0;
    transition: all 0.2s ease;
}

.client-action-btn:hover {
    transform: translateY(-1px);
    box-shadow: 0 2px 4px rgba(0, 0, 0, 0.08);
}

.btn-group.client-action-group {
    transition: all 0.2s ease;
}

.btn-group.client-action-group:hover {
    transform: translateY(-1px);
    box-shadow: 0 2px 4px rgba(0, 0, 0, 0.08);
}

.btn-group.client-action-group > .client-action-btn:hover {
    transform: none;
    box-shadow: none;
}

@media (max-width: 576px) {
    .recommended-section h4 {
        font-size: 1rem;
    }
    
    .client-action-btn {
        min-height: 38px;
    }
    
    .client-item {
        padding: 0.75rem !important;
    }
    
    .recommended-section .card-body {
        padding: 0.75rem;
    }
}

/* Accordion styles */
.accordion-button:not(.collapsed) {
    background: var(--tblr-primary-lt);
    color: var(--tblr-primary);
}

/* Sensitive information blur effect */
.spoiler {
    filter: blur(5px);
    transition: filter 0.3s;
}

.spoiler:hover {
    filter: none;
}

#sub-qrcode-url {
    direction: ltr;
    text-align: left;
}

.client-action-group {
    min-width: 0;
    max-width: 100%;
}

.client-action-btn {
    white-space: nowrap;
}

#traffic-log {
    position: relative;
    touch-action: pan-y;
    cursor: crosshair;
}

#traffic-log.zoom-single {
    cursor: default;
}

#traffic-log.is-selecting .apexcharts-tooltip {
    display: none !important;
}

.traffic-zoom-box {
    position: absolute;
    pointer-events: none;
    background: rgba(32, 107, 196, 0.16);
    border: 1px solid rgba(32, 107, 196, 0.7);
    border-radius: 2px;
    z-index: 5;
}

[data-bs-theme="dark"] .traffic-zoom-box {
    background: rgba(96, 165, 250, 0.2);
    border-color: rgba(96, 165, 250, 0.8);
}

#traffic-log .apexcharts-canvas,
#traffic-log .apexcharts-canvas:focus,
#traffic-log .apexcharts-canvas *:focus,
#traffic-log .apexcharts-svg,
#traffic-log .apexcharts-svg:focus {
    outline: none !important;
    box-shadow: none !important;
    user-select: none !important;
    -webkit-user-select: none !important;
}

#traffic-log .apexcharts-yaxis,
#traffic-log .apexcharts-xaxis {
    pointer-events: none !important;
    user-select: none !important;
    -webkit-user-select: none !important;
}

#traffic-log .apexcharts-tooltip {
    background: transparent !important;
    border: none !important;
    box-shadow: none !important;
    padding: 0 !important;
}

#traffic-log .apexcharts-tooltip::before,
#traffic-log .apexcharts-tooltip::after,
#traffic-log .apexcharts-tooltip .apexcharts-tooltip-arrow,
#traffic-log .apexcharts-tooltip:empty,
#traffic-log .apexcharts-tooltip:has(.traffic-tooltip-empty),
#traffic-log .apexcharts-tooltip:not(:has(.traffic-tooltip-card)),
#traffic-log .apexcharts-yaxis-label title,
#traffic-log .apexcharts-xaxis-label title {
    display: none !important;
    content: none !important;
}

/* Latest announcement popup modal */
.ann-popup-modal .modal-content {
    border-radius: 1rem;
    border: 1px solid var(--tblr-border-color);
    box-shadow: 0 24px 60px rgba(0, 0, 0, 0.22);
    overflow: hidden;
}

[data-bs-theme="dark"] .ann-popup-modal .modal-content {
    background: #111827;
    border-color: rgba(148, 163, 184, 0.22);
    box-shadow: 0 28px 70px rgba(0, 0, 0, 0.58);
}

.ann-popup-modal .modal-header {
    padding: 1rem 1.25rem;
    border-bottom: 1px solid var(--tblr-border-color);
}

[data-bs-theme="dark"] .ann-popup-modal .modal-header,
[data-bs-theme="dark"] .ann-popup-modal .modal-footer {
    border-color: rgba(148, 163, 184, 0.16);
    background: #111827;
}

.ann-popup-modal .modal-body {
    padding: 1rem 1.25rem;
    background: var(--tblr-bg-surface-secondary, #f6f8fb);
}

[data-bs-theme="dark"] .ann-popup-modal .modal-body {
    background: #0d1321;
}

.ann-popup-list {
    display: flex;
    flex-direction: column;
    gap: 0.75rem;
}

.ann-popup-item {
    border-radius: 0.75rem;
    border: 1px solid var(--tblr-border-color);
    background: var(--tblr-bg-surface, #fff);
    transition: border-color 0.2s ease, background-color 0.2s ease;
    overflow: hidden;
}

.ann-popup-item:hover {
    border-color: color-mix(in oklab, var(--tblr-primary) 35%, var(--tblr-border-color));
}

.ann-popup-item.is-open {
    border-color: color-mix(in oklab, var(--tblr-primary) 40%, var(--tblr-border-color));
}

[data-bs-theme="dark"] .ann-popup-item {
    background: #192233;
    border-color: rgba(148, 163, 184, 0.18);
}

[data-bs-theme="dark"] .ann-popup-item:hover {
    border-color: rgba(148, 163, 184, 0.36);
}

[data-bs-theme="dark"] .ann-popup-item.is-open {
    border-color: rgba(59, 130, 246, 0.38);
}

.ann-popup-toggle {
    width: 100%;
    border: 0;
    background: transparent;
    color: inherit;
    padding: 0.9rem 1rem;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 0.75rem;
    text-align: start;
    cursor: pointer;
}

.ann-popup-toggle:focus-visible {
    outline: 2px solid var(--tblr-primary);
    outline-offset: -2px;
    border-radius: 0.75rem;
}

.ann-popup-heading {
    min-width: 0;
    flex: 1 1 auto;
    font-size: 0.9375rem;
    font-weight: 600;
    line-height: 1.4;
    color: var(--tblr-body-color);
    overflow-wrap: anywhere;
}

.ann-popup-meta {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    flex: 0 0 auto;
    font-size: 0.78rem;
    color: var(--tblr-secondary);
    white-space: nowrap;
}

.ann-popup-date {
    font-variant-numeric: tabular-nums;
    direction: ltr;
    unicode-bidi: isolate;
}

.ann-popup-badge {
    font-size: 0.7rem;
    font-weight: 600;
    line-height: 1;
    padding: 0.28rem 0.48rem;
    border-radius: 0.375rem;
    background: rgba(47, 179, 68, 0.14);
    color: #2fb344;
}

[data-bs-theme="dark"] .ann-popup-badge {
    background: rgba(34, 197, 94, 0.16);
    color: #4ade80;
}

.ann-popup-chevron {
    font-size: 1rem;
    color: var(--tblr-secondary);
    transition: transform 0.24s ease;
}

.ann-popup-item.is-open .ann-popup-chevron {
    transform: rotate(180deg);
}

.ann-popup-panel {
    display: grid;
    grid-template-rows: 0fr;
    opacity: 0;
    transition: grid-template-rows 0.24s ease, opacity 0.2s ease;
}

.ann-popup-item.is-open .ann-popup-panel {
    grid-template-rows: 1fr;
    opacity: 1;
}

.ann-popup-panel-inner {
    overflow: hidden;
    min-height: 0;
}

.ann-popup-body-wrap {
    padding: 0 1rem 1rem;
}

.ann-popup-content {
    padding: 0.9rem 1rem;
    border-radius: 0.625rem;
    border: 1px solid color-mix(in oklab, var(--tblr-primary) 20%, var(--tblr-border-color));
    background: var(--tblr-bg-surface-secondary, #f6f8fb);
    color: var(--tblr-body-color);
    font-size: 0.875rem;
    line-height: 1.7;
    overflow-wrap: anywhere;
    overflow-x: auto;
}

[data-bs-theme="dark"] .ann-popup-content {
    background: rgba(15, 23, 42, 0.72);
    border-color: rgba(59, 130, 246, 0.22);
    color: #e2e8f0;
}

.ann-popup-content > :last-child {
    margin-bottom: 0;
}

.ann-popup-content img {
    max-width: 100%;
    height: auto;
    border-radius: 0.5rem;
}

.ann-popup-content pre,
.ann-popup-content table {
    max-width: 100%;
    overflow-x: auto;
}

.ann-popup-modal .modal-footer {
    padding: 0.85rem 1.25rem;
    gap: 0.5rem;
    border-top: 1px solid var(--tblr-border-color);
}

@media (max-width: 575.98px) {
    .ann-popup-modal .modal-dialog {
        margin: 0.75rem;
    }

    .ann-popup-modal .modal-header,
    .ann-popup-modal .modal-body,
    .ann-popup-modal .modal-footer {
        padding-left: 0.9rem;
        padding-right: 0.9rem;
    }

    .ann-popup-toggle {
        flex-wrap: wrap;
        align-items: flex-start;
        padding: 0.75rem 0.85rem;
        gap: 0.4rem;
    }

    .ann-popup-heading {
        flex: 1 1 100%;
        font-size: 0.875rem;
    }

    .ann-popup-meta {
        width: 100%;
        flex-wrap: wrap;
        font-size: 0.74rem;
    }

    .ann-popup-chevron {
        margin-inline-start: auto;
    }

    .ann-popup-body-wrap {
        padding: 0 0.85rem 0.85rem;
    }

    .ann-popup-content {
        padding: 0.75rem 0.85rem;
        font-size: 0.84rem;
    }

    .ann-popup-modal .modal-footer {
        flex-wrap: wrap;
    }

    .ann-popup-modal .modal-footer .ann-popup-view-all {
        width: 100%;
        text-align: center;
        margin-inline-end: 0 !important;
        margin-bottom: 0.25rem;
    }
}

@media (prefers-reduced-motion: reduce) {
    .ann-popup-item,
    .ann-popup-chevron,
    .ann-popup-panel {
        transition: none !important;
    }
}
</style>

<div class="page-wrapper">
    <div class="page-header d-print-none">
        <div class="container-xl">
            <div class="row g-2 align-items-center">
                <div class="col next-page-header-moved">
                    <h2 class="page-title">
                        <span class="home-title">{trans key='user.dashboard_title'}</span>
                    </h2>
                    <div class="page-pretitle">
                        <span class="home-subtitle">{trans key='user.dashboard_subtitle'}</span>
                    </div>
                </div>
                <div class="col-auto ms-auto d-print-none">
                    <div class="btn-list">
                        <a href="/user/server" class="btn d-none d-sm-inline-flex align-items-center">
                            <i class="ti ti-server icon me-1"></i>
                            {trans key='common.servers'}
                        </a>
                        <a href="/user/product" class="btn btn-primary d-none d-sm-inline-flex align-items-center">
                            <i class="ti ti-shopping-cart icon me-1"></i>
                            {trans key='common.shop'}
                        </a>
                        <a href="/user/product" class="btn btn-primary btn-icon d-sm-none" aria-label="{trans key='common.shop'}">
                            <i class="ti ti-shopping-cart icon"></i>
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            <div class="row row-cards">
                <div class="col-12">
                    <div class="row row-deck row-cards next-kpi-grid">
                        <div class="col-6 col-lg-3">
                            <div class="card next-kpi-card">
                                <div class="card-body">
                                    <div class="next-kpi-header">
                                        <div class="next-kpi-label">{trans key='user.user_class'}</div>
                                        <span class="next-kpi-icon bg-primary-lt text-primary">
                                            <i class="ti ti-shield-star icon"></i>
                                        </span>
                                    </div>
                                    <div class="next-kpi-value"><span dir="ltr">LV. {$user_class}</span></div>
                                    <div class="next-kpi-meta">
                                        {if $active_tabp_name !== ''}
                                            <span class="text-truncate d-block" title="{$active_tabp_name|escape}">{$active_tabp_name|escape}</span>
                                        {elseif $user_class > 0}
                                            <span>{trans key='user.duration_days' days=$class_expire_days}</span>
                                        {else}
                                            <a href="/user/product" class="link-primary">{trans key='user.shop'}</a>
                                        {/if}
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-6 col-lg-3">
                            <div class="card next-kpi-card">
                                <div class="card-body">
                                    <div class="next-kpi-header">
                                        <div class="next-kpi-label">{trans key='user.balance'}</div>
                                        <span class="next-kpi-icon bg-green-lt text-green">
                                            <i class="ti ti-wallet icon"></i>
                                        </span>
                                    </div>
                                    <div class="d-flex align-items-center justify-content-between gap-1 gap-sm-2">
                                        <div class="next-kpi-value"><span dir="ltr">{$user_money|default:0|string_format:"%.2f"}</span></div>
                                        <a href="/user/money" class="btn btn-sm btn-icon flex-shrink-0" aria-label="{trans key='user.balance'}">
                                            <i class="ti ti-plus icon"></i>
                                        </a>
                                    </div>
                                    <div class="next-kpi-meta">
                                        <a href="/user/money" class="link-secondary">{trans key='common.money'}</a>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-6 col-lg-3">
                            <div class="card next-kpi-card">
                                <div class="card-body">
                                    <div class="next-kpi-header">
                                        <div class="next-kpi-label">{trans key='user.expire_time'}</div>
                                        <span class="next-kpi-icon bg-azure-lt text-azure">
                                            <i class="ti ti-calendar-event icon"></i>
                                        </span>
                                    </div>
                                    <div class="d-flex align-items-center justify-content-between gap-1 gap-sm-2">
                                        <div class="next-kpi-value">
                                            {if $user_class > 0 && $user->class_expire && $user->class_expire != '0000-00-00 00:00:00'}
                                                <span dir="ltr" title="{$user->class_expire|escape}">{$user->class_expire|date_format:"%Y-%m-%d"}</span>
                                            {else}
                                                {trans key='user.order_status_expired'}
                                            {/if}
                                        </div>
                                        <a href="/user/product" class="btn btn-sm btn-icon flex-shrink-0" aria-label="{trans key='user.buy'}" title="{trans key='user.buy'}">
                                            <i class="ti ti-shopping-cart icon"></i>
                                        </a>
                                    </div>
                                    <div class="next-kpi-meta">
                                        {if $user_class > 0 && $user->class_expire && $user->class_expire != '0000-00-00 00:00:00'}
                                            <span>{trans key='user.duration_days' days=$class_expire_days}</span>
                                        {else}
                                            <span>{trans key='user.order_status_expired'}</span>
                                        {/if}
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-6 col-lg-3">
                            <div class="card next-kpi-card">
                                <div class="card-body">
                                    <div class="next-kpi-header">
                                        <div class="next-kpi-label">{trans key='user.speed_limit'}</div>
                                        <span class="next-kpi-icon bg-purple-lt text-purple">
                                            <i class="ti ti-gauge icon"></i>
                                        </span>
                                    </div>
                                    <div class="next-kpi-value">
                                        {if $speed_limit > 0}<span dir="ltr">{$speed_limit} Mbps</span>{else}{trans key='user.unlimited'}{/if}
                                    </div>
                                    <div class="next-kpi-meta">
                                        <span>{trans key='user.ip_limit'}: {if $ip_limit > 0}{$ip_limit}{else}{trans key='user.unlimited'}{/if}</span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="col-lg-6 col-sm-12">
                    <div class="card next-hero-card">
                        <div class="card-header">
                            <h3 class="card-title">{trans key='user.quick_setup'}</h3>
                        </div>
                        <div class="card-body">
                            {if ! empty($node_choice['is_shown'])}
                                {include file='user/node_choice.tpl'}
                            {/if}
                            <div class="recommended-section p-3 bg-primary-lt rounded mb-3">
                                <h4 class="mb-3">
                                    <i class="ti ti-rocket"></i> 
                                    {trans key='user.recommended_client_for_os' os='<span id="detected-os" class="text-primary">Windows</span>'}
                                </h4>
                                <div class="row g-3" id="recommended-clients">
                                </div>
                            </div>

                            <div class="text-center">
                                <button class="btn btn-ghost-primary" type="button" data-bs-toggle="collapse" 
                                        data-bs-target="#all-platforms" aria-expanded="false">
                                    <i class="ti ti-package"></i> 
                                    {trans key='user.view_other_platforms'}
                                    <i class="ti ti-chevron-down ms-1"></i>
                                </button>
                            </div>
                            
                            <div class="collapse mt-3" id="all-platforms">
                                <div class="accordion" id="platform-accordion">
                                </div>
                                
                                <div class="mt-3 p-3 bg-secondary-lt rounded">
                                    <h5 class="mb-2">{trans key='user.advanced_sub_formats'}</h5>
                                    <div class="small text-secondary mb-2">{trans key='user.advanced_sub_desc'}</div>
                                    <div class="d-flex flex-wrap gap-2">
                                        <div class="btn-group btn-group-sm">
                                            <button class="btn btn-outline-secondary copy" data-sub-base="{$UniversalSub|escape}/json" data-clipboard-text="{$UniversalSub|escape}/json{$only_suffix|escape}">
                                                {trans key='user.json_format'}
                                            </button>
                                            <button class="btn btn-outline-secondary btn-qrcode" type="button" data-bs-toggle="modal" data-bs-target="#sub-qrcode-modal" data-sub-base="{$UniversalSub|escape}/json" data-url="{$UniversalSub|escape}/json{$only_suffix|escape}" data-title="{trans key='user.json_format'}" title="{trans key='user.scan_qrcode'}">
                                                <i class="ti ti-qrcode"></i>
                                            </button>
                                        </div>
                                        <div class="btn-group btn-group-sm">
                                            <button class="btn btn-outline-secondary copy" data-sub-base="{$UniversalSub|escape}/v2rayjson" data-clipboard-text="{$UniversalSub|escape}/v2rayjson{$only_suffix|escape}">
                                                V2Ray JSON
                                            </button>
                                            <button class="btn btn-outline-secondary btn-qrcode" type="button" data-bs-toggle="modal" data-bs-target="#sub-qrcode-modal" data-sub-base="{$UniversalSub|escape}/v2rayjson" data-url="{$UniversalSub|escape}/v2rayjson{$only_suffix|escape}" data-title="V2Ray JSON" title="{trans key='user.scan_qrcode'}">
                                                <i class="ti ti-qrcode"></i>
                                            </button>
                                        </div>
                                        {if $public_setting['enable_ss_sub']}
                                        <div class="btn-group btn-group-sm">
                                            <button class="btn btn-outline-secondary copy" data-sub-base="{$UniversalSub|escape}/sip008" data-clipboard-text="{$UniversalSub|escape}/sip008{$only_suffix|escape}">
                                                SIP008
                                            </button>
                                            <button class="btn btn-outline-secondary btn-qrcode" type="button" data-bs-toggle="modal" data-bs-target="#sub-qrcode-modal" data-sub-base="{$UniversalSub|escape}/sip008" data-url="{$UniversalSub|escape}/sip008{$only_suffix|escape}" data-title="SIP008" title="{trans key='user.scan_qrcode'}">
                                                <i class="ti ti-qrcode"></i>
                                            </button>
                                        </div>
                                        <div class="btn-group btn-group-sm">
                                            <button class="btn btn-outline-secondary copy" data-sub-base="{$UniversalSub|escape}/ss" data-clipboard-text="{$UniversalSub|escape}/ss{$only_suffix|escape}">
                                                Shadowsocks
                                            </button>
                                            <button class="btn btn-outline-secondary btn-qrcode" type="button" data-bs-toggle="modal" data-bs-target="#sub-qrcode-modal" data-sub-base="{$UniversalSub|escape}/ss" data-url="{$UniversalSub|escape}/ss{$only_suffix|escape}" data-title="Shadowsocks" title="{trans key='user.scan_qrcode'}">
                                                <i class="ti ti-qrcode"></i>
                                            </button>
                                        </div>
                                        {/if}
                                        {if $public_setting['enable_v2_sub']}
                                        <div class="btn-group btn-group-sm">
                                            <button class="btn btn-outline-secondary copy" data-sub-base="{$UniversalSub|escape}/v2ray" data-clipboard-text="{$UniversalSub|escape}/v2ray{$only_suffix|escape}">
                                                V2Ray
                                            </button>
                                            <button class="btn btn-outline-secondary btn-qrcode" type="button" data-bs-toggle="modal" data-bs-target="#sub-qrcode-modal" data-sub-base="{$UniversalSub|escape}/v2ray" data-url="{$UniversalSub|escape}/v2ray{$only_suffix|escape}" data-title="V2Ray" title="{trans key='user.scan_qrcode'}">
                                                <i class="ti ti-qrcode"></i>
                                            </button>
                                        </div>
                                        {/if}
                                        {if $public_setting['enable_trojan_sub']}
                                        <div class="btn-group btn-group-sm">
                                            <button class="btn btn-outline-secondary copy" data-sub-base="{$UniversalSub|escape}/trojan" data-clipboard-text="{$UniversalSub|escape}/trojan{$only_suffix|escape}">
                                                Trojan
                                            </button>
                                            <button class="btn btn-outline-secondary btn-qrcode" type="button" data-bs-toggle="modal" data-bs-target="#sub-qrcode-modal" data-sub-base="{$UniversalSub|escape}/trojan" data-url="{$UniversalSub|escape}/trojan{$only_suffix|escape}" data-title="Trojan" title="{trans key='user.scan_qrcode'}">
                                                <i class="ti ti-qrcode"></i>
                                            </button>
                                        </div>
                                        {/if}
                                    </div>
                                </div>
                                
                                <div class="mt-3">
                                    <button class="btn btn-ghost-secondary w-100" type="button" data-bs-toggle="collapse" 
                                            data-bs-target="#connection-info" aria-expanded="false">
                                        <i class="ti ti-info-circle"></i> 
                                        {trans key='user.view_connection_info'}
                                        <i class="ti ti-chevron-down ms-1"></i>
                                    </button>
                                    <div class="collapse mt-2" id="connection-info">
                                        <div class="p-3 bg-body-tertiary border rounded">
                                            <div class="table-responsive">
                                                <table class="table table-sm mb-0">
                                                    <tbody>
                                                    <tr>
                                                        <td class="text-secondary" style="width: 100px;">{trans key='user.port'}</td>
                                                        <td><code>{$user->port|escape}</code></td>
                                                    </tr>
                                                    <tr>
                                                        <td class="text-secondary">{trans key='user.connection_password'}</td>
                                                        <td><code class="spoiler">{$user->passwd|escape}</code></td>
                                                    </tr>
                                                    <tr>
                                                        <td class="text-secondary">{trans key='user.uuid'}</td>
                                                        <td><code class="spoiler" style="font-size: 0.8em;">{$user->uuid|escape}</code></td>
                                                    </tr>
                                                    <tr>
                                                        <td class="text-secondary">{trans key='user.encryption_method'}</td>
                                                        <td><code>{$user->method|escape}</code></td>
                                                    </tr>
                                                    </tbody>
                                                </table>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-lg-6 col-sm-12">
                    <div class="row row-cards">
                        <div class="col-12">
                            <div class="card">
                                <div class="card-body">
                                    <h3 class="card-title">{trans key='user.traffic_usage'}</h3>
                                    <div class="progress progress-separated mb-3">
                                        {if $user->LastusedTrafficPercent() < '1'}
                                        <div class="progress-bar bg-primary" role="progressbar" style="width: 1%"></div>
                                        {else}
                                        <div class="progress-bar bg-primary" role="progressbar"
                                             style="width: {$user->LastusedTrafficPercent()}%">
                                        </div>
                                        {/if}
                                        {if $user->TodayusedTrafficPercent() < '1'}
                                        <div class="progress-bar bg-success" role="progressbar" style="width: 1%"></div>
                                        {else}
                                        <div class="progress-bar bg-success" role="progressbar"
                                             style="width: {$user->TodayusedTrafficPercent()}%"></div>
                                        {/if}
                                    </div>
                                    <div class="row">
                                        <div class="col-auto d-flex align-items-center pe-2">
                                            <span class="legend me-2 bg-primary"></span>
                                            <span>{trans key='user.past_usage' traffic=$user->LastusedTraffic()}</span>
                                        </div>
                                        <div class="col-auto d-flex align-items-center px-2">
                                            <span class="legend me-2 bg-success"></span>
                                            <span>{trans key='user.today_usage' traffic=$user->TodayusedTraffic()}</span>
                                        </div>
                                        <div class="col-auto d-flex align-items-center ps-2">
                                            <span class="legend me-2"></span>
                                            <span>{trans key='user.remaining_traffic' traffic=$user->unusedTraffic()}</span>
                                        </div>
                                    </div>
                                    {if $rollover_enabled || $rollover_total_bytes > 0}
                                        <div class="mt-3 pt-3 border-top">
                                            <div class="d-flex align-items-center justify-content-between mb-2">
                                                <div class="small fw-semibold">
                                                    <i class="ti ti-rotate-clockwise-2 icon me-1 text-azure"></i>
                                                    {trans key='user.rollover_usage_title'}
                                                </div>
                                                <div class="d-flex align-items-center gap-1">
                                                    <span class="badge bg-azure-lt">{trans key='user.rollover_priority_badge'}</span>
                                                    {if $rollover_total_bytes > 0 && $rollover_remaining_bytes === 0}
                                                        <span class="badge bg-secondary-lt">{trans key='user.rollover_exhausted'}</span>
                                                    {/if}
                                                </div>
                                            </div>
                                            <div class="progress progress-sm mb-2">
                                                <div class="progress-bar bg-azure" role="progressbar"
                                                     style="width: {$rollover_used_percent}%"></div>
                                            </div>
                                            <div class="row small">
                                                <div class="col-auto d-flex align-items-center pe-2">
                                                    <span class="legend me-2 bg-azure"></span>
                                                    <span>{trans key='user.rollover_used_label' traffic=$rollover_used_text}</span>
                                                </div>
                                                <div class="col-auto d-flex align-items-center px-2">
                                                    <span class="legend me-2"></span>
                                                    <span>{trans key='user.rollover_remain_label' traffic=$rollover_remaining_text}</span>
                                                </div>
                                                <div class="col-auto d-flex align-items-center ps-2 text-secondary">
                                                    <span>{trans key='user.rollover_total_label' traffic=$rollover_total_text}</span>
                                                </div>
                                            </div>
                                            {if $rollover_pending_estimated_bytes > 0}
                                                <div class="small text-info mt-2">
                                                    <i class="ti ti-arrow-forward-up icon me-1"></i>
                                                    {if $rollover_has_active_tabp}
                                                        {trans key='user.rollover_active_notice' eligible=$rollover_pending_eligible_text rate=$rollover_rate_percent estimated=$rollover_pending_estimated_text}
                                                    {else}
                                                        {trans key='user.rollover_pending_notice' eligible=$rollover_pending_eligible_text rate=$rollover_rate_percent estimated=$rollover_pending_estimated_text}
                                                    {/if}
                                                </div>
                                            {/if}
                                        </div>
                                    {/if}
                                    {if $gift_total_bytes > 0}
                                        <div class="mt-3 pt-3 border-top">
                                            <div class="d-flex align-items-center justify-content-between mb-2">
                                                <div class="small fw-semibold">
                                                    <i class="ti ti-gift icon me-1 text-teal"></i>
                                                    {trans key='user.gift_traffic_usage_title'}
                                                </div>
                                                <div class="d-flex align-items-center gap-1">
                                                    <span class="badge bg-teal-lt">{trans key='user.gift_traffic_priority_badge'}</span>
                                                    {if $gift_remaining_bytes === 0}
                                                        <span class="badge bg-secondary-lt">{trans key='user.rollover_exhausted'}</span>
                                                    {/if}
                                                </div>
                                            </div>
                                            <div class="progress progress-sm mb-2">
                                                <div class="progress-bar bg-teal" role="progressbar"
                                                     style="width: {$gift_used_percent}%"></div>
                                            </div>
                                            <div class="row small">
                                                <div class="col-auto d-flex align-items-center pe-2">
                                                    <span class="legend me-2 bg-teal"></span>
                                                    <span>{trans key='user.gift_traffic_used_label' traffic=$gift_used_text}</span>
                                                </div>
                                                <div class="col-auto d-flex align-items-center px-2">
                                                    <span class="legend me-2"></span>
                                                    <span>{trans key='user.gift_traffic_remain_label' traffic=$gift_remaining_text}</span>
                                                </div>
                                                <div class="col-auto d-flex align-items-center ps-2 text-secondary">
                                                    <span>{trans key='user.gift_traffic_total_label' traffic=$gift_total_text}</span>
                                                </div>
                                            </div>
                                        </div>
                                    {/if}
                                    <p class="my-3">
                                        {if $user->class === 0}
                                        {trans key='user.go_to'}
                                        <a href="/user/product">{trans key='user.shop'}</a>
                                        {trans key='user.to_buy_package'}
                                        {else}
                                        {trans key='user.account_expire_notice' class=$user->class days=$class_expire_days expire=$user->class_expire}
                                        {/if}
                                    </p>
                                </div>
                            </div>
                        </div>
                        {if $public_setting['traffic_log']}
                        <div class="col-12">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title" id="traffic-chart-title">{trans key='user.hourly_usage'}</h3>
                                    <div class="card-actions d-flex align-items-center gap-2 flex-wrap">
                                        <button type="button" class="btn btn-sm btn-outline-secondary d-none" id="btn-traffic-reset">
                                            <i class="ti ti-zoom-reset me-1"></i>{trans key='common.reset'}
                                        </button>
                                        <div class="btn-group btn-group-sm" role="group">
                                            <button type="button" class="btn btn-primary active" id="btn-traffic-24h">{trans key='user.24_hours'}</button>
                                            <button type="button" class="btn btn-outline-primary" id="btn-traffic-30d">{trans key='user.30_days'}</button>
                                            <button type="button" class="btn btn-outline-primary" id="btn-traffic-12m">{trans key='user.12_months'}</button>
                                        </div>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <div id="traffic-log" dir="ltr"></div>
                                </div>
                            </div>
                        </div>
                        {/if}
                        {if $public_setting['enable_checkin']}
                        <div class="col-12">
                            <div class="card">
                                <div class="card-stamp">
                                    <div class="card-stamp-icon bg-green">
                                        <i class="ti ti-check"></i>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <h3 class="card-title">{trans key='user.daily_checkin'}</h3>
                                    <p>
                                        {if $public_setting['checkin_min'] !== $public_setting['checkin_max']}
                                        {trans key='user.checkin_range_reward' min=$public_setting['checkin_min'] max=$public_setting['checkin_max']}
                                        {else}
                                        {trans key='user.checkin_fixed_reward' min=$public_setting['checkin_min']}
                                        {/if}
                                    </p>
                                    <p>
                                        {trans key='user.last_checkin_time' time="<code id='last-checkin-time'>{$user->lastCheckInTime()}</code>"}
                                    </p>
                                </div>
                                <div class="card-footer">
                                    <div class="d-flex">
                                        {if !$user->isAbleToCheckin()}
                                        <button id="check-in" class="btn btn-primary ms-auto" disabled>{trans key='user.already_checked_in'}</button>
                                        {else}
                                        {if $public_setting['enable_checkin_captcha']}
                                        {include file='captcha/div.tpl'}
                                        {/if}
                                        <button id="check-in" class="btn btn-primary ms-auto"
                                            hx-post="/user/checkin" hx-swap="none" hx-vals='js:{
                                            {if $public_setting['enable_checkin_captcha']}
                                            {include file='captcha/ajax.tpl'}
                                            {/if}
                                            }'>
                                            {trans key='user.checkin'}
                                        </button>
                                        {/if}
                                    </div>
                                </div>
                            </div>
                        </div>
                        {/if}
                        <div class="col-12">
                            <div class="card">
                                <div class="ribbon ribbon-top bg-yellow">
                                    <i class="ti ti-bell-ringing icon"></i>
                                </div>
                                <div class="card-body">
                                    <h3 class="card-title">
                                        {trans key='user.pinned_announcement'}
                                        {if $ann !== null}
                                        <span class="card-subtitle">{$ann->date}</span>
                                        {/if}
                                    </h3>
                                    <p class="text-secondary">
                                        {if $ann !== null}
                                        {$ann->content}
                                        {else}
                                        {trans key='user.no_announcement'}
                                        {/if}
                                    </p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    {if $public_setting['enable_checkin_captcha'] && $user->isAbleToCheckin()}
        {include file='captcha/js.tpl'}
    {/if}

    {if $public_setting['traffic_log']}
    <script src="//{$config['jsdelivr_url']}/npm/@tabler/core@latest/dist/libs/apexcharts/dist/apexcharts.min.js"></script>
    <script>
        const trafficRanges = {
            '24h': {
                title: "{trans key='user.hourly_usage' escape='js'}",
                billed: {$traffic_logs},
                raw: {$raw_traffic_logs},
                billedBytes: {$traffic_billed_bytes|default:'[]'},
                rawBytes: {$traffic_raw_bytes|default:'[]'},
                categories: {$traffic_logs_labels},
                unit: "{$traffic_unit|default:'MB'|escape:'js'}",
                xTitle: "{trans key='user.hour' escape='js'}"
            },
            '30d': {
                title: "{trans key='user.daily_usage' escape='js'}",
                billed: {$daily_traffic_logs},
                raw: {$raw_daily_traffic_logs},
                billedBytes: {$daily_billed_bytes|default:'[]'},
                rawBytes: {$daily_raw_bytes|default:'[]'},
                categories: {$daily_traffic_labels},
                unit: "{$daily_traffic_unit|default:'MB'|escape:'js'}",
                xTitle: "{trans key='user.day' escape='js'}"
            },
            '12m': {
                title: "{trans key='user.monthly_usage' escape='js'}",
                billed: {$monthly_traffic_logs},
                raw: {$raw_monthly_traffic_logs},
                billedBytes: {$monthly_billed_bytes|default:'[]'},
                rawBytes: {$monthly_raw_bytes|default:'[]'},
                categories: {$monthly_traffic_labels},
                unit: "{$monthly_traffic_unit|default:'GB'|escape:'js'}",
                xTitle: "{trans key='user.month' escape='js'}"
            }
        };

        const trafficLabels = {
            billed: "{trans key='user.billed_traffic_label' escape='js'}",
            raw: "{trans key='user.raw_traffic_label' escape='js'}",
            rate: "{trans key='user.effective_rate_label' escape='js'}"
        };

        let currentTrafficRange = '24h';
        let currentZoomSlice = null; // null or { start: int, end: int } inclusive indices
        let currentSliceDivisor = 1048576; // bytes per series unit for active slice

        function isDarkTheme() {
            return document.documentElement.getAttribute('data-bs-theme') === 'dark' ||
                document.body.getAttribute('data-bs-theme') === 'dark';
        }

        function getThemeColor() {
            if (window.tabler) {
                if (typeof window.tabler.getColor === 'function') {
                    return window.tabler.getColor('primary');
                }
                if (window.tabler.tabler && typeof window.tabler.tabler.getColor === 'function') {
                    return window.tabler.tabler.getColor('primary');
                }
            }
            return '#206bc4';
        }

        function getChartPalette() {
            const dark = isDarkTheme();
            return {
                dark: dark,
                primary: getThemeColor(),
                raw: dark ? '#7db8fb' : '#93c5fd',
                fore: dark ? '#cbd5e1' : '#64748b',
                grid: dark ? 'rgba(255, 255, 255, 0.08)' : 'rgba(0, 0, 0, 0.08)',
                ticks: dark ? 'rgba(255, 255, 255, 0.16)' : 'rgba(0, 0, 0, 0.16)'
            };
        }

        function escapeTrafficHtml(str) {
            return String(str)
                .replace(/&/g, '&amp;')
                .replace(/</g, '&lt;')
                .replace(/>/g, '&gt;')
                .replace(/"/g, '&quot;');
        }

        function unitToBytes(val, unit) {
            const num = Math.max(0, Number(val) || 0);
            if (unit === 'GB') return num * 1073741824;
            if (unit === 'TB') return num * 1099511627776;
            if (unit === 'KB') return num * 1024;
            return num * 1048576;
        }

        function formatBytesAuto(bytes) {
            const b = Math.max(0, Number(bytes) || 0);
            if (b === 0) return '0 B';
            const units = ['B', 'KB', 'MB', 'GB', 'TB'];
            let val = b;
            let idx = 0;
            while (val >= 1024 && idx < units.length - 1) {
                val /= 1024;
                idx++;
            }
            return (idx === 0 ? Math.round(val) : val.toFixed(2)) + ' ' + units[idx];
        }

        function formatYAxisValue(val) {
            const num = Number(val || 0);
            if (num <= 0) return '0';
            return formatBytesAuto(num * currentSliceDivisor);
        }

        function getEffectiveSlice(conf) {
            const total = Array.isArray(conf && conf.categories) ? conf.categories.length : 0;
            if (total === 0) {
                return { start: 0, end: -1, zoomed: false };
            }
            if (currentZoomSlice && Number.isInteger(currentZoomSlice.start) && Number.isInteger(currentZoomSlice.end)) {
                const start = Math.max(0, Math.min(total - 1, currentZoomSlice.start));
                const end = Math.max(start, Math.min(total - 1, currentZoomSlice.end));
                if (start > 0 || end < total - 1) {
                    return { start: start, end: end, zoomed: true };
                }
            }
            return { start: 0, end: total - 1, zoomed: false };
        }

        function getSliceBilledBytes(conf, slice) {
            const activeSlice = slice || getEffectiveSlice(conf);
            if (activeSlice.end < activeSlice.start) return [];
            const unit = (conf && conf.unit) || 'MB';
            const billedBytesArr = Array.isArray(conf && conf.billedBytes) ? conf.billedBytes : null;
            const billedArr = Array.isArray(conf && conf.billed) ? conf.billed : [];
            const bytesList = [];
            for (let i = activeSlice.start; i <= activeSlice.end; i++) {
                if (billedBytesArr && billedBytesArr[i] !== undefined) {
                    bytesList.push(Math.max(0, Number(billedBytesArr[i]) || 0));
                } else {
                    bytesList.push(unitToBytes(billedArr[i], unit));
                }
            }
            return bytesList;
        }

        function getSliceDivisor(bytesList) {
            let maxBytes = 0;
            for (let i = 0; i < bytesList.length; i++) {
                if (bytesList[i] > maxBytes) maxBytes = bytesList[i];
            }
            if (maxBytes === 0) return { divisor: 1048576, maxBytes: 0 };
            if (maxBytes >= 1099511627776) return { divisor: 1099511627776, maxBytes: maxBytes };
            if (maxBytes >= 1073741824) return { divisor: 1073741824, maxBytes: maxBytes };
            if (maxBytes >= 1048576) return { divisor: 1048576, maxBytes: maxBytes };
            if (maxBytes >= 1024) return { divisor: 1024, maxBytes: maxBytes };
            return { divisor: 1, maxBytes: maxBytes };
        }

        function buildYAxisConfig(palette, maxBytes) {
            const isEmpty = maxBytes <= 0;
            return {
                min: isEmpty ? 0 : undefined,
                max: isEmpty ? 1 : undefined,
                tickAmount: isEmpty ? 1 : undefined,
                tooltip: {
                    enabled: false
                },
                labels: {
                    padding: 8,
                    style: {
                        colors: palette.fore
                    },
                    formatter: formatYAxisValue
                }
            };
        }

        function updateZoomUiState(conf, slice) {
            const activeSlice = slice || getEffectiveSlice(conf);
            const btnReset = document.getElementById('btn-traffic-reset');
            if (btnReset) {
                btnReset.classList.toggle('d-none', !activeSlice.zoomed);
            }
            const chartElement = document.getElementById('traffic-log');
            if (chartElement) {
                chartElement.classList.toggle('zoom-single', activeSlice.end <= activeSlice.start);
            }
        }

        function stripYAxisSvgTitles(chartContext) {
            if (!chartContext || !chartContext.el) return;
            chartContext.el.querySelectorAll('.apexcharts-yaxis-label title, .apexcharts-xaxis-label title').forEach(node => node.remove());
        }

        function getTrafficChartConfig(rangeKey) {
            const conf = trafficRanges[rangeKey] || trafficRanges['24h'];
            const palette = getChartPalette();
            const slice = getEffectiveSlice(conf);
            const bytesList = getSliceBilledBytes(conf, slice);
            const scale = getSliceDivisor(bytesList);
            currentSliceDivisor = scale.divisor;
            const seriesData = bytesList.map(b => Number((b / scale.divisor).toFixed(4)));
            const categories = Array.isArray(conf.categories)
                ? conf.categories.slice(slice.start, slice.end + 1)
                : [];
            return {
                chart: {
                    type: "bar",
                    background: "transparent",
                    foreColor: palette.fore,
                    fontFamily: "inherit",
                    height: '100%',
                    parentHeightOffset: 0,
                    toolbar: {
                        show: false
                    },
                    zoom: {
                        enabled: false
                    },
                    selection: {
                        enabled: false
                    },
                    animations: {
                        enabled: true
                    },
                    events: {
                        mounted: stripYAxisSvgTitles,
                        updated: stripYAxisSvgTitles
                    }
                },
                theme: {
                    mode: palette.dark ? 'dark' : 'light'
                },
                stroke: {
                    width: 0
                },
                plotOptions: {
                    bar: {
                        columnWidth: "60%",
                        borderRadius: 3
                    }
                },
                dataLabels: {
                    enabled: false
                },
                fill: {
                    opacity: 1
                },
                series: [
                    {
                        name: trafficLabels.billed,
                        data: seriesData
                    }
                ],
                tooltip: {
                    theme: "dark",
                    shared: true,
                    intersect: false,
                    custom: function ({ dataPointIndex, w }) {
                        const tooltipEl = w && w.globals && w.globals.dom && w.globals.dom.baseEl
                            ? w.globals.dom.baseEl.querySelector('.apexcharts-tooltip')
                            : document.querySelector('#traffic-log .apexcharts-tooltip');
                        if (typeof dataPointIndex !== 'number' || dataPointIndex < 0) {
                            if (tooltipEl) tooltipEl.style.display = 'none';
                            return '<span class="traffic-tooltip-empty"></span>';
                        }
                        if (tooltipEl) tooltipEl.style.display = '';
                        const activeConf = trafficRanges[currentTrafficRange] || trafficRanges['24h'];
                        const activeSlice = getEffectiveSlice(activeConf);
                        const realIndex = activeSlice.start + dataPointIndex;
                        const activePalette = getChartPalette();
                        const categories = Array.isArray(activeConf.categories) ? activeConf.categories : [];
                        const category = categories[realIndex] ?? '';
                        const unit = activeConf.unit || 'MB';
                        const billedBytesArr = Array.isArray(activeConf.billedBytes) ? activeConf.billedBytes : [];
                        const rawBytesArr = Array.isArray(activeConf.rawBytes) ? activeConf.rawBytes : [];
                        const billedBytes = billedBytesArr[realIndex] !== undefined
                            ? Math.max(0, Number(billedBytesArr[realIndex]) || 0)
                            : unitToBytes((activeConf.billed || [])[realIndex], unit);
                        const rawBytes = rawBytesArr[realIndex] !== undefined
                            ? Math.max(0, Number(rawBytesArr[realIndex]) || 0)
                            : unitToBytes((activeConf.raw || [])[realIndex], unit);
                        const rateRow = rawBytes > 0
                            ? '<div class="apexcharts-tooltip-y-group" style="color:#cbd5e1;padding-left:16px;"><span class="apexcharts-tooltip-text-y-label">' +
                              escapeTrafficHtml(trafficLabels.rate) + ': </span><span class="apexcharts-tooltip-text-y-value" style="color:#f8fafc;">' +
                              (billedBytes / rawBytes).toFixed(2) + 'x</span></div>'
                            : '';

                        return '<div class="traffic-tooltip-card" style="background:#1e293b;color:#f8fafc;border:1px solid rgba(255,255,255,0.12);border-radius:6px;box-shadow:0 6px 16px rgba(0,0,0,0.28);overflow:hidden;">' +
                            '<div class="apexcharts-tooltip-title" style="font-weight:600;background:rgba(255,255,255,0.06);border-bottom:1px solid rgba(255,255,255,0.08);color:#f8fafc;">' +
                            escapeTrafficHtml(category) + ' ' + escapeTrafficHtml(activeConf.xTitle || '') +
                            '</div>' +
                            '<div class="apexcharts-tooltip-series-group apexcharts-active" style="display:block;padding:6px 10px;">' +
                            '<div class="apexcharts-tooltip-text">' +
                            '<div class="apexcharts-tooltip-y-group" style="display:flex;align-items:center;color:#cbd5e1;">' +
                            '<span class="apexcharts-tooltip-marker" style="background:' + activePalette.primary + ';width:10px;height:10px;margin-right:6px;flex-shrink:0;"></span>' +
                            '<span class="apexcharts-tooltip-text-y-label">' + escapeTrafficHtml(trafficLabels.billed) + ': </span>' +
                            '<span class="apexcharts-tooltip-text-y-value" style="color:#f8fafc;">' + escapeTrafficHtml(formatBytesAuto(billedBytes)) + '</span>' +
                            '</div>' +
                            '<div class="apexcharts-tooltip-y-group" style="color:#cbd5e1;padding-left:16px;">' +
                            '<span class="apexcharts-tooltip-text-y-label">' + escapeTrafficHtml(trafficLabels.raw) + ': </span>' +
                            '<span class="apexcharts-tooltip-text-y-value" style="color:#f8fafc;">' + escapeTrafficHtml(formatBytesAuto(rawBytes)) + '</span>' +
                            '</div>' +
                            rateRow +
                            '</div></div></div>';
                    }
                },
                grid: {
                    borderColor: palette.grid,
                    padding: {
                        top: -10,
                        right: 12,
                        left: 10,
                        bottom: 0
                    },
                    strokeDashArray: 4
                },
                xaxis: {
                    min: undefined,
                    max: undefined,
                    title: {
                        text: conf.xTitle,
                        style: {
                            color: palette.fore
                        }
                    },
                    labels: {
                        padding: 0,
                        style: {
                            colors: palette.fore
                        }
                    },
                    tooltip: {
                        enabled: false
                    },
                    axisBorder: {
                        show: false
                    },
                    axisTicks: {
                        show: true,
                        color: palette.ticks
                    },
                    categories: categories
                },
                yaxis: buildYAxisConfig(palette, scale.maxBytes),
                colors: [palette.primary],
                legend: {
                    show: false
                }
            };
        }

        let trafficChart = null;

        function switchTrafficRange(rangeKey, preserveZoom = false) {
            if (!trafficChart || !trafficRanges[rangeKey]) return;
            if (!preserveZoom) {
                currentZoomSlice = null;
            }
            currentTrafficRange = rangeKey;
            const conf = trafficRanges[rangeKey];
            const palette = getChartPalette();
            const slice = getEffectiveSlice(conf);
            const bytesList = getSliceBilledBytes(conf, slice);
            const scale = getSliceDivisor(bytesList);
            currentSliceDivisor = scale.divisor;
            const seriesData = bytesList.map(b => Number((b / scale.divisor).toFixed(4)));
            const slicedCategories = Array.isArray(conf.categories)
                ? conf.categories.slice(slice.start, slice.end + 1)
                : [];

            trafficChart.updateOptions({
                chart: {
                    background: "transparent",
                    foreColor: palette.fore
                },
                theme: {
                    mode: palette.dark ? 'dark' : 'light'
                },
                colors: [palette.primary],
                series: [
                    {
                        name: trafficLabels.billed,
                        data: seriesData
                    }
                ],
                grid: {
                    borderColor: palette.grid
                },
                xaxis: {
                    min: undefined,
                    max: undefined,
                    title: {
                        text: conf.xTitle,
                        style: {
                            color: palette.fore
                        }
                    },
                    labels: {
                        padding: 0,
                        style: {
                            colors: palette.fore
                        }
                    },
                    axisTicks: {
                        show: true,
                        color: palette.ticks
                    },
                    categories: slicedCategories
                },
                yaxis: buildYAxisConfig(palette, scale.maxBytes)
            });

            const titleEl = document.getElementById('traffic-chart-title');
            if (titleEl) {
                titleEl.textContent = conf.title;
            }

            updateZoomUiState(conf, slice);
            const chartElement = document.getElementById('traffic-log');
            if (chartElement) {
                ensureTrafficZoomBox(chartElement);
            }

            const buttons = {
                '24h': document.getElementById('btn-traffic-24h'),
                '30d': document.getElementById('btn-traffic-30d'),
                '12m': document.getElementById('btn-traffic-12m')
            };

            for (const key in buttons) {
                const btn = buttons[key];
                if (btn) {
                    if (key === rangeKey) {
                        btn.classList.add('btn-primary', 'active');
                        btn.classList.remove('btn-outline-primary');
                    } else {
                        btn.classList.remove('btn-primary', 'active');
                        btn.classList.add('btn-outline-primary');
                    }
                }
            }
        }

        function ensureTrafficZoomBox(chartElement) {
            let zoomBox = chartElement.querySelector('.traffic-zoom-box');
            if (!zoomBox) {
                zoomBox = document.createElement('div');
                zoomBox.className = 'traffic-zoom-box d-none';
                chartElement.appendChild(zoomBox);
            }
            return zoomBox;
        }

        function bindDragZoomSelection(chartElement) {
            if (!chartElement) return;
            if (getComputedStyle(chartElement).position === 'static') {
                chartElement.style.position = 'relative';
            }

            ensureTrafficZoomBox(chartElement);
            if (chartElement.dataset.zoomBound === '1') return;
            chartElement.dataset.zoomBound = '1';

            const drag = {
                active: false,
                moved: false,
                pointerId: null,
                startX: 0,
                startY: 0,
                currentX: 0,
                gridRect: null,
                chartRect: null
            };

            function clearSelectionVisual() {
                chartElement.classList.remove('is-selecting');
                const zoomBox = chartElement.querySelector('.traffic-zoom-box');
                if (zoomBox) {
                    zoomBox.classList.add('d-none');
                    zoomBox.style.width = '0px';
                }
            }

            chartElement.addEventListener('pointerdown', function (e) {
                if (e.pointerType === 'mouse' && e.button !== 0) return;
                const conf = trafficRanges[currentTrafficRange] || trafficRanges['24h'];
                const activeSlice = getEffectiveSlice(conf);
                if (activeSlice.end <= activeSlice.start) return;

                const gridEl = chartElement.querySelector('.apexcharts-grid');
                if (!gridEl) return;
                const gridRect = gridEl.getBoundingClientRect();
                if (
                    e.clientX < gridRect.left || e.clientX > gridRect.right ||
                    e.clientY < gridRect.top || e.clientY > gridRect.bottom
                ) {
                    return;
                }

                drag.active = true;
                drag.moved = false;
                drag.pointerId = e.pointerId;
                drag.startX = e.clientX;
                drag.startY = e.clientY;
                drag.currentX = e.clientX;
                drag.gridRect = gridRect;
                drag.chartRect = chartElement.getBoundingClientRect();
            });

            chartElement.addEventListener('pointermove', function (e) {
                if (!drag.active || e.pointerId !== drag.pointerId) return;
                const clampedX = Math.max(drag.gridRect.left, Math.min(drag.gridRect.right, e.clientX));

                if (!drag.moved) {
                    const dx = Math.abs(e.clientX - drag.startX);
                    const dy = Math.abs(e.clientY - drag.startY);
                    if (dy >= 6 && dy > dx) {
                        drag.active = false;
                        drag.pointerId = null;
                        return;
                    }
                    if (dx < 6) return;

                    drag.moved = true;
                    if (typeof chartElement.setPointerCapture === 'function') {
                        try {
                            chartElement.setPointerCapture(e.pointerId);
                        } catch (_) {}
                    }
                }

                drag.currentX = clampedX;
                const width = Math.abs(clampedX - drag.startX);
                const zoomBox = ensureTrafficZoomBox(chartElement);

                chartElement.classList.add('is-selecting');
                zoomBox.classList.remove('d-none');
                const left = Math.min(drag.startX, clampedX) - drag.chartRect.left;
                const top = drag.gridRect.top - drag.chartRect.top;
                zoomBox.style.left = left + 'px';
                zoomBox.style.top = top + 'px';
                zoomBox.style.width = width + 'px';
                zoomBox.style.height = drag.gridRect.height + 'px';
            });

            function finishDrag(e, commit) {
                if (!drag.active || e.pointerId !== drag.pointerId) return;
                const { moved, startX, currentX, gridRect } = drag;
                drag.active = false;
                drag.moved = false;
                drag.pointerId = null;

                if (typeof chartElement.releasePointerCapture === 'function') {
                    try {
                        if (chartElement.hasPointerCapture(e.pointerId)) {
                            chartElement.releasePointerCapture(e.pointerId);
                        }
                    } catch (_) {}
                }

                clearSelectionVisual();
                if (!commit || !moved || !gridRect || gridRect.width <= 0) return;

                const minX = Math.max(gridRect.left, Math.min(startX, currentX));
                const maxX = Math.min(gridRect.right, Math.max(startX, currentX));
                if (maxX - minX < 8) return;

                const conf = trafficRanges[currentTrafficRange] || trafficRanges['24h'];
                const activeSlice = getEffectiveSlice(conf);
                const len = activeSlice.end - activeSlice.start + 1;
                if (len <= 1) return;

                const slotWidth = gridRect.width / len;
                const relStart = Math.max(0, Math.min(len - 1, Math.floor((minX - gridRect.left) / slotWidth)));
                const relEnd = Math.max(relStart, Math.min(len - 1, Math.floor((maxX - gridRect.left - 0.001) / slotWidth)));
                const nextStart = activeSlice.start + relStart;
                const nextEnd = activeSlice.start + relEnd;

                if (nextStart === activeSlice.start && nextEnd === activeSlice.end) return;

                currentZoomSlice = { start: nextStart, end: nextEnd };
                switchTrafficRange(currentTrafficRange, true);
            }

            chartElement.addEventListener('pointerup', function (e) {
                finishDrag(e, true);
            });

            chartElement.addEventListener('pointercancel', function (e) {
                finishDrag(e, false);
            });

            chartElement.addEventListener('dblclick', function (e) {
                const gridEl = chartElement.querySelector('.apexcharts-grid');
                if (!gridEl) return;
                const rect = gridEl.getBoundingClientRect();
                if (e.clientX < rect.left || e.clientX > rect.right || e.clientY < rect.top || e.clientY > rect.bottom) {
                    return;
                }
                if (currentZoomSlice !== null) {
                    switchTrafficRange(currentTrafficRange, false);
                }
            });
        }

        function initTrafficChart() {
            const chartElement = document.getElementById('traffic-log');
            if (!chartElement || !window.ApexCharts) return;

            try {
                trafficChart = new ApexCharts(chartElement, getTrafficChartConfig('24h'));
                trafficChart.render();
                bindDragZoomSelection(chartElement);
                updateZoomUiState(trafficRanges['24h']);

                const btn24h = document.getElementById('btn-traffic-24h');
                const btn30d = document.getElementById('btn-traffic-30d');
                const btn12m = document.getElementById('btn-traffic-12m');
                const btnReset = document.getElementById('btn-traffic-reset');

                if (btn24h) {
                    btn24h.addEventListener('click', function () {
                        switchTrafficRange('24h');
                    });
                }
                if (btn30d) {
                    btn30d.addEventListener('click', function () {
                        switchTrafficRange('30d');
                    });
                }
                if (btn12m) {
                    btn12m.addEventListener('click', function () {
                        switchTrafficRange('12m');
                    });
                }
                if (btnReset) {
                    btnReset.addEventListener('click', function () {
                        switchTrafficRange(currentTrafficRange, false);
                    });
                }

                if (typeof MutationObserver === 'function') {
                    const themeObserver = new MutationObserver(function () {
                        switchTrafficRange(currentTrafficRange, true);
                    });
                    themeObserver.observe(document.documentElement, { attributes: true, attributeFilter: ['data-bs-theme'] });
                    if (document.body) {
                        themeObserver.observe(document.body, { attributes: true, attributeFilter: ['data-bs-theme'] });
                    }
                }
            } catch (error) {
                console.error('Failed to initialize traffic chart:', error);
            }
        }

        document.addEventListener("DOMContentLoaded", function () {
            initTrafficChart();
        });
    </script>
    {/if}

    <script>
    window.APP_CONFIG = {
        enableR2Download: {if $config['enable_r2_client_download']}true{else}false{/if},
        universalSubUrl: "{$UniversalSub|escape:'javascript'}",
        onlySuffix: "{$only_suffix|default:''|escape:'javascript'}",
        appName: "{$config['appName']|escape:'javascript'}",
        enableSsSub: {if $public_setting['enable_ss_sub']}true{else}false{/if},
        enableV2Sub: {if $public_setting['enable_v2_sub']}true{else}false{/if},
        enableTrojanSub: {if $public_setting['enable_trojan_sub']}true{else}false{/if}
    };
    
    const platformIcons = {$platformIcons};

    const clientRecommendations = {$clientData};
    
    {literal}
    function detectOS() {
        const ua = navigator.userAgent;
        
        // 1. Check iOS devices first (iPhone, iPod, iPad)
        if (/iPhone|iPad|iPod/i.test(ua)) {
            return "iOS";
        }
        
        // iPadOS 13+ reports as Macintosh but has multi-touch screen
        if ((navigator.platform === 'MacIntel' || /Macintosh/i.test(ua)) && navigator.maxTouchPoints > 1) {
            return "iOS";
        }
        
        // 2. Android
        if (/Android/i.test(ua)) {
            return "Android";
        }
        
        // 3. Windows
        if (/Win/i.test(ua) || /Windows/i.test(ua)) {
            return "Windows";
        }
        
        // 4. macOS (Mac without touch screen)
        if (/Mac/i.test(ua)) {
            return "macOS";
        }
        
        // 5. Linux
        if (/Linux/i.test(ua)) {
            return "Linux";
        }
        
        return "Windows"; // default
    }
    

    const CONFIG = {
        ANIMATION_DURATION: 350,        // Animation duration (ms)
        FEEDBACK_TIMEOUT: 2000,         // Feedback timeout (ms)
        CLIPBOARD_SUCCESS_TEXT: '{/literal}{trans key="common.copied" escape="js"}{literal}',
        CLIPBOARD_ERROR_TEXT: '{/literal}{trans key="common.copy_manual_prompt" escape="js"}{literal}',
        QX_USAGE_TITLE: '{/literal}{trans key="user.client_qx_usage_title" escape="js"}{literal}',
        QX_CONF_TIP: '{/literal}{trans key="user.client_qx_conf_tip" escape="js"}{literal}',
        QRCODE_TITLE: '{/literal}{trans key="user.scan_qrcode" escape="js"}{literal}',
        COPY_SUB_TEXT: '{/literal}{trans key="user.client_copy_sub" escape="js"}{literal}',
        COPY_CONF_TEXT: '{/literal}{trans key="user.client_copy_conf" escape="js"}{literal}',
        BUTTONS: {
            download: { icon: 'ti-download', text: '{/literal}{trans key="user.client_download" escape="js"}{literal}', class: 'btn-primary' },
            downloadAppStore: { icon: 'ti-brand-appstore', text: '{/literal}{trans key="user.client_app_store" escape="js"}{literal}', class: 'btn-primary' },
            copy: { icon: 'ti-copy', text: '{/literal}{trans key="user.client_copy_sub" escape="js"}{literal}', class: 'btn-info copy' },
            copyConf: { icon: 'ti-file-text', text: '{/literal}{trans key="user.client_copy_conf" escape="js"}{literal}', class: 'btn-azure copy' },
            import: { icon: 'ti-link', text: '{/literal}{trans key="user.client_import" escape="js"}{literal}', class: 'btn-success' },
            importRecommended: { icon: 'ti-rocket', text: '{/literal}{trans key="user.client_import" escape="js"}{literal}', class: 'btn-success' }
        }
    };
    
    function safeInit(fn, name) {
        try {
            fn();
        } catch (error) {
            console.error(`${name} failed to initialize:`, error);
        }
    }
    
    function createElement(tag, className, content) {
        const element = document.createElement(tag);
        if (className) element.className = className;
        if (content) element.textContent = content;
        return element;
    }
    
    function createIcon(iconClass) {
        const icon = createElement('i', 'ti ' + iconClass);
        return icon;
    }

    function createQxTipElement() {
        const tipDiv = createElement('div', 'alert alert-info py-2 px-3 mt-2 mb-0 small');
        const flex = createElement('div', 'd-flex align-items-start');
        const icon = createElement('i', 'ti ti-info-circle me-2 mt-1 fs-3');
        const content = createElement('div');
        const title = createElement('strong', '', CONFIG.QX_USAGE_TITLE);
        const br = document.createElement('br');
        const text = document.createTextNode(CONFIG.QX_CONF_TIP);
        
        content.appendChild(title);
        content.appendChild(br);
        content.appendChild(text);
        flex.appendChild(icon);
        flex.appendChild(content);
        tipDiv.appendChild(flex);
        return tipDiv;
    }
    
    function createButton(type, options = {}) {
        const { client, url, baseUrl, importTemplate, subFormat, isRecommended } = options;
        const btnConfig = CONFIG.BUTTONS[type];
        
        let config = { ...btnConfig };
        if (type === 'download' && client?.isAppStore) {
            config = CONFIG.BUTTONS.downloadAppStore;
        } else if (type === 'import' && isRecommended) {
            config = CONFIG.BUTTONS.importRecommended;
        }
        
        const isCopy = type === 'copy' || type === 'copyConf';
        const btn = createElement(isCopy ? 'button' : 'a', 'btn btn-sm flex-fill client-action-btn ' + config.class);
        
        if (isCopy) {
            btn.setAttribute('data-clipboard-text', url);
            if (baseUrl) {
                btn.setAttribute('data-sub-base', baseUrl);
            }
            btn.type = 'button';
        } else {
            btn.href = url;
            if (type === 'import' && importTemplate) {
                btn.setAttribute('data-import-template', importTemplate);
                btn.setAttribute('data-sub-format', subFormat || '');
            }
            if (type === 'download' && client?.isAppStore) {
                btn.target = '_blank';
            }
        }
        
        btn.appendChild(createIcon(config.icon + ' me-1'));
        btn.appendChild(document.createTextNode(config.text));
        
        return btn;
    }
    
    function createActionButtons(client, urls, isRecommended = false) {
        const { downloadUrl, subUrl, subBaseUrl, confUrl, confBaseUrl, importUrl, importTemplate } = urls;
        const container = createElement('div', 'd-flex flex-wrap gap-2 w-100 mt-2');
        
        const buttonConfigs = [
            { type: 'download', url: downloadUrl, needsClient: true },
            { type: 'copy', url: subUrl, baseUrl: subBaseUrl }
        ];

        if (client?.format === 'qx' && confUrl) {
            buttonConfigs.push({ type: 'copyConf', url: confUrl, baseUrl: confBaseUrl });
        }

        buttonConfigs.push({ type: 'import', url: importUrl, importTemplate, subFormat: client?.format || '' });
        
        buttonConfigs.forEach(btnConfig => {
            if (btnConfig.type !== 'copy' && btnConfig.type !== 'copyConf' && !btnConfig.url) {
                return;
            }
            const options = {
                client: btnConfig.needsClient ? client : null,
                url: btnConfig.url,
                baseUrl: btnConfig.baseUrl,
                importTemplate: btnConfig.importTemplate,
                subFormat: btnConfig.subFormat,
                isRecommended
            };
            
            if (btnConfig.type === 'copy' || btnConfig.type === 'copyConf') {
                const group = createElement('div', 'btn-group flex-fill client-action-group');
                const copyBtn = createButton(btnConfig.type, options);
                copyBtn.classList.remove('flex-fill');
                copyBtn.classList.add('w-100');
                
                const qrBtn = createElement('button', 'btn btn-sm px-2 client-action-btn btn-qrcode ' + (btnConfig.type === 'copy' ? 'btn-info' : 'btn-azure'));
                qrBtn.type = 'button';
                qrBtn.setAttribute('data-bs-toggle', 'modal');
                qrBtn.setAttribute('data-bs-target', '#sub-qrcode-modal');
                qrBtn.setAttribute('data-url', btnConfig.url);
                if (btnConfig.baseUrl) {
                    qrBtn.setAttribute('data-sub-base', btnConfig.baseUrl);
                }
                const titleText = (client?.name ? client.name + ' - ' : '') + (btnConfig.type === 'copyConf' ? CONFIG.COPY_CONF_TEXT : CONFIG.COPY_SUB_TEXT);
                qrBtn.setAttribute('data-title', titleText);
                qrBtn.setAttribute('title', CONFIG.QRCODE_TITLE);
                qrBtn.appendChild(createIcon('ti-qrcode'));
                
                group.appendChild(copyBtn);
                group.appendChild(qrBtn);
                container.appendChild(group);
            } else {
                container.appendChild(createButton(btnConfig.type, options));
            }
        });
        
        return container;
    }
    
    function createHeaderElement(client, isRecommended) {
        const headerDiv = createElement('div', 'd-flex align-items-center justify-content-between gap-2 mb-1');
        const titleGroup = createElement('div', 'd-flex align-items-center gap-2 min-w-0');
        const title = createElement(
            isRecommended ? 'h4' : 'h5',
            isRecommended ? 'card-title mb-0 fw-bold' : 'mb-0 fw-bold',
            client.name
        );
        titleGroup.appendChild(title);

        if (client.githubUrl && /^https:\/\/github\.com\//.test(client.githubUrl)) {
            const ghLink = createElement('a', 'text-secondary d-inline-flex align-items-center text-decoration-none');
            ghLink.href = client.githubUrl;
            ghLink.target = '_blank';
            ghLink.rel = 'noopener noreferrer';
            ghLink.title = 'GitHub';
            ghLink.setAttribute('aria-label', client.name + ' GitHub');
            ghLink.appendChild(createIcon('ti-brand-github fs-4'));
            titleGroup.appendChild(ghLink);
        }

        headerDiv.appendChild(titleGroup);
        if (client.format) {
            const badge = createElement('span', 'badge bg-blue-lt text-uppercase flex-shrink-0', client.format);
            headerDiv.appendChild(badge);
        }

        return headerDiv;
    }

    function generateClientHtml(client, isRecommended) {
        const config = window.APP_CONFIG;
        
        let downloadUrl = client.downloadUrl;
        if (!client.isAppStore && downloadUrl.startsWith('/clients/')) {
            downloadUrl = config.enableR2Download ? '/user' + downloadUrl : downloadUrl;
        }
        
        const suffix = config.onlySuffix || '';
        const subBaseUrl = config.universalSubUrl + '/' + client.format;
        const subUrl = subBaseUrl + suffix;
        const confBaseUrl = client.format === 'qx' ? config.universalSubUrl + '/' + client.format + '?type=conf' : null;
        const confUrl = confBaseUrl ? confBaseUrl + (suffix ? '&' + suffix.slice(1) : '') : null;
        const importUrl = client.importUrl;
        const importTemplate = client.importTemplate || '';
        const urls = { downloadUrl, subUrl, subBaseUrl, confUrl, confBaseUrl, importUrl, importTemplate };
        
        const container = createElement('div', 'col-12');
        
        if (isRecommended) {
            const card = createElement('div', 'card shadow-sm');
            const cardBody = createElement('div', 'card-body p-3');
            
            const headerDiv = createHeaderElement(client, true);
            const desc = createElement('p', 'text-secondary small mb-2', client.description);
            const buttons = createActionButtons(client, urls, true);
            
            cardBody.appendChild(headerDiv);
            cardBody.appendChild(desc);
            cardBody.appendChild(buttons);

            if (client.format === 'qx') {
                cardBody.appendChild(createQxTipElement());
            }

            card.appendChild(cardBody);
            container.appendChild(card);
        } else {
            const item = createElement('div', 'client-item p-3 border rounded mb-2');
            
            const headerDiv = createHeaderElement(client, false);
            const desc = createElement('p', 'text-secondary small mb-2', client.description);
            const buttons = createActionButtons(client, urls, false);
            
            item.appendChild(headerDiv);
            item.appendChild(desc);
            item.appendChild(buttons);

            if (client.format === 'qx') {
                item.appendChild(createQxTipElement());
            }

            container.appendChild(item);
        }
        
        return container.outerHTML;
    }
    
    function initClientSelector() {
        const os = detectOS();
        document.getElementById('detected-os').textContent = os;
        
        const recommendations = clientRecommendations[os] || clientRecommendations["Windows"];
        const recommendedContainer = document.getElementById('recommended-clients');
        
        if (recommendedContainer) {
            recommendations.forEach(function(client) {
                const clientHtml = generateClientHtml(client, true);
            recommendedContainer.insertAdjacentHTML('beforeend', clientHtml);
            });
        }
        
        const accordionContainer = document.getElementById('platform-accordion');
        
        if (accordionContainer) {
            Object.keys(clientRecommendations).forEach(function(platform) {
                const clients = clientRecommendations[platform];
                const platformId = 'platform-' + platform.toLowerCase();
                const icon = platformIcons[platform] || CONFIG.BUTTONS.download.icon.replace('ti-', 'ti-device-');
                
                const accordionHtml = `
                    <div class="accordion-item">
                        <h2 class="accordion-header">
                            <button class="accordion-button collapsed" type="button" 
                                    data-bs-toggle="collapse" data-bs-target="#${platformId}">
                                <i class="ti ${icon} me-2"></i> ${platform}
                            </button>
                        </h2>
                        <div id="${platformId}" class="accordion-collapse collapse" 
                             data-bs-parent="#platform-accordion">
                            <div class="accordion-body">
                                <div class="row g-3">
                                    ${clients.map(client => generateClientHtml(client, false)).join('')}
                                </div>
                            </div>
                        </div>
                    </div>`;
                    
                accordionContainer.insertAdjacentHTML('beforeend', accordionHtml.trim());
            });
        }
    }
    
    function initClipboard() {
        if (typeof ClipboardJS === 'undefined') {
            console.warn('ClipboardJS not loaded');
            return;
        }
        
        const clipboard = new ClipboardJS('.copy');
        
        clipboard.on('success', function(e) {
            e.clearSelection();
            const originalText = e.trigger.innerHTML;
            const checkIcon = createIcon('ti-check');
            e.trigger.innerHTML = '';
            e.trigger.appendChild(checkIcon);
            e.trigger.appendChild(document.createTextNode(' ' + CONFIG.CLIPBOARD_SUCCESS_TEXT));
            setTimeout(function() {
                e.trigger.innerHTML = originalText;
            }, CONFIG.FEEDBACK_TIMEOUT);
        });
        
        clipboard.on('error', function(e) {
            console.error('Copy failed:', e.action);
            alert(CONFIG.CLIPBOARD_ERROR_TEXT);
        });
    }
    
    function initCollapseAnimations() {
        const allPlatforms = document.getElementById('all-platforms');
        const recommendedSection = document.querySelector('.recommended-section');
        
        if (!allPlatforms || !recommendedSection) return;
        
        recommendedSection.classList.add('collapsible-section');
        
        allPlatforms.addEventListener('show.bs.collapse', function (e) {
            if (e.target !== allPlatforms) return;
            recommendedSection.classList.add('collapsing');
        });
        
        allPlatforms.addEventListener('hide.bs.collapse', function (e) {
            if (e.target !== allPlatforms) return;
            recommendedSection.classList.remove('collapsing');
            setTimeout(function() {
                recommendedSection.classList.add('expanded');
            }, CONFIG.ANIMATION_DURATION);
        });
    }
    
    function initQrCodeFeature() {
        const modalEl = document.getElementById('sub-qrcode-modal');
        if (!modalEl) return;
        
        function renderQrCode(url, title) {
            if (!url) return;
            
            const titleEl = document.getElementById('sub-qrcode-title');
            if (titleEl) {
                titleEl.textContent = title || CONFIG.QRCODE_TITLE;
            }
            
            const urlInput = document.getElementById('sub-qrcode-url');
            if (urlInput) {
                urlInput.value = url;
            }
            
            const copyBtn = document.getElementById('sub-qrcode-copy');
            if (copyBtn) {
                copyBtn.setAttribute('data-clipboard-text', url);
            }
            
            const qrContainer = document.getElementById('sub-qrcode');
            if (qrContainer) {
                qrContainer.innerHTML = '';
                if (typeof QRCode !== 'undefined') {
                    new QRCode(qrContainer, {
                        text: url,
                        width: 220,
                        height: 220,
                        correctLevel: QRCode.CorrectLevel.M
                    });
                }
            }
        }
        
        modalEl.addEventListener('show.bs.modal', function(event) {
            const button = event.relatedTarget;
            if (button) {
                const url = button.getAttribute('data-url');
                const title = button.getAttribute('data-title');
                renderQrCode(url, title);
            }
        });
        
        document.addEventListener('click', function(e) {
            const qrBtn = e.target.closest('.btn-qrcode');
            if (!qrBtn) return;
            
            const url = qrBtn.getAttribute('data-url');
            const title = qrBtn.getAttribute('data-title');
            renderQrCode(url, title);
            
            setTimeout(function() {
                if (!modalEl.classList.contains('show')) {
                    const ModalClass = window.bootstrap?.Modal || window.tabler?.Modal || (window.tabler?.bootstrap && window.tabler.bootstrap.Modal);
                    if (ModalClass) {
                        const modal = ModalClass.getOrCreateInstance ? ModalClass.getOrCreateInstance(modalEl) : new ModalClass(modalEl);
                        modal.show();
                    }
                }
            }, 50);
        });
    }

    document.addEventListener('DOMContentLoaded', function() {
        safeInit(initClientSelector, 'Client selector');
        safeInit(initClipboard, 'Clipboard feature');
        safeInit(initCollapseAnimations, 'Collapse animation');
        safeInit(initQrCodeFeature, 'QR code feature');
    });
    {/literal}
    </script>

    <div class="modal modal-blur fade" id="sub-qrcode-modal" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog modal-sm modal-dialog-centered" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="sub-qrcode-title">{trans key='user.scan_qrcode'}</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body text-center py-3">
                    <div class="d-flex justify-content-center mb-3">
                        <div class="p-3 bg-white rounded shadow-sm d-inline-block">
                            <div id="sub-qrcode"></div>
                        </div>
                    </div>
                    <p class="text-secondary small mb-3">{trans key='user.scan_sub_qrcode_desc'}</p>
                    <div class="input-group input-group-sm">
                        <input type="text" class="form-control" id="sub-qrcode-url" dir="ltr" readonly>
                        <button class="btn btn-primary copy" id="sub-qrcode-copy" type="button" data-clipboard-text="" title="{trans key='common.copy'}">
                            <i class="ti ti-copy"></i>
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    {if ! empty($popup_anns)}
    <div class="modal modal-blur fade ann-popup-modal" id="latest-announcement-modal" tabindex="-1" role="dialog" aria-modal="true" aria-labelledby="ann-popup-modal-title" aria-hidden="true" data-ann-key="{$popup_ann_key|escape}" data-user-id="{$user->id}">
        <div class="modal-dialog modal-lg modal-dialog-centered modal-dialog-scrollable" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title d-flex align-items-center gap-2 mb-0" id="ann-popup-modal-title">
                        <i class="ti ti-bell-ringing text-green icon"></i>
                        <span>{trans key='user.ann_popup_title'}</span>
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="{trans key='common.close'}"></button>
                </div>
                <div class="modal-body">
                    <div class="ann-popup-list">
                        {foreach $popup_anns as $idx => $item}
                        <div class="ann-popup-item{if $idx === 0} is-open{/if}">
                            <button type="button" class="ann-popup-toggle" aria-expanded="{if $idx === 0}true{else}false{/if}" aria-controls="ann-popup-panel-{$item.id}">
                                <span class="ann-popup-heading">{$item.title|escape}</span>
                                <span class="ann-popup-meta">
                                    <span class="ann-popup-rel" data-ts="{$item.timestamp}"></span>
                                    <span class="ann-popup-date">{$item.date_short|escape}</span>
                                    {if $idx === 0}
                                    <span class="ann-popup-badge">{trans key='user.ann_popup_latest_badge'}</span>
                                    {/if}
                                    <i class="ti ti-chevron-down ann-popup-chevron" aria-hidden="true"></i>
                                </span>
                            </button>
                            <div class="ann-popup-panel" id="ann-popup-panel-{$item.id}" aria-hidden="{if $idx === 0}false{else}true{/if}">
                                <div class="ann-popup-panel-inner">
                                    <div class="ann-popup-body-wrap">
                                        <div class="ann-popup-content">{$item.content}</div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        {/foreach}
                    </div>
                </div>
                <div class="modal-footer">
                    <a href="/user/announcement" class="btn btn-link text-secondary me-auto px-1 ann-popup-view-all">
                        <i class="ti ti-speakerphone icon me-1"></i>{trans key='user.ann_popup_view_all'}
                    </a>
                    <button type="button" class="btn btn-outline-secondary" id="ann-popup-hide-today">
                        {trans key='user.ann_popup_hide_today'}
                    </button>
                    <button type="button" class="btn btn-primary" data-bs-dismiss="modal">
                        {trans key='common.close'}
                    </button>
                </div>
            </div>
        </div>
    </div>

    <script>
    {literal}
    (function() {
        const modalEl = document.getElementById('latest-announcement-modal');
        if (!modalEl) return;

        const annKey = modalEl.getAttribute('data-ann-key') || '';
        const userId = modalEl.getAttribute('data-user-id') || '0';
        const hideDateKey = 'ann_popup_hide_date_' + userId;
        const closedKey = 'ann_popup_closed_' + userId;

        function getTodayStr() {
            const d = new Date();
            const y = d.getFullYear();
            const m = String(d.getMonth() + 1).padStart(2, '0');
            const day = String(d.getDate()).padStart(2, '0');
            return `${y}-${m}-${day}`;
        }

        function safeGetStorage(store, key) {
            try {
                return store ? store.getItem(key) : null;
            } catch (e) {
                return null;
            }
        }

        function safeSetStorage(store, key, val) {
            try {
                if (store) store.setItem(key, val);
            } catch (e) {}
        }

        function formatRelativeTime(unixSec) {
            const ts = Number(unixSec || 0);
            if (!ts || typeof Intl === 'undefined' || typeof Intl.RelativeTimeFormat !== 'function') {
                return '';
            }
            const diffSec = Math.round(ts - Date.now() / 1000);
            const absSec = Math.abs(diffSec);
            const lang = (document.documentElement.lang || 'zh-CN').replace('_', '-');
            let rtf;
            try {
                rtf = new Intl.RelativeTimeFormat(lang, { numeric: 'auto' });
            } catch (e) {
                rtf = new Intl.RelativeTimeFormat('en', { numeric: 'auto' });
            }
            if (absSec < 60) return rtf.format(diffSec, 'second');
            const diffMin = Math.round(diffSec / 60);
            if (Math.abs(diffMin) < 60) return rtf.format(diffMin, 'minute');
            const diffHour = Math.round(diffSec / 3600);
            if (Math.abs(diffHour) < 24) return rtf.format(diffHour, 'hour');
            const diffDay = Math.round(diffSec / 86400);
            if (Math.abs(diffDay) < 7) return rtf.format(diffDay, 'day');
            const diffWeek = Math.round(diffDay / 7);
            if (Math.abs(diffWeek) < 5) return rtf.format(diffWeek, 'week');
            const diffMonth = Math.round(diffDay / 30);
            if (Math.abs(diffMonth) < 12) return rtf.format(diffMonth, 'month');
            return rtf.format(Math.round(diffDay / 365), 'year');
        }

        modalEl.querySelectorAll('.ann-popup-rel').forEach(function(el) {
            const rel = formatRelativeTime(el.getAttribute('data-ts'));
            if (rel) {
                el.textContent = rel;
            } else {
                el.style.display = 'none';
            }
        });

        modalEl.querySelectorAll('.ann-popup-toggle').forEach(function(btn) {
            btn.addEventListener('click', function() {
                const item = btn.closest('.ann-popup-item');
                const panel = item ? item.querySelector('.ann-popup-panel') : null;
                if (!item || !panel) return;
                const willOpen = !item.classList.contains('is-open');
                item.classList.toggle('is-open', willOpen);
                btn.setAttribute('aria-expanded', willOpen ? 'true' : 'false');
                panel.setAttribute('aria-hidden', willOpen ? 'false' : 'true');
            });
        });

        function getModalInstance() {
            const ModalClass = window.bootstrap?.Modal || window.tabler?.Modal || (window.tabler?.bootstrap && window.tabler.bootstrap.Modal);
            if (!ModalClass) return null;
            return ModalClass.getOrCreateInstance ? ModalClass.getOrCreateInstance(modalEl) : new ModalClass(modalEl);
        }

        modalEl.addEventListener('hide.bs.modal', function() {
            if (annKey) {
                safeSetStorage(window.sessionStorage, closedKey, annKey);
            }
        });

        const hideTodayBtn = document.getElementById('ann-popup-hide-today');
        if (hideTodayBtn) {
            hideTodayBtn.addEventListener('click', function() {
                safeSetStorage(window.localStorage, hideDateKey, getTodayStr());
                if (annKey) {
                    safeSetStorage(window.sessionStorage, closedKey, annKey);
                }
                const instance = getModalInstance();
                if (instance) instance.hide();
            });
        }

        function maybeShowPopup() {
            if (!annKey) return;
            if (safeGetStorage(window.localStorage, hideDateKey) === getTodayStr()) return;
            if (safeGetStorage(window.sessionStorage, closedKey) === annKey) return;
            const instance = getModalInstance();
            if (instance) instance.show();
        }

        if (document.readyState === 'complete') {
            maybeShowPopup();
        } else {
            window.addEventListener('load', maybeShowPopup);
        }
    })();
    {/literal}
    </script>
    {/if}

    {include file='user/footer.tpl'}
