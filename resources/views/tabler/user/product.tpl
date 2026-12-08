{include file='user/header.tpl'}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none text-white">
            <div class="row align-items-center">
                <div class="col">
                    <h2 class="page-title">
                        <span class="home-title">{trans key='user.product_title'}</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">{trans key='user.product_subtitle'}</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            <div class="row row-cards">
                <div class="col-12">
                    <div class="card">
                        <ul class="nav nav-tabs nav-fill" data-bs-toggle="tabs">
                            <li class="nav-item">
                                <a href="#tabp" class="nav-link active" data-bs-toggle="tab">
                                    <i class="ti ti-rotate-360 icon"></i>
                                    &nbsp;{trans key='user.tab_time_bandwidth'}
                                </a>
                            </li>
                            <li class="nav-item">
                                <a href="#bandwidth" class="nav-link" data-bs-toggle="tab">
                                    <i class="ti ti-arrows-down-up icon"></i>
                                    &nbsp;{trans key='user.tab_bandwidth'}
                                </a>
                            </li>
                            <li class="nav-item">
                                <a href="#time" class="nav-link" data-bs-toggle="tab">
                                    <i class="ti ti-clock icon"></i>
                                    &nbsp;{trans key='user.tab_time'}
                                </a>
                            </li>
                            {if $traffic_exchange_enabled}
                                <li class="nav-item">
                                    <a href="#traffic-exchange" class="nav-link" data-bs-toggle="tab">
                                        <i class="ti ti-arrows-exchange icon"></i>
                                        &nbsp;{trans key='user.tab_traffic_exchange'}
                                    </a>
                                </li>
                            {/if}
                        </ul>
                        <div class="card-body">
                            <div class="tab-content">
                                <div class="tab-pane active show" id="tabp">
                                    <ul>
                                        <li>{trans key='user.order_activation_notice'}</li>
                                        <li>{trans key='user.single_package_notice'}</li>
                                    </ul>
                                    {if $has_active_tabp && $active_tabp_summary}
                                        <div class="alert alert-info mb-3" role="alert">
                                            <div class="d-flex flex-wrap align-items-center justify-content-between gap-2">
                                                <div>
                                                    <div class="fw-bold">
                                                        {trans key='user.current_active_package'}: {$active_tabp_summary->product_name|escape}
                                                    </div>
                                                    <div class="text-secondary small mt-1">
                                                        {trans key='user.expire_time'}: {$active_tabp_summary->expire_date}
                                                        ({trans key='user.duration_days' days=$active_tabp_summary->remaining_days})
                                                        · {trans key='user.available_traffic'}: {$active_tabp_summary->remaining_traffic_gb} GB
                                                    </div>
                                                </div>
                                                {if $active_tabp_summary->can_renew_direct}
                                                    <a href="/user/order/create?product_id={$active_tabp_summary->product_id}&mode=renew"
                                                       class="btn btn-primary btn-sm">
                                                        <i class="ti ti-refresh icon me-1"></i>
                                                        {trans key='user.renew_current_package'}
                                                    </a>
                                                {/if}
                                            </div>
                                        </div>
                                    {/if}
                                    <div class="row row-cards">
                                        {foreach $tabp_groups as $group}
                                            {assign var="initialSku" value=$group->skus[$group->default_index]}
                                            <div class="col-xl-4 col-md-6 col-12 my-2">
                                                <div class="card card-md h-100 {if $group->is_current}border-primary{/if}"
                                                     data-plan-card
                                                     data-skus="{$group->skus_json|escape:'html'}">
                                                    <div class="card-body d-flex flex-column text-center">
                                                        <div class="d-flex align-items-center justify-content-between mb-2">
                                                            <span class="badge bg-azure-lt">Lv. {$initialSku.class}</span>
                                                            <div class="d-flex gap-1">
                                                                {if $group->is_current}
                                                                    <span class="badge bg-green-lt">{trans key='user.current_plan_badge'}</span>
                                                                {/if}
                                                                <span class="badge bg-orange-lt {if $initialSku.discount_percent <= 0}d-none{/if}" data-plan-discount>
                                                                    {trans key='user.save_percent' percent=$initialSku.discount_percent}
                                                                </span>
                                                            </div>
                                                        </div>
                                                        <div class="h3 fw-bold mb-1">{$group->name|escape}</div>
                                                        <div class="text-secondary small mb-3" data-plan-sku-name>{$initialSku.name|escape}</div>

                                                        <div class="btn-group flex-wrap justify-content-center mb-3" role="group">
                                                            {foreach $group->skus as $idx => $sku}
                                                                <button type="button"
                                                                        class="btn btn-sm {if $idx === $group->default_index}btn-primary{else}btn-azure{/if}"
                                                                        data-cycle-btn
                                                                        data-sku-index="{$idx}">
                                                                    {$sku.pill_label|escape}
                                                                </button>
                                                            {/foreach}
                                                        </div>

                                                        <div class="my-2">
                                                            <div class="display-6 fw-bold" data-plan-price>
                                                                {if $initialSku.action_mode === 'upgrade'}
                                                                    ¥{$initialSku.upgrade_price}
                                                                    <span class="fs-4 text-secondary text-decoration-line-through ms-1">¥{$initialSku.price}</span>
                                                                {else}
                                                                    ¥{$initialSku.price}
                                                                {/if}
                                                            </div>
                                                            <div class="text-secondary small mt-1" data-plan-subprice>
                                                                {if $initialSku.days > 31}
                                                                    {trans key='user.approx_monthly_price' price=$initialSku.monthly_price}
                                                                {/if}
                                                            </div>
                                                        </div>

                                                        <div class="list-group list-group-flush my-3">
                                                            <div class="list-group-item">
                                                                <div class="d-flex justify-content-between">
                                                                    <span class="text-secondary">{trans key='user.level'}</span>
                                                                    <span class="fw-medium" data-plan-class>Lv. {$initialSku.class}</span>
                                                                </div>
                                                            </div>
                                                            <div class="list-group-item">
                                                                <div class="d-flex justify-content-between">
                                                                    <span class="text-secondary">{trans key='user.class_duration'}</span>
                                                                    <span class="fw-medium" data-plan-days>{trans key='user.duration_days' days=$initialSku.days}</span>
                                                                </div>
                                                            </div>
                                                            <div class="list-group-item">
                                                                <div class="d-flex justify-content-between">
                                                                    <span class="text-secondary">{trans key='user.available_traffic'}</span>
                                                                    <span class="fw-medium" data-plan-bandwidth>{$initialSku.bandwidth} GB</span>
                                                                </div>
                                                            </div>
                                                            <div class="list-group-item">
                                                                <div class="d-flex justify-content-between">
                                                                    <span class="text-secondary">{trans key='user.speed_limit'}</span>
                                                                    <span class="fw-medium" data-plan-speed>
                                                                        {if $initialSku.speed_limit === '0'}{trans key='user.unlimited'}{else}{$initialSku.speed_limit} Mbps{/if}
                                                                    </span>
                                                                </div>
                                                            </div>
                                                            <div class="list-group-item">
                                                                <div class="d-flex justify-content-between">
                                                                    <span class="text-secondary">{trans key='user.ip_limit'}</span>
                                                                    <span class="fw-medium" data-plan-ip>
                                                                        {if $initialSku.ip_limit === '0'}{trans key='user.unlimited'}{else}{$initialSku.ip_limit}{/if}
                                                                    </span>
                                                                </div>
                                                            </div>
                                                        </div>

                                                        <div class="mt-auto" data-plan-actions></div>
                                                    </div>
                                                </div>
                                            </div>
                                        {/foreach}
                                    </div>
                                </div>
                                <div class="tab-pane show" id="bandwidth">
                                    <ul>
                                        <li>{trans key='user.order_activation_notice'}</li>
                                        <li>{trans key='user.bandwidth_package_notice'}</li>
                                        <li>{trans key='user.unused_traffic_reset_notice'}</li>
                                    </ul>
                                    <div class="row">
                                        {foreach $bandwidths as $bandwidth}
                                            <div class="col-md-3 col-sm-12 my-3">
                                                <div class="card card-md">
                                                    <div class="card-body text-center">
                                                        <div id="product-{$bandwidth->id}-name"
                                                             class="text-uppercase text-secondary font-weight-medium">
                                                            {$bandwidth->name}</div>
                                                        <div id="product-{$bandwidth->id}-price"
                                                             class="display-6 my-3">
                                                            <p class="fw-bold">{$bandwidth->price}</p>
                                                            <i class="ti ti-currency-yuan"></i>
                                                        </div>
                                                        <div class="list-group list-group-flush">
                                                            <div class="list-group-item">
                                                                <div class="row align-items-center">
                                                                    <div class="col text-truncate">
                                                                        <div class="text-reset d-block">{$bandwidth->content->bandwidth}
                                                                            GB
                                                                        </div>
                                                                        <div class="d-block text-secondary text-truncate mt-n1">
                                                                            {trans key='user.available_traffic'}
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                        <div class="row g-2">
                                                            {if $bandwidth->stock === -1 || $bandwidth->stock > 0}
                                                                <div class="col">
                                                                    <a href="/user/order/create?product_id={$bandwidth->id}"
                                                                       class="btn btn-primary w-100 my-3">{trans key='user.buy'}</a>
                                                                </div>
                                                            {else}
                                                                <div class="col">
                                                                    <a href="" class="btn btn-primary w-100 my-3"
                                                                       disabled>{trans key='user.out_of_stock'}</a>
                                                                </div>
                                                            {/if}
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        {/foreach}
                                    </div>
                                </div>
                                <div class="tab-pane show" id="time">
                                    <div class="row">
                                        {foreach $times as $time}
                                            <div class="col-md-3 col-sm-12 my-3">
                                                <div class="card card-md">
                                                    <div class="card-body text-center">
                                                        <div id="product-{$time->id}-name"
                                                             class="text-uppercase text-secondary font-weight-medium">
                                                            {$time->name}
                                                        </div>
                                                        <div id="product-{$time->id}-price"
                                                             class="display-6 my-3"><p
                                                                    class="fw-bold">{$time->price}</p>
                                                            <i class="ti ti-currency-yuan"></i>
                                                        </div>
                                                        <div class="list-group list-group-flush">
                                                            <div class="list-group-item">
                                                                <div class="row align-items-center">
                                                                    <div class="col text-truncate">
                                                                        <div class="text-reset d-block">
                                                                            Lv. {$time->content->class}</div>
                                                                        <div class="d-block text-secondary text-truncate mt-n1">
                                                                            {trans key='user.level'}
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                            <div class="list-group-item">
                                                                <div class="row align-items-center">
                                                                    <div class="col text-truncate">
                                                                        <div class="text-reset d-block">{trans key='user.duration_days' days=$time->content->class_time}</div>
                                                                        <div class="d-block text-secondary text-truncate mt-n1">
                                                                            {trans key='user.class_duration'}
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                            <div class="list-group-item">
                                                                <div class="row align-items-center">
                                                                    <div class="col text-truncate">
                                                                        {if $time->content->speed_limit === '0'}
                                                                            <div class="text-reset d-block">{trans key='user.unlimited'}</div>
                                                                        {else}
                                                                            <div class="text-reset d-block">{$time->content->speed_limit}
                                                                                Mbps
                                                                            </div>
                                                                        {/if}
                                                                        <div class="d-block text-secondary text-truncate mt-n1">
                                                                            {trans key='user.speed_limit'}
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                            <div class="list-group-item">
                                                                <div class="row align-items-center">
                                                                    <div class="col text-truncate">
                                                                        {if $time->content->ip_limit === '0'}
                                                                            <div class="text-reset d-block">{trans key='user.unlimited'}</div>
                                                                        {else}
                                                                            <div class="text-reset d-block">{$time->content->ip_limit}</div>
                                                                        {/if}
                                                                        <div class="d-block text-secondary text-truncate mt-n1">
                                                                            {trans key='user.ip_limit'}
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                        <div class="row g-2">
                                                            {if $time->stock === -1 || $time->stock > 0}
                                                                <div class="col">
                                                                    <a href="/user/order/create?product_id={$time->id}"
                                                                       class="btn btn-primary w-100 my-3">{trans key='user.buy'}</a>
                                                                </div>
                                                            {else}
                                                                <div class="col">
                                                                    <a href="" class="btn btn-primary w-100 my-3"
                                                                       disabled>{trans key='user.out_of_stock'}</a>
                                                                </div>
                                                            {/if}
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        {/foreach}
                                    </div>
                                </div>
                                {if $traffic_exchange_enabled}
                                    <div class="tab-pane" id="traffic-exchange"
                                         data-exchange-root
                                         data-rates="{$traffic_exchange_rates_json|escape:'html'}"
                                         data-min-days="{$traffic_exchange_min_days}"
                                         data-max-days="{$traffic_exchange_max_days}"
                                         data-unused-gb="{$traffic_exchange_unused_gb}"
                                         data-min-remain-gb="{$traffic_exchange_min_remain_gb}"
                                         data-eligible="{if $traffic_exchange_eligible}1{else}0{/if}">
                                        <div class="row g-3 mb-3">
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

                                        <div class="row g-3">
                                            <div class="col-lg-7">
                                                <div class="card">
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
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        (function () {
            const I18N = {
                unlimited: '{trans key="user.unlimited" escape="js"}',
                durationDays: '{trans key="user.duration_days" days="__DAYS__" escape="js"}',
                savePercent: '{trans key="user.save_percent" percent="__PERCENT__" escape="js"}',
                approxMonthly: '{trans key="user.approx_monthly_price" price="__PRICE__" escape="js"}',
                buy: '{trans key="user.buy" escape="js"}',
                outOfStock: '{trans key="user.out_of_stock" escape="js"}',
                upgradePackage: '{trans key="user.upgrade_package" escape="js"}',
                upgradeCreditPrefix: '{trans key="user.upgrade_credit_prefix" escape="js"}',
                buyQueuedAfterExpire: '{trans key="user.buy_queued_after_expire" escape="js"}',
                renewCurrentPackage: '{trans key="user.renew_current_package" escape="js"}',
                switchCycleQueued: '{trans key="user.switch_cycle_queued" escape="js"}',
                downgradeQueued: '{trans key="user.downgrade_queued" escape="js"}',
                queuedHint: '{trans key="user.queued_activation_hint" escape="js"}',
                upgradeImmediateHint: '{trans key="user.upgrade_immediate_hint" escape="js"}'
            };

            function renderActions(container, sku) {
                if (sku.stock === 0) {
                    container.innerHTML = '<button type="button" class="btn btn-primary w-100" disabled>' + I18N.outOfStock + '</button>';
                    return;
                }

                let html = '';
                if (sku.action_mode === 'upgrade') {
                    html += '<a href="/user/order/create?product_id=' + sku.id + '&upgrade=1" class="btn btn-warning w-100 mb-2">' +
                        I18N.upgradePackage + ' (' + I18N.upgradeCreditPrefix + '¥' + sku.upgrade_credit + ')' +
                        '</a>';
                    html += '<a href="/user/order/create?product_id=' + sku.id + '" class="btn btn-azure btn-sm w-100">' +
                        I18N.buyQueuedAfterExpire +
                        '</a>';
                    html += '<div class="text-secondary small mt-2">' + I18N.upgradeImmediateHint + '</div>';
                } else if (sku.action_mode === 'renew') {
                    html += '<a href="/user/order/create?product_id=' + sku.id + '&mode=renew" class="btn btn-primary w-100">' +
                        I18N.renewCurrentPackage +
                        '</a>';
                    html += '<div class="text-secondary small mt-2">' + I18N.queuedHint + '</div>';
                } else if (sku.action_mode === 'cycle_switch') {
                    if (sku.can_upgrade) {
                        html += '<a href="/user/order/create?product_id=' + sku.id + '&upgrade=1" class="btn btn-warning w-100 mb-2">' +
                            I18N.upgradePackage + ' (' + I18N.upgradeCreditPrefix + '¥' + sku.upgrade_credit + ')' +
                            '</a>';
                        html += '<a href="/user/order/create?product_id=' + sku.id + '&mode=cycle_switch" class="btn btn-azure btn-sm w-100">' +
                            I18N.switchCycleQueued +
                            '</a>';
                    } else {
                        html += '<a href="/user/order/create?product_id=' + sku.id + '&mode=cycle_switch" class="btn btn-primary w-100">' +
                            I18N.switchCycleQueued +
                            '</a>';
                        html += '<div class="text-secondary small mt-2">' + I18N.queuedHint + '</div>';
                    }
                } else if (sku.action_mode === 'queued') {
                    html += '<a href="/user/order/create?product_id=' + sku.id + '" class="btn btn-azure w-100">' +
                        I18N.buyQueuedAfterExpire +
                        '</a>';
                    html += '<div class="text-secondary small mt-2">' + I18N.queuedHint + '</div>';
                } else if (sku.action_mode === 'downgrade') {
                    html += '<a href="/user/order/create?product_id=' + sku.id + '&mode=downgrade" class="btn btn-azure w-100">' +
                        I18N.downgradeQueued +
                        '</a>';
                    html += '<div class="text-secondary small mt-2">' + I18N.queuedHint + '</div>';
                } else {
                    html += '<a href="/user/order/create?product_id=' + sku.id + '" class="btn btn-primary w-100">' +
                        I18N.buy +
                        '</a>';
                }
                container.innerHTML = html;
            }

            function selectPlanSku(card, skuIndex) {
                const skus = JSON.parse(card.getAttribute('data-skus') || '[]');
                const sku = skus[skuIndex];
                if (!sku) return;

                card.querySelectorAll('[data-cycle-btn]').forEach(function (btn) {
                    const idx = Number(btn.getAttribute('data-sku-index'));
                    if (idx === skuIndex) {
                        btn.classList.remove('btn-azure');
                        btn.classList.add('btn-primary');
                    } else {
                        btn.classList.remove('btn-primary');
                        btn.classList.add('btn-azure');
                    }
                });

                const skuNameEl = card.querySelector('[data-plan-sku-name]');
                if (skuNameEl) skuNameEl.textContent = sku.name;

                const priceEl = card.querySelector('[data-plan-price]');
                if (priceEl) {
                    if (sku.action_mode === 'upgrade') {
                        priceEl.innerHTML = '¥' + sku.upgrade_price +
                            ' <span class="fs-4 text-secondary text-decoration-line-through ms-1">¥' + sku.price + '</span>';
                    } else {
                        priceEl.textContent = '¥' + sku.price;
                    }
                }

                const subPriceEl = card.querySelector('[data-plan-subprice]');
                if (subPriceEl) {
                    subPriceEl.textContent = sku.days > 31
                        ? I18N.approxMonthly.replace('__PRICE__', String(sku.monthly_price))
                        : '';
                }

                const discountEl = card.querySelector('[data-plan-discount]');
                if (discountEl) {
                    if (sku.discount_percent > 0) {
                        discountEl.textContent = I18N.savePercent.replace('__PERCENT__', String(sku.discount_percent));
                        discountEl.classList.remove('d-none');
                    } else {
                        discountEl.classList.add('d-none');
                    }
                }

                const classEl = card.querySelector('[data-plan-class]');
                if (classEl) classEl.textContent = 'Lv. ' + sku.class;

                const daysEl = card.querySelector('[data-plan-days]');
                if (daysEl) daysEl.textContent = I18N.durationDays.replace('__DAYS__', String(sku.days));

                const bwEl = card.querySelector('[data-plan-bandwidth]');
                if (bwEl) bwEl.textContent = sku.bandwidth + ' GB';

                const speedEl = card.querySelector('[data-plan-speed]');
                if (speedEl) {
                    speedEl.textContent = sku.speed_limit === '0' ? I18N.unlimited : (sku.speed_limit + ' Mbps');
                }

                const ipEl = card.querySelector('[data-plan-ip]');
                if (ipEl) {
                    ipEl.textContent = sku.ip_limit === '0' ? I18N.unlimited : String(sku.ip_limit);
                }

                const actionsEl = card.querySelector('[data-plan-actions]');
                if (actionsEl) {
                    renderActions(actionsEl, sku);
                }
            }

            document.querySelectorAll('[data-plan-card]').forEach(function (card) {
                const buttons = card.querySelectorAll('[data-cycle-btn]');
                let initialIdx = 0;
                buttons.forEach(function (btn) {
                    if (btn.classList.contains('btn-primary')) {
                        initialIdx = Number(btn.getAttribute('data-sku-index')) || 0;
                    }
                    btn.addEventListener('click', function () {
                        selectPlanSku(card, Number(btn.getAttribute('data-sku-index')) || 0);
                    });
                });
                selectPlanSku(card, initialIdx);
            });

            const exchangeRoot = document.querySelector('[data-exchange-root]');
            if (exchangeRoot) {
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

                    fetch('/user/product/traffic_exchange', {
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
                                        window.location.hash = '#traffic-exchange';
                                        window.location.reload();
                                    }, { once: true });
                                }
                                if (window.successDialog) {
                                    window.successDialog.show();
                                } else {
                                    window.location.hash = '#traffic-exchange';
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

                if (window.location.hash === '#traffic-exchange') {
                    window.addEventListener('load', function () {
                        const tabTrigger = document.querySelector('a[href="#traffic-exchange"][data-bs-toggle="tab"]');
                        if (tabTrigger) tabTrigger.click();
                    });
                }

                updateExchangePreview();
            }
        })();
    </script>

    {if $traffic_exchange_enabled}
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
