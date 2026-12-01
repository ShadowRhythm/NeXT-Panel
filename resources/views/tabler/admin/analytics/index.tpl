{include file='admin/header.tpl'}

{literal}
<style>
    .analytics-kpi-grid {
        display: flex;
        align-items: center;
        flex-wrap: wrap;
        gap: 0.75rem 1.5rem;
    }

    .badge-wrap {
        white-space: normal !important;
        word-break: break-word;
        text-align: left;
        line-height: 1.45;
        max-width: 100%;
    }

    #analytics-tabs .nav-link {
        white-space: nowrap;
    }

    .tab-content .card {
        overflow: hidden;
    }

    .tab-content .apexcharts-canvas,
    .tab-content .apexcharts-canvas:focus,
    .tab-content .apexcharts-canvas *:focus,
    .tab-content .apexcharts-svg,
    .tab-content .apexcharts-svg:focus {
        outline: none !important;
        box-shadow: none !important;
        user-select: none !important;
        -webkit-user-select: none !important;
    }

    .tab-content .apexcharts-yaxis,
    .tab-content .apexcharts-xaxis {
        pointer-events: none !important;
        user-select: none !important;
        -webkit-user-select: none !important;
    }

    .analytics-zoom-chart {
        position: relative;
        touch-action: pan-y;
        cursor: crosshair;
    }

    .analytics-zoom-chart.zoom-single {
        cursor: default;
    }

    .analytics-zoom-chart.is-selecting .apexcharts-tooltip {
        display: none !important;
    }

    .analytics-zoom-box {
        position: absolute;
        pointer-events: none;
        background: rgba(32, 107, 196, 0.16);
        border: 1px solid rgba(32, 107, 196, 0.7);
        border-radius: 2px;
        z-index: 5;
    }

    [data-bs-theme="dark"] .analytics-zoom-box {
        background: rgba(96, 165, 250, 0.2);
        border-color: rgba(96, 165, 250, 0.8);
    }

    .tab-content .apexcharts-yaxis-label title,
    .tab-content .apexcharts-xaxis-label title,
    .tab-content .apexcharts-tooltip:empty,
    .tab-content .apexcharts-tooltip:empty::before,
    .tab-content .apexcharts-tooltip:empty::after {
        display: none !important;
        opacity: 0 !important;
        visibility: hidden !important;
        pointer-events: none !important;
    }

    @media (max-width: 767.98px) {
        .analytics-kpi-grid {
            width: 100%;
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 0.5rem 0.75rem;
            padding-top: 0.5rem;
            border-top: 1px solid var(--tblr-border-color-translucent, rgba(0, 0, 0, 0.08));
        }

        .analytics-kpi-grid > div {
            min-width: 0;
        }

        .analytics-kpi-grid > div:first-child {
            grid-column: 1 / -1;
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 0.25rem;
        }

        #analytics-tabs {
            flex-wrap: nowrap;
            overflow-x: auto;
            overflow-y: hidden;
            -webkit-overflow-scrolling: touch;
            scrollbar-width: none;
        }

        #analytics-tabs::-webkit-scrollbar {
            display: none;
        }

        .page-body .card-header {
            flex-wrap: wrap;
            align-items: flex-start;
            gap: 0.5rem;
        }

        .page-body .card-header .card-title {
            flex: 1 1 100%;
            margin-bottom: 0;
        }

        .page-body .card-header .card-actions {
            margin: 0 !important;
            width: 100%;
            justify-content: flex-start;
        }

        .tab-content .card-body {
            padding: 0.875rem;
        }

        #day-picker-panel,
        #month-picker-panel,
        #year-picker-panel {
            max-width: calc(100vw - 2rem);
        }
    }
</style>
{/literal}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none text-white">
            <div class="row align-items-center">
                <div class="col">
                    <h2 class="page-title">
                        <span class="home-title">运营分析</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">站点运营状态与多维趋势分析</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">

            <!-- 全局时间维度切换器 + 核心 KPI 摘要 -->
            <div class="card mb-3">
                <div class="card-body py-2">
                    <div class="d-flex align-items-center gap-3 flex-wrap">
                        <div class="btn-group btn-group-sm" role="group" aria-label="时间维度">
                            <button type="button" class="btn btn-outline-primary" id="btn-day">日</button>
                            <button type="button" class="btn btn-primary active" id="btn-month">月</button>
                            <button type="button" class="btn btn-outline-primary" id="btn-year">年</button>
                        </div>

                        <!-- 日视图：按某天查看 -->
                        <div id="day-controls" class="d-flex align-items-center gap-2 flex-wrap d-none">
                            <button type="button" class="btn btn-sm btn-outline-secondary" id="day-btn-today">今天</button>
                            <button type="button" class="btn btn-sm btn-outline-secondary" id="day-btn-yesterday">昨天</button>
                            <div class="btn-group btn-group-sm" role="group">
                                <button class="btn btn-outline-secondary px-2" id="day-prev" type="button" title="前一天">
                                    <i class="ti ti-chevron-left"></i>
                                </button>
                                <div class="btn-group btn-group-sm dropdown" role="group" id="day-picker-wrap">
                                    <button class="btn btn-outline-secondary dropdown-toggle d-flex align-items-center gap-1"
                                            type="button" id="day-picker-btn" data-bs-toggle="dropdown"
                                            data-bs-auto-close="outside" aria-expanded="false">
                                        <i class="ti ti-calendar icon"></i>
                                        <span id="day-picker-label">{$current_date}</span>
                                    </button>
                                    <div class="dropdown-menu p-3 shadow" style="min-width:280px;" id="day-picker-panel">
                                        <div class="d-flex align-items-center justify-content-between mb-2">
                                            <button class="btn btn-sm btn-ghost-secondary px-2" id="day-cal-prev-month" type="button">
                                                <i class="ti ti-chevron-left"></i>
                                            </button>
                                            <span class="fw-semibold fs-4" id="day-cal-header"></span>
                                            <button class="btn btn-sm btn-ghost-secondary px-2" id="day-cal-next-month" type="button">
                                                <i class="ti ti-chevron-right"></i>
                                            </button>
                                        </div>
                                        <div class="text-center text-secondary small mb-1" style="display:grid;grid-template-columns:repeat(7,1fr);gap:2px;">
                                            <span>一</span><span>二</span><span>三</span><span>四</span><span>五</span><span>六</span><span>日</span>
                                        </div>
                                        <div id="day-cal-grid" style="display:grid;grid-template-columns:repeat(7,1fr);gap:2px;"></div>
                                        <div class="d-flex justify-content-between mt-2 pt-2 border-top">
                                            <button class="btn btn-sm btn-link text-secondary px-0" id="day-picker-close" type="button">关闭</button>
                                            <button class="btn btn-sm btn-link px-0" id="day-picker-today" type="button">今天</button>
                                        </div>
                                    </div>
                                </div>
                                <button class="btn btn-outline-secondary px-2" id="day-next" type="button" title="后一天">
                                    <i class="ti ti-chevron-right"></i>
                                </button>
                            </div>
                        </div>

                        <!-- 月视图：按某月查看 -->
                        <div id="month-controls" class="d-flex align-items-center gap-2 flex-wrap">
                            <button type="button" class="btn btn-sm btn-secondary active" id="month-btn-current">本月</button>
                            <button type="button" class="btn btn-sm btn-outline-secondary" id="month-btn-last">上月</button>
                            <div class="btn-group btn-group-sm" role="group">
                                <button class="btn btn-outline-secondary px-2" id="month-prev" type="button" title="上一个月">
                                    <i class="ti ti-chevron-left"></i>
                                </button>
                                <div class="btn-group btn-group-sm dropdown" role="group" id="month-picker-wrap">
                                    <button class="btn btn-outline-secondary dropdown-toggle d-flex align-items-center gap-1"
                                            type="button" id="month-picker-btn" data-bs-toggle="dropdown"
                                            data-bs-auto-close="outside" aria-expanded="false">
                                        <i class="ti ti-calendar icon"></i>
                                        <span id="month-picker-label"></span>
                                    </button>
                                    <div class="dropdown-menu p-3 shadow" style="min-width:260px;" id="month-picker-panel">
                                        <div class="d-flex align-items-center justify-content-between mb-2">
                                            <button class="btn btn-sm btn-ghost-secondary px-2" id="picker-prev-year" type="button">
                                                <i class="ti ti-chevron-left"></i>
                                            </button>
                                            <span class="fw-semibold fs-4" id="picker-year-label"></span>
                                            <button class="btn btn-sm btn-ghost-secondary px-2" id="picker-next-year" type="button">
                                                <i class="ti ti-chevron-right"></i>
                                            </button>
                                        </div>
                                        <div class="row g-1" id="picker-month-grid"></div>
                                        <div class="d-flex justify-content-between mt-2 pt-2 border-top">
                                            <button class="btn btn-sm btn-link text-secondary px-0" id="picker-clear" type="button">关闭</button>
                                            <button class="btn btn-sm btn-link px-0" id="picker-this-month" type="button">本月</button>
                                        </div>
                                    </div>
                                </div>
                                <button class="btn btn-outline-secondary px-2" id="month-next" type="button" title="下一个月">
                                    <i class="ti ti-chevron-right"></i>
                                </button>
                            </div>
                        </div>

                        <!-- 年视图：按某年查看 -->
                        <div id="year-controls" class="d-flex align-items-center gap-2 flex-wrap d-none">
                            <button type="button" class="btn btn-sm btn-outline-secondary" id="year-btn-current">今年</button>
                            <button type="button" class="btn btn-sm btn-outline-secondary" id="year-btn-last">去年</button>
                            <div class="btn-group btn-group-sm" role="group">
                                <button class="btn btn-outline-secondary px-2" id="year-prev" type="button" title="上一年">
                                    <i class="ti ti-chevron-left"></i>
                                </button>
                                <div class="btn-group btn-group-sm dropdown" role="group" id="year-picker-wrap">
                                    <button class="btn btn-outline-secondary dropdown-toggle d-flex align-items-center gap-1"
                                            type="button" id="year-picker-btn" data-bs-toggle="dropdown"
                                            data-bs-auto-close="outside" aria-expanded="false">
                                        <i class="ti ti-calendar icon"></i>
                                        <span id="year-label"></span>
                                    </button>
                                    <div class="dropdown-menu p-3 shadow" style="min-width:250px;" id="year-picker-panel">
                                        <div class="d-flex align-items-center justify-content-between mb-2">
                                            <button class="btn btn-sm btn-ghost-secondary px-2" id="yr-picker-prev" type="button">
                                                <i class="ti ti-chevron-left"></i>
                                            </button>
                                            <span class="fw-semibold fs-4" id="yr-picker-range"></span>
                                            <button class="btn btn-sm btn-ghost-secondary px-2" id="yr-picker-next" type="button">
                                                <i class="ti ti-chevron-right"></i>
                                            </button>
                                        </div>
                                        <div class="row g-1" id="yr-picker-grid"></div>
                                        <div class="d-flex justify-content-between mt-2 pt-2 border-top">
                                            <button class="btn btn-sm btn-link text-secondary px-0" id="yr-picker-close" type="button">关闭</button>
                                            <button class="btn btn-sm btn-link px-0" id="yr-picker-this-year" type="button">今年</button>
                                        </div>
                                    </div>
                                </div>
                                <button class="btn btn-outline-secondary px-2" id="year-next" type="button" title="下一年">
                                    <i class="ti ti-chevron-right"></i>
                                </button>
                            </div>
                        </div>

                        <!-- 右侧 KPI 摘要 -->
                        <div class="ms-md-auto analytics-kpi-grid">
                            <div>
                                <span class="text-secondary small">期间流水</span>
                                <span class="ms-1 fw-medium" id="kpi-income">—</span>
                                <span class="ms-1 badge d-none" id="kpi-income-diff"></span>
                            </div>
                            <div class="text-nowrap">
                                <span class="text-secondary small">新增用户</span>
                                <span class="ms-1 fw-medium" id="kpi-users">—</span>
                            </div>
                            <div class="text-nowrap">
                                <span class="text-secondary small">期间流量</span>
                                <span class="ms-1 fw-medium" id="kpi-traffic">—</span>
                            </div>
                            <div class="text-nowrap">
                                <span class="text-secondary small" id="kpi-active-label">活跃用户</span>
                                <span class="ms-1 fw-medium" id="kpi-active">—</span>
                            </div>
                            <div class="text-nowrap">
                                <span class="text-secondary small">期间签到</span>
                                <span class="ms-1 fw-medium" id="kpi-checkin">—</span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 维度分页标签 -->
            <ul class="nav nav-tabs mb-3" id="analytics-tabs" role="tablist">
                <li class="nav-item" role="presentation">
                    <a href="#tab-overview" class="nav-link active" data-bs-toggle="tab" data-tab="overview" role="tab">
                        <i class="ti ti-chart-line icon me-1"></i>总览趋势
                    </a>
                </li>
                <li class="nav-item" role="presentation">
                    <a href="#tab-revenue" class="nav-link" data-bs-toggle="tab" data-tab="revenue" role="tab">
                        <i class="ti ti-coin icon me-1"></i>营收与转化
                    </a>
                </li>
                <li class="nav-item" role="presentation">
                    <a href="#tab-traffic" class="nav-link" data-bs-toggle="tab" data-tab="traffic" role="tab">
                        <i class="ti ti-activity icon me-1"></i>流量与客户端
                    </a>
                </li>
                <li class="nav-item" role="presentation">
                    <a href="#tab-retention" class="nav-link" data-bs-toggle="tab" data-tab="retention" role="tab">
                        <i class="ti ti-users icon me-1"></i>留存与推广
                    </a>
                </li>
            </ul>

            <div class="tab-content">

                <!-- ════════════════════ Tab 1：总览趋势 ════════════════════ -->
                <div class="tab-pane active show" id="tab-overview" role="tabpanel">
                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-6">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">收入趋势</h3>
                                    <div class="card-actions d-flex align-items-center gap-2 flex-wrap">
                                        <button type="button" class="btn btn-sm btn-outline-secondary d-none" data-zoom-reset="chart-income"><i class="ti ti-zoom-reset me-1"></i>重置</button>
                                        <span class="text-secondary small" id="income-card-note"></span>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <div id="chart-income" style="min-height: 300px;"></div>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-6">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">新增用户</h3>
                                    <div class="card-actions d-flex align-items-center gap-2 flex-wrap">
                                        <button type="button" class="btn btn-sm btn-outline-secondary d-none" data-zoom-reset="chart-users"><i class="ti ti-zoom-reset me-1"></i>重置</button>
                                        <span class="text-secondary small" id="users-card-note"></span>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <div id="chart-users" style="min-height: 300px;"></div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">用户等级分布</h3>
                                    <div class="card-actions d-flex align-items-center gap-2 flex-wrap">
                                        <button type="button" class="btn btn-sm btn-outline-secondary d-none" data-zoom-reset="chart-class"><i class="ti ti-zoom-reset me-1"></i>重置</button>
                                        <span class="text-secondary small" id="class-card-note"></span>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <div id="chart-class" style="min-height: 350px;"></div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">活跃与签到趋势</h3>
                                    <div class="card-actions d-flex align-items-center gap-2 flex-wrap">
                                        <button type="button" class="btn btn-sm btn-outline-secondary d-none" data-zoom-reset="chart-activity"><i class="ti ti-zoom-reset me-1"></i>重置</button>
                                        <span class="text-secondary small" id="activity-card-note">每日凌晨快照汇总</span>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <div id="chart-activity" style="min-height: 300px;"></div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-6">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">流量趋势</h3>
                                    <div class="card-actions d-flex align-items-center gap-2 flex-wrap">
                                        <button type="button" class="btn btn-sm btn-outline-secondary d-none" data-zoom-reset="chart-traffic"><i class="ti ti-zoom-reset me-1"></i>重置</button>
                                        <span class="text-secondary small" id="traffic-card-note"></span>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <div id="chart-traffic" style="min-height: 300px;"></div>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-6">
                            <div class="card">
                                <div class="card-header"><h3 class="card-title">商品销量排行</h3></div>
                                <div class="card-body">
                                    <div id="chart-products" style="min-height: 300px;"></div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- ════════════════════ Tab 2：营收与转化 ════════════════════ -->
                <div class="tab-pane" id="tab-revenue" role="tabpanel">
                    <div class="row row-cards mb-3">
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">付费订单 / 客单价 (ARPPU)</div>
                                    <div class="h2 mb-1" id="rev-arppu">—</div>
                                    <div class="text-secondary small" id="rev-orders">—</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">期间新注册付费转化</div>
                                    <div class="h2 mb-1" id="rev-conv-rate">—</div>
                                    <div class="text-secondary small" id="rev-conv-detail">—</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">新购 vs 复购续费</div>
                                    <div class="h2 mb-1" id="rev-mix-ratio">—</div>
                                    <div class="text-secondary small" id="rev-mix-detail">—</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">自动续费健康度（实时）</div>
                                    <div class="h2 mb-1" id="rev-autorenew-failed">—</div>
                                    <div class="text-secondary small" id="rev-autorenew-enabled">—</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-4">
                            <div class="card">
                                <div class="card-header"><h3 class="card-title">支付网关占比</h3></div>
                                <div class="card-body">
                                    <div id="chart-gateways" style="min-height: 280px;"></div>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-4">
                            <div class="card">
                                <div class="card-header"><h3 class="card-title">商品类型收入构成</h3></div>
                                <div class="card-body">
                                    <div id="chart-order-types" style="min-height: 280px;"></div>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-4">
                            <div class="card">
                                <div class="card-header"><h3 class="card-title">账单结算方式</h3></div>
                                <div class="card-body">
                                    <div id="chart-invoice-methods" style="min-height: 280px;"></div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-5">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">优惠码使用排行 Top 8</h3>
                                    <div class="card-actions text-secondary small" id="rev-coupon-summary"></div>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead>
                                            <tr>
                                                <th>优惠码</th>
                                                <th class="text-end">使用单数</th>
                                                <th class="text-end">成交额</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tbl-coupons">
                                            <tr><td colspan="3" class="text-center text-secondary py-3">加载中...</td></tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-7">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">自动续费扣款失败待挽回（最近 10 笔）</h3>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead>
                                            <tr>
                                                <th>用户</th>
                                                <th>商品 / 订单</th>
                                                <th class="text-end">续费金额</th>
                                                <th class="text-end">当前余额</th>
                                                <th class="text-end">到期时间</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tbl-autorenew-failed">
                                            <tr><td colspan="5" class="text-center text-secondary py-3">加载中...</td></tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- ════════════════════ Tab 3：流量与客户端 ════════════════════ -->
                <div class="tab-pane" id="tab-traffic" role="tabpanel">
                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-8">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">全站 24 小时分时流量分布</h3>
                                    <div class="card-actions d-flex align-items-center gap-2 flex-wrap">
                                        <button type="button" class="btn btn-sm btn-outline-secondary d-none" data-zoom-reset="chart-hourly"><i class="ti ti-zoom-reset me-1"></i>重置</button>
                                        <div class="btn-group btn-group-sm" role="group">
                                            <button type="button" class="btn btn-primary active" id="btn-hourly-avg">日均</button>
                                            <button type="button" class="btn btn-outline-primary" id="btn-hourly-total">累计</button>
                                        </div>
                                        <span class="text-secondary small" id="hourly-source-note"></span>
                                        <span class="badge bg-orange-lt badge-wrap" id="peak-hour-badge"></span>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <div id="chart-hourly" style="min-height: 250px;"></div>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-4">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">订阅客户端分布</h3>
                                    <div class="card-actions text-secondary small">按日去重用户</div>
                                </div>
                                <div class="card-body">
                                    <div id="chart-clients" style="min-height: 300px;"></div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-4">
                            <div class="card">
                                <div class="card-header"><h3 class="card-title">节点协议流量占比（当前周期）</h3></div>
                                <div class="card-body">
                                    <div id="chart-protocols" style="min-height: 300px;"></div>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-8">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">当前计费周期节点流量负载 Top 20</h3>
                                    <div class="card-actions d-flex align-items-center gap-2 flex-wrap" id="node-summary-badges"></div>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead>
                                            <tr>
                                                <th>节点</th>
                                                <th>协议</th>
                                                <th class="text-end">在线</th>
                                                <th class="text-end">已用 / 限额</th>
                                                <th style="width:140px;">负载率</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tbl-nodes">
                                            <tr><td colspan="5" class="text-center text-secondary py-3">加载中...</td></tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- ════════════════════ Tab 4：留存与推广 ════════════════════ -->
                <div class="tab-pane" id="tab-retention" role="tabpanel">
                    <div class="row row-cards mb-3">
                        <div class="col-sm-6 col-lg-4">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">7 日内即将到期（付费用户）</div>
                                    <div class="h2 mb-1" id="ret-expiring-7d">—</div>
                                    <div class="text-warning small" id="ret-expiring-no-renew">—</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-4">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">付费沉默用户（超 7 天未使用）</div>
                                    <div class="h2 mb-1" id="ret-silent-paid">—</div>
                                    <div class="text-secondary small">等级有效但最近 7 天无连接流量</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-12 col-lg-4">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">期间邀请返利带单总额</div>
                                    <div class="h2 mb-1" id="ret-ref-sales">—</div>
                                    <div class="text-secondary small" id="ret-ref-detail">—</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-6">
                            <div class="card">
                                <div class="card-header"><h3 class="card-title">即将到期且未开启自动续费 Top 10</h3></div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead>
                                            <tr>
                                                <th>用户</th>
                                                <th>等级</th>
                                                <th>到期时间</th>
                                                <th class="text-end">未活跃天数</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tbl-expiring-users">
                                            <tr><td colspan="4" class="text-center text-secondary py-3">加载中...</td></tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-6">
                            <div class="card">
                                <div class="card-header"><h3 class="card-title">邀请返利排行 Top 10（按所选时期）</h3></div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead>
                                            <tr>
                                                <th>推广用户</th>
                                                <th class="text-end">单数 / 人数</th>
                                                <th class="text-end">带单销售额</th>
                                                <th class="text-end">获得返利</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tbl-referrers">
                                            <tr><td colspan="4" class="text-center text-secondary py-3">加载中...</td></tr>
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

    <script src="//{$config['jsdelivr_url']}/npm/@tabler/core@latest/dist/libs/apexcharts/dist/apexcharts.min.js"></script>

    <script>
        const TODAY_DATE     = '{$current_date}';
        const YESTERDAY_DATE = '{$yesterday_date}';
        const THIS_MONTH     = '{$current_month}';
        const LAST_MONTH     = '{$last_month}';
        const THIS_YEAR      = parseInt('{$current_year}', 10);
        const LAST_YEAR      = parseInt('{$last_year}', 10);

        {literal}
        const chartInstances = {};
        const chartConfigs = {};
        const chartThemeModes = {};
        const chartMobileModes = {};
        const chartZoomSlices = {};
        const zoomRenderers = {};
        const chartRenderers = {};
        let currentMode  = 'month';
        let currentDate  = TODAY_DATE;
        let currentMonth = THIS_MONTH;
        let currentYear  = THIS_YEAR;
        let activeTab = 'overview';
        const loadedPeriod = { overview: '', revenue: '', traffic: '', retention: '' };
        let cachedOverviewData = null;
        let cachedTrafficData = null;
        let hourlyDisplayMode = 'avg'; // 'avg' | 'total'

        function escHtml(v) {
            return String(v ?? '').replace(/[&<>"']/g, ch => ({
                '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
            }[ch]));
        }

        function getPeriodKey() {
            if (currentMode === 'day') return `day:${currentDate}`;
            if (currentMode === 'year') return `year:${currentYear}`;
            return `month:${currentMonth}`;
        }

        function buildQuery() {
            return `mode=${encodeURIComponent(currentMode)}&date=${encodeURIComponent(currentDate)}&month=${encodeURIComponent(currentMonth)}&year=${encodeURIComponent(currentYear)}`;
        }

        // ── 10色板，相邻等级颜色差异明显 ──────────────────────────────────
        const CLASS_COLORS = [
            '#6c757d', '#206bc4', '#2fb344', '#f76707', '#d63939',
            '#17a589', '#ae3ec9', '#fab005', '#e8368f', '#4263eb',
        ];
        function classColor(cls) {
            return CLASS_COLORS[Number(cls)] ?? CLASS_COLORS[CLASS_COLORS.length - 1];
        }

        // ── 日 / 月 / 年通用日期辅助与自定义选择器 ───────────────────────
        const MONTHS_ZH = ['1月','2月','3月','4月','5月','6月','7月','8月','9月','10月','11月','12月'];

        function fmtYmd(dt) {
            return dt.getUTCFullYear() + '-' + String(dt.getUTCMonth() + 1).padStart(2, '0') + '-' + String(dt.getUTCDate()).padStart(2, '0');
        }
        function parseYmdUtc(ymd) {
            const [y, m, d] = ymd.split('-').map(n => parseInt(n, 10));
            return new Date(Date.UTC(y, m - 1, d));
        }
        function pickerFmtLabel(ym) {
            const [y, m] = ym.split('-');
            return y + '年' + parseInt(m, 10) + '月';
        }

        function hideDropdown(btnId, panelId) {
            const btn = document.getElementById(btnId);
            const panel = document.getElementById(panelId);
            let closed = false;
            try {
                const B = window.bootstrap || (typeof bootstrap !== 'undefined' ? bootstrap : null) || window.tabler?.bootstrap || window.tabler;
                const Dropdown = B?.Dropdown;
                if (Dropdown && btn) {
                    const inst = (Dropdown.getInstance ? Dropdown.getInstance(btn) : null)
                        || (Dropdown.getOrCreateInstance ? Dropdown.getOrCreateInstance(btn) : null);
                    if (inst && typeof inst.hide === 'function') {
                        inst.hide();
                        closed = true;
                    }
                }
            } catch (e) {
                console.warn('Error hiding dropdown via API:', e);
            }
            if (!closed && btn && panel) {
                if (panel.classList.contains('show')) btn.click();
                if (panel.classList.contains('show')) {
                    panel.classList.remove('show');
                    btn.classList.remove('show');
                    btn.setAttribute('aria-expanded', 'false');
                }
            }
        }

        function syncShortcutHighlights() {
            const setBtn = (id, active) => {
                const el = document.getElementById(id);
                if (!el) return;
                el.classList.toggle('btn-secondary', active);
                el.classList.toggle('btn-outline-secondary', !active);
                el.classList.toggle('active', active);
            };
            setBtn('day-btn-today', currentDate === TODAY_DATE);
            setBtn('day-btn-yesterday', currentDate === YESTERDAY_DATE);
            setBtn('month-btn-current', currentMonth === THIS_MONTH);
            setBtn('month-btn-last', currentMonth === LAST_MONTH);
            setBtn('year-btn-current', currentYear === THIS_YEAR);
            setBtn('year-btn-last', currentYear === LAST_YEAR);
        }

        function applyDate(ymd, triggerReload = true) {
            currentDate = ymd;
            document.getElementById('day-picker-label').textContent = ymd;
            syncShortcutHighlights();
            if (triggerReload) reloadAll();
        }
        function applyMonth(ym, triggerReload = true) {
            currentMonth = ym;
            document.getElementById('month-picker-label').textContent = pickerFmtLabel(ym);
            syncShortcutHighlights();
            if (triggerReload) reloadAll();
        }
        function applyYear(y, triggerReload = true) {
            currentYear = y;
            document.getElementById('year-label').textContent = y + ' 年';
            syncShortcutHighlights();
            if (triggerReload) reloadAll();
        }

        // 1) 日选择器（自定义日历）
        let calYear = parseInt(currentDate.split('-')[0], 10);
        let calMonth = parseInt(currentDate.split('-')[1], 10);

        function renderDayCalendar() {
            const grid = document.getElementById('day-cal-grid');
            const header = document.getElementById('day-cal-header');
            if (!grid || !header) return;

            header.textContent = calYear + '年' + calMonth + '月';
            const firstDow = (new Date(Date.UTC(calYear, calMonth - 1, 1)).getUTCDay() + 6) % 7;
            const daysInMonth = new Date(Date.UTC(calYear, calMonth, 0)).getUTCDate();
            const totalCells = Math.ceil((firstDow + daysInMonth) / 7) * 7;

            let html = '';
            for (let i = 0; i < totalCells; i++) {
                const dt = new Date(Date.UTC(calYear, calMonth - 1, 1 - firstDow + i));
                const ymd = fmtYmd(dt);
                const inMonth = dt.getUTCFullYear() === calYear && (dt.getUTCMonth() + 1) === calMonth;
                let cls = 'btn btn-sm px-0 w-100 ';
                if (ymd === currentDate) {
                    cls += 'btn-primary';
                } else if (ymd === TODAY_DATE) {
                    cls += 'btn-outline-primary';
                } else if (!inMonth) {
                    cls += 'btn-ghost-secondary text-muted opacity-50';
                } else {
                    cls += 'btn-ghost-secondary';
                }
                html += `<button type="button" class="${cls} day-cal-cell" data-ymd="${ymd}">${dt.getUTCDate()}</button>`;
            }
            grid.innerHTML = html;
            grid.querySelectorAll('.day-cal-cell').forEach(btn => {
                btn.addEventListener('click', () => {
                    hideDropdown('day-picker-btn', 'day-picker-panel');
                    applyDate(btn.dataset.ymd);
                });
            });
        }

        document.getElementById('day-cal-prev-month')?.addEventListener('click', () => {
            calMonth--;
            if (calMonth < 1) { calMonth = 12; calYear--; }
            renderDayCalendar();
        });
        document.getElementById('day-cal-next-month')?.addEventListener('click', () => {
            calMonth++;
            if (calMonth > 12) { calMonth = 1; calYear++; }
            renderDayCalendar();
        });
        document.getElementById('day-picker-btn')?.addEventListener('show.bs.dropdown', () => {
            const [y, m] = currentDate.split('-').map(n => parseInt(n, 10));
            calYear = y;
            calMonth = m;
            renderDayCalendar();
        });
        document.getElementById('day-picker-today')?.addEventListener('click', () => {
            hideDropdown('day-picker-btn', 'day-picker-panel');
            applyDate(TODAY_DATE);
        });
        document.getElementById('day-picker-close')?.addEventListener('click', () => hideDropdown('day-picker-btn', 'day-picker-panel'));
        document.getElementById('day-btn-today')?.addEventListener('click', () => applyDate(TODAY_DATE));
        document.getElementById('day-btn-yesterday')?.addEventListener('click', () => applyDate(YESTERDAY_DATE));
        document.getElementById('day-prev')?.addEventListener('click', () => {
            const dt = parseYmdUtc(currentDate);
            dt.setUTCDate(dt.getUTCDate() - 1);
            applyDate(fmtYmd(dt));
        });
        document.getElementById('day-next')?.addEventListener('click', () => {
            const dt = parseYmdUtc(currentDate);
            dt.setUTCDate(dt.getUTCDate() + 1);
            applyDate(fmtYmd(dt));
        });

        // 2) 月选择器
        let pickerYear = parseInt(currentMonth.split('-')[0], 10);
        let pickerView = 'month';
        let pickerDecadeStart = Math.floor(pickerYear / 12) * 12;

        function renderMonthView() {
            pickerView = 'month';
            const grid = document.getElementById('picker-month-grid');
            if (!grid) return;
            const selYear = parseInt(currentMonth.split('-')[0], 10);
            const selMon  = parseInt(currentMonth.split('-')[1], 10);
            grid.innerHTML = MONTHS_ZH.map((name, i) => {
                const mon = i + 1;
                const isSelected = pickerYear === selYear && mon === selMon;
                const btnCls = isSelected ? 'btn btn-primary btn-sm w-100' : 'btn btn-ghost-secondary btn-sm w-100';
                return `<div class="col-3 p-0"><button type="button" class="${btnCls} picker-mon-btn" data-mon="${mon}">${name}</button></div>`;
            }).join('');
            document.getElementById('picker-year-label').textContent = pickerYear + ' ▾';
            document.getElementById('picker-year-label').style.cursor = 'pointer';
            document.getElementById('picker-prev-year').onclick = () => { pickerYear--; renderMonthView(); };
            document.getElementById('picker-next-year').onclick = () => { pickerYear++; renderMonthView(); };
            grid.querySelectorAll('.picker-mon-btn').forEach(btn => {
                btn.addEventListener('click', () => {
                    const m = String(btn.dataset.mon).padStart(2, '0');
                    hideDropdown('month-picker-btn', 'month-picker-panel');
                    applyMonth(pickerYear + '-' + m);
                });
            });
        }

        function renderYearViewInMonthPicker() {
            pickerView = 'year';
            const grid = document.getElementById('picker-month-grid');
            if (!grid) return;
            const selYear = parseInt(currentMonth.split('-')[0], 10);
            const years = Array.from({ length: 12 }, (_, i) => pickerDecadeStart + i);
            grid.innerHTML = years.map(y => {
                const btnCls = y === selYear ? 'btn btn-primary btn-sm w-100' : 'btn btn-ghost-secondary btn-sm w-100';
                return `<div class="col-3 p-0"><button type="button" class="${btnCls} picker-yr-btn" data-year="${y}">${y}</button></div>`;
            }).join('');
            document.getElementById('picker-year-label').textContent = pickerDecadeStart + '–' + (pickerDecadeStart + 11);
            document.getElementById('picker-year-label').style.cursor = 'pointer';
            document.getElementById('picker-prev-year').onclick = () => { pickerDecadeStart -= 12; renderYearViewInMonthPicker(); };
            document.getElementById('picker-next-year').onclick = () => { pickerDecadeStart += 12; renderYearViewInMonthPicker(); };
            grid.querySelectorAll('.picker-yr-btn').forEach(btn => {
                btn.addEventListener('click', () => {
                    pickerYear = parseInt(btn.dataset.year, 10);
                    pickerDecadeStart = Math.floor(pickerYear / 12) * 12;
                    renderMonthView();
                });
            });
        }

        document.getElementById('picker-year-label')?.addEventListener('click', () => {
            if (pickerView === 'month') {
                pickerDecadeStart = Math.floor(pickerYear / 12) * 12;
                renderYearViewInMonthPicker();
            } else {
                renderMonthView();
            }
        });
        document.getElementById('picker-this-month')?.addEventListener('click', () => {
            hideDropdown('month-picker-btn', 'month-picker-panel');
            applyMonth(THIS_MONTH);
        });
        document.getElementById('picker-clear')?.addEventListener('click', () => hideDropdown('month-picker-btn', 'month-picker-panel'));
        document.getElementById('month-picker-btn')?.addEventListener('show.bs.dropdown', () => {
            pickerYear = parseInt(currentMonth.split('-')[0], 10);
            pickerDecadeStart = Math.floor(pickerYear / 12) * 12;
            renderMonthView();
        });
        document.getElementById('month-btn-current')?.addEventListener('click', () => applyMonth(THIS_MONTH));
        document.getElementById('month-btn-last')?.addEventListener('click', () => applyMonth(LAST_MONTH));
        document.getElementById('month-prev')?.addEventListener('click', () => {
            const [y, m] = currentMonth.split('-').map(n => parseInt(n, 10));
            const dt = new Date(Date.UTC(y, m - 2, 1));
            applyMonth(dt.getUTCFullYear() + '-' + String(dt.getUTCMonth() + 1).padStart(2, '0'));
        });
        document.getElementById('month-next')?.addEventListener('click', () => {
            const [y, m] = currentMonth.split('-').map(n => parseInt(n, 10));
            const dt = new Date(Date.UTC(y, m, 1));
            applyMonth(dt.getUTCFullYear() + '-' + String(dt.getUTCMonth() + 1).padStart(2, '0'));
        });

        // 3) 年选择器
        let yrPickerStart = Math.floor(currentYear / 12) * 12;

        function renderYearGrid() {
            const grid = document.getElementById('yr-picker-grid');
            if (!grid) return;
            const years = Array.from({ length: 12 }, (_, i) => yrPickerStart + i);
            grid.innerHTML = years.map(y => {
                const btnCls = y === currentYear ? 'btn btn-primary btn-sm w-100' : 'btn btn-ghost-secondary btn-sm w-100';
                return `<div class="col-3 p-0"><button type="button" class="${btnCls} yr-grid-btn" data-year="${y}">${y}</button></div>`;
            }).join('');
            document.getElementById('yr-picker-range').textContent = yrPickerStart + '–' + (yrPickerStart + 11);
            grid.querySelectorAll('.yr-grid-btn').forEach(btn => {
                btn.addEventListener('click', () => {
                    hideDropdown('year-picker-btn', 'year-picker-panel');
                    applyYear(parseInt(btn.dataset.year, 10));
                });
            });
        }

        document.getElementById('yr-picker-prev')?.addEventListener('click', () => { yrPickerStart -= 12; renderYearGrid(); });
        document.getElementById('yr-picker-next')?.addEventListener('click', () => { yrPickerStart += 12; renderYearGrid(); });
        document.getElementById('yr-picker-close')?.addEventListener('click', () => hideDropdown('year-picker-btn', 'year-picker-panel'));
        document.getElementById('yr-picker-this-year')?.addEventListener('click', () => {
            hideDropdown('year-picker-btn', 'year-picker-panel');
            applyYear(THIS_YEAR);
        });
        document.getElementById('year-picker-btn')?.addEventListener('show.bs.dropdown', () => {
            yrPickerStart = Math.floor(currentYear / 12) * 12;
            renderYearGrid();
        });
        document.getElementById('year-btn-current')?.addEventListener('click', () => applyYear(THIS_YEAR));
        document.getElementById('year-btn-last')?.addEventListener('click', () => applyYear(LAST_YEAR));
        document.getElementById('year-prev')?.addEventListener('click', () => applyYear(currentYear - 1));
        document.getElementById('year-next')?.addEventListener('click', () => applyYear(currentYear + 1));

        applyDate(currentDate, false);
        applyMonth(currentMonth, false);
        applyYear(currentYear, false);

        function isAnalyticsDarkTheme() {
            return document.documentElement.getAttribute('data-bs-theme') === 'dark' ||
                document.body.getAttribute('data-bs-theme') === 'dark';
        }

        function getAnalyticsPalette() {
            const dark = isAnalyticsDarkTheme();
            return {
                dark,
                fore: dark ? '#cbd5e1' : '#64748b',
                grid: dark ? 'rgba(255, 255, 255, 0.08)' : 'rgba(0, 0, 0, 0.08)',
                ticks: dark ? 'rgba(255, 255, 255, 0.16)' : 'rgba(0, 0, 0, 0.16)',
                donutStroke: dark ? '#182433' : '#ffffff'
            };
        }

        function stripAnalyticsSvgTitles(chartContext) {
            if (!chartContext || !chartContext.el) return;
            chartContext.el.querySelectorAll('.apexcharts-yaxis-label title, .apexcharts-xaxis-label title').forEach(node => node.remove());
        }

        function normalizeAnalyticsYAxis(yaxis, palette) {
            const enhanceOne = axis => {
                const src = axis || {};
                const labels = src.labels || {};
                const style = Object.assign({}, labels.style || {}, { colors: palette.fore });
                return Object.assign({}, src, {
                    tooltip: { enabled: false },
                    labels: Object.assign({}, labels, { style })
                });
            };
            return Array.isArray(yaxis) ? yaxis.map(enhanceOne) : enhanceOne(yaxis);
        }

        function normalizeAnalyticsChartOptions(rawOptions) {
            const palette = getAnalyticsPalette();
            const srcChart = rawOptions.chart || {};
            const isDonut = srcChart.type === 'donut';
            const srcEvents = srcChart.events || {};
            const srcToolbar = srcChart.toolbar || {};
            const mobile = isMobileView();

            const normalized = Object.assign({}, rawOptions, {
                chart: Object.assign({}, srcChart, {
                    background: 'transparent',
                    foreColor: palette.fore,
                    toolbar: Object.assign({}, srcToolbar, {
                        show: false,
                        tools: {
                            download: false,
                            selection: false,
                            zoom: false,
                            zoomin: false,
                            zoomout: false,
                            pan: false,
                            reset: false
                        }
                    }),
                    zoom: { enabled: false },
                    selection: { enabled: false },
                    events: Object.assign({}, srcEvents, {
                        mounted: (ctx, cfg) => {
                            stripAnalyticsSvgTitles(ctx);
                            if (typeof srcEvents.mounted === 'function') srcEvents.mounted(ctx, cfg);
                        },
                        updated: (ctx, cfg) => {
                            stripAnalyticsSvgTitles(ctx);
                            if (typeof srcEvents.updated === 'function') srcEvents.updated(ctx, cfg);
                        }
                    })
                }),
                theme: {
                    mode: palette.dark ? 'dark' : 'light'
                }
            });

            if (isDonut) {
                normalized.stroke = Object.assign({}, rawOptions.stroke || {}, {
                    colors: [palette.donutStroke]
                });
                if (rawOptions.legend) {
                    normalized.legend = Object.assign({}, rawOptions.legend, {
                        labels: Object.assign({}, rawOptions.legend.labels || {}, { colors: palette.fore })
                    });
                }
                return normalized;
            }

            if (!rawOptions.dataLabels) {
                normalized.dataLabels = { enabled: false };
            }

            const srcGrid = rawOptions.grid || {};
            const srcPad = srcGrid.padding || {};
            normalized.grid = Object.assign({}, srcGrid, {
                borderColor: palette.grid,
                padding: Object.assign({}, srcPad, {
                    right: Math.max(Number(srcPad.right || 0), mobile ? 14 : 24)
                })
            });

            const srcX = rawOptions.xaxis || {};
            const srcXLabels = srcX.labels || {};
            normalized.xaxis = Object.assign({}, srcX, {
                tooltip: { enabled: false },
                axisTicks: Object.assign({ show: true, color: palette.ticks }, srcX.axisTicks || {}),
                labels: Object.assign({}, srcXLabels, {
                    style: Object.assign({}, srcXLabels.style || {}, { colors: palette.fore })
                })
            });

            normalized.yaxis = normalizeAnalyticsYAxis(rawOptions.yaxis, palette);

            if (rawOptions.legend) {
                normalized.legend = Object.assign({}, rawOptions.legend, {
                    labels: Object.assign({}, rawOptions.legend.labels || {}, { colors: palette.fore })
                });
            }

            return normalized;
        }

        function formatAnalyticsBytesAuto(bytes) {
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

        function getAnalyticsSliceScale(bytesList) {
            let maxBytes = 0;
            for (let i = 0; i < bytesList.length; i++) {
                if (bytesList[i] > maxBytes) maxBytes = bytesList[i];
            }
            if (maxBytes === 0) return { divisor: 1048576, maxBytes: 0 };
            if (maxBytes >= 1099511627776) return { divisor: 1099511627776, maxBytes };
            if (maxBytes >= 1073741824) return { divisor: 1073741824, maxBytes };
            if (maxBytes >= 1048576) return { divisor: 1048576, maxBytes };
            if (maxBytes >= 1024) return { divisor: 1024, maxBytes };
            return { divisor: 1, maxBytes };
        }

        function buildIntAxisConfig(values, mobile, labelFormatter = v => Math.round(v), extraLabelStyle = {}) {
            let maxVal = 0;
            for (let i = 0; i < values.length; i++) {
                const n = Number(values[i] || 0);
                if (n > maxVal) maxVal = n;
            }
            const axisMax = maxVal <= 0 ? 1 : (maxVal <= 5 ? Math.ceil(maxVal) : undefined);
            const tickAmount = maxVal <= 0 ? 1 : (maxVal <= 5 ? Math.ceil(maxVal) : undefined);
            return {
                min: 0,
                max: axisMax,
                tickAmount,
                labels: {
                    style: Object.assign({ fontSize: mobile ? '10px' : '12px' }, extraLabelStyle),
                    formatter: labelFormatter
                }
            };
        }

        function buildCurrencyAxisConfig(values, mobile, formatter) {
            let maxVal = 0;
            for (let i = 0; i < values.length; i++) {
                const n = Number(values[i] || 0);
                if (n > maxVal) maxVal = n;
            }
            return {
                min: 0,
                max: maxVal <= 0 ? 1 : undefined,
                tickAmount: maxVal <= 0 ? 1 : undefined,
                labels: {
                    style: { fontSize: mobile ? '10px' : '12px' },
                    formatter
                }
            };
        }

        function buildTrafficAxisConfig(scale, mobile) {
            const isEmpty = scale.maxBytes <= 0;
            return {
                min: 0,
                max: isEmpty ? 1 : undefined,
                tickAmount: isEmpty ? 1 : undefined,
                labels: {
                    style: { fontSize: mobile ? '10px' : '12px' },
                    formatter: val => {
                        const num = Number(val || 0);
                        if (num <= 0) return '0';
                        return formatAnalyticsBytesAuto(num * scale.divisor);
                    }
                }
            };
        }

        function getEffectiveChartSlice(id, totalLength) {
            const total = Math.max(0, Number(totalLength) || 0);
            if (total === 0) return { start: 0, end: -1, zoomed: false };
            const raw = chartZoomSlices[id];
            if (raw && Number.isInteger(raw.start) && Number.isInteger(raw.end)) {
                const start = Math.max(0, Math.min(total - 1, raw.start));
                const end = Math.max(start, Math.min(total - 1, raw.end));
                if (start > 0 || end < total - 1) {
                    return { start, end, zoomed: true };
                }
            }
            return { start: 0, end: total - 1, zoomed: false };
        }

        function updateChartZoomUi(id, slice, zoomable = true) {
            const el = document.getElementById(id);
            if (el) {
                el.classList.toggle('analytics-zoom-chart', zoomable);
                el.classList.toggle('zoom-single', !zoomable || !slice || slice.end <= slice.start);
            }
            const btn = document.querySelector(`[data-zoom-reset="${id}"]`);
            if (btn) {
                btn.classList.toggle('d-none', !zoomable || !slice || !slice.zoomed);
            }
        }

        function ensureZoomBox(el) {
            let zoomBox = el.querySelector('.analytics-zoom-box');
            if (!zoomBox) {
                zoomBox = document.createElement('div');
                zoomBox.className = 'analytics-zoom-box d-none';
                el.appendChild(zoomBox);
            }
            return zoomBox;
        }

        function bindAnalyticsDragZoom(id, el) {
            if (!el) return;
            ensureZoomBox(el);
            if (el.dataset.zoomBound === '1') return;
            el.dataset.zoomBound = '1';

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
                el.classList.remove('is-selecting');
                const zoomBox = el.querySelector('.analytics-zoom-box');
                if (zoomBox) {
                    zoomBox.classList.add('d-none');
                    zoomBox.style.width = '0px';
                }
            }

            el.addEventListener('pointerdown', function (e) {
                if (e.pointerType === 'mouse' && e.button !== 0) return;
                const entry = zoomRenderers[id];
                if (!entry) return;
                const activeSlice = getEffectiveChartSlice(id, entry.totalLength);
                const minSpan = entry.minSpan || 1;
                if ((activeSlice.end - activeSlice.start + 1) <= minSpan) return;

                const gridEl = el.querySelector('.apexcharts-grid');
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
                drag.chartRect = el.getBoundingClientRect();
            });

            el.addEventListener('pointermove', function (e) {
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
                    if (typeof el.setPointerCapture === 'function') {
                        try { el.setPointerCapture(e.pointerId); } catch (_) {}
                    }
                }

                drag.currentX = clampedX;
                const width = Math.abs(clampedX - drag.startX);
                const zoomBox = ensureZoomBox(el);
                el.classList.add('is-selecting');
                zoomBox.classList.remove('d-none');
                zoomBox.style.left = (Math.min(drag.startX, clampedX) - drag.chartRect.left) + 'px';
                zoomBox.style.top = (drag.gridRect.top - drag.chartRect.top) + 'px';
                zoomBox.style.width = width + 'px';
                zoomBox.style.height = drag.gridRect.height + 'px';
            });

            function finishDrag(e, commit) {
                if (!drag.active || e.pointerId !== drag.pointerId) return;
                const { moved, startX, currentX, gridRect } = drag;
                drag.active = false;
                drag.moved = false;
                drag.pointerId = null;

                if (typeof el.releasePointerCapture === 'function') {
                    try {
                        if (el.hasPointerCapture(e.pointerId)) el.releasePointerCapture(e.pointerId);
                    } catch (_) {}
                }

                clearSelectionVisual();
                if (!commit || !moved || !gridRect || gridRect.width <= 0) return;

                const minX = Math.max(gridRect.left, Math.min(startX, currentX));
                const maxX = Math.min(gridRect.right, Math.max(startX, currentX));
                if (maxX - minX < 8) return;

                const entry = zoomRenderers[id];
                if (!entry) return;
                const minSpan = entry.minSpan || 1;
                const activeSlice = getEffectiveChartSlice(id, entry.totalLength);
                const len = activeSlice.end - activeSlice.start + 1;
                if (len <= minSpan) return;

                const slotWidth = gridRect.width / len;
                let relStart = Math.max(0, Math.min(len - 1, Math.floor((minX - gridRect.left) / slotWidth)));
                let relEnd = Math.max(relStart, Math.min(len - 1, Math.floor((maxX - gridRect.left - 0.001) / slotWidth)));
                if ((relEnd - relStart + 1) < minSpan) {
                    relEnd = Math.min(len - 1, relStart + minSpan - 1);
                    if ((relEnd - relStart + 1) < minSpan) {
                        relStart = Math.max(0, relEnd - minSpan + 1);
                    }
                }
                const nextStart = activeSlice.start + relStart;
                const nextEnd = activeSlice.start + relEnd;

                if (nextStart === activeSlice.start && nextEnd === activeSlice.end) return;

                chartZoomSlices[id] = { start: nextStart, end: nextEnd };
                entry.render();
            }

            el.addEventListener('pointerup', e => finishDrag(e, true));
            el.addEventListener('pointercancel', e => finishDrag(e, false));

            el.addEventListener('dblclick', function (e) {
                const entry = zoomRenderers[id];
                if (!entry || !chartZoomSlices[id]) return;
                const gridEl = el.querySelector('.apexcharts-grid');
                if (!gridEl) return;
                const rect = gridEl.getBoundingClientRect();
                if (e.clientX < rect.left || e.clientX > rect.right || e.clientY < rect.top || e.clientY > rect.bottom) return;
                chartZoomSlices[id] = null;
                entry.render();
            });
        }

        function renderZoomableChart(id, totalLength, buildOptionsForSlice, minSpan = 1) {
            const renderFn = () => {
                const slice = getEffectiveChartSlice(id, totalLength);
                const options = buildOptionsForSlice(slice);
                destroyAndRender(id, options, true);
                const el = document.getElementById(id);
                if (el) bindAnalyticsDragZoom(id, el);
                const canZoom = totalLength > minSpan;
                updateChartZoomUi(id, slice, canZoom);
                if (el && canZoom) {
                    el.classList.toggle('zoom-single', (slice.end - slice.start + 1) <= minSpan);
                }
            };
            zoomRenderers[id] = { totalLength, minSpan, render: renderFn };
            renderFn();
        }

        function clearAllZoomSlices() {
            Object.keys(chartZoomSlices).forEach(id => { chartZoomSlices[id] = null; });
        }

        document.querySelectorAll('[data-zoom-reset]').forEach(btn => {
            btn.addEventListener('click', () => {
                const id = btn.dataset.zoomReset;
                if (!id) return;
                chartZoomSlices[id] = null;
                zoomRenderers[id]?.render();
            });
        });

        function destroyAndRender(id, options, fromZoomRenderer = false) {
            const el = document.getElementById(id);
            if (!el || !window.ApexCharts) return;
            if (!fromZoomRenderer) {
                delete zoomRenderers[id];
                updateChartZoomUi(id, null, false);
            }
            chartConfigs[id] = options;
            chartThemeModes[id] = isAnalyticsDarkTheme();
            chartMobileModes[id] = isMobileView();
            if (chartInstances[id]) { chartInstances[id].destroy(); }
            chartInstances[id] = new ApexCharts(el, normalizeAnalyticsChartOptions(options));
            chartInstances[id].render();
            if (fromZoomRenderer) {
                ensureZoomBox(el);
            }
        }

        function refreshVisibleChartsTheme(force = false) {
            const dark = isAnalyticsDarkTheme();
            const mobile = isMobileView();
            Object.keys(chartConfigs).forEach(id => {
                const el = document.getElementById(id);
                const needsRefresh = force || chartThemeModes[id] !== dark || chartMobileModes[id] !== mobile;
                if (!el || el.offsetParent === null || !needsRefresh) return;
                if (zoomRenderers[id]) {
                    zoomRenderers[id].render();
                } else if (chartRenderers[id]) {
                    chartRenderers[id]();
                } else if (chartConfigs[id]) {
                    destroyAndRender(id, chartConfigs[id]);
                }
            });
        }

        // ── 顶部 KPI 摘要更新 ────────────────────────────────────────────
        function updateTopKpi(data) {
            const sum = arr => (arr || []).reduce((a, b) => a + Number(b || 0), 0);
            const last = arr => (arr && arr.length > 0) ? Number(arr[arr.length - 1] || 0) : 0;
            const s = data.summary || null;

            const incomeVal  = s ? Number(s.income || 0) : sum(data.income);
            const usersVal   = s ? Number(s.newUsers || 0) : sum(data.newUsers);
            const trafficVal = s ? Number(s.trafficGb || 0) : sum(data.trafficGb);
            const hasTrafficBytes = Boolean((s && s.trafficBytes !== undefined) || Array.isArray(data.trafficBytes));
            const trafficBytesVal = s && s.trafficBytes !== undefined
                ? Number(s.trafficBytes || 0)
                : (Array.isArray(data.trafficBytes) ? sum(data.trafficBytes) : 0);
            const activeVal  = s ? Number(s.activeUsers || 0) : last(data.activeUsers);
            const checkinVal = s ? Number(s.checkinUsers || 0) : sum(data.checkinUsers);

            document.getElementById('kpi-income').textContent  = '¥' + incomeVal.toFixed(2);
            document.getElementById('kpi-users').textContent   = Math.round(usersVal) + ' 人';
            document.getElementById('kpi-traffic').textContent = hasTrafficBytes
                ? formatAnalyticsBytesAuto(trafficBytesVal)
                : (trafficVal.toFixed(2) + ' GB');
            document.getElementById('kpi-active').textContent  = Math.round(activeVal) + ' 人';
            document.getElementById('kpi-checkin').textContent = Math.round(checkinVal) + ' 人次';
            document.getElementById('kpi-active-label').textContent =
                (currentMode === 'day' && data.isLive) ? '当前活跃' : (currentMode === 'day' ? '当日活跃' : '活跃用户');

            const diffEl = document.getElementById('kpi-income-diff');
            const diff = data.incomeComparison?.diffPercent;
            if (diff === null || diff === undefined) {
                diffEl.classList.add('d-none');
            } else {
                const isUp = diff >= 0;
                const compLabel = currentMode === 'day' ? '较前日' : (currentMode === 'year' ? '较上年' : '较上月');
                diffEl.textContent = (isUp ? '+' : '') + diff + '% ' + compLabel;
                diffEl.className = 'ms-1 badge ' + (isUp ? 'bg-green-lt text-green' : 'bg-red-lt text-red');
            }
        }

        // ── Tab 1: 总览趋势 ──────────────────────────────────────────────
        function setCardNote(id, text) {
            const el = document.getElementById(id);
            if (el) el.textContent = text;
        }

        function renderProductSalesChart(productItems) {
            const items = (productItems || []).slice(0, 10).reverse();
            const categories = items.map(p => p.product_name || ('商品 #' + p.product_id));
            const data = items.map(p => Number(p.order_count) || 0);
            chartRenderers['chart-products'] = () => {
                const mobile = isMobileView();
                destroyAndRender('chart-products', {
                    chart: { type: 'bar', fontFamily: 'inherit', height: mobile ? 260 : 300, parentHeightOffset: 0, toolbar: { show: false } },
                    plotOptions: { bar: { horizontal: true, barHeight: '55%', borderRadius: 3 } },
                    dataLabels: {
                        enabled: true,
                        formatter: v => (Number(v) > 0 ? v + ' 单' : ''),
                        style: { colors: ['#fff'], fontSize: mobile ? '11px' : '12px' },
                        dropShadow: { enabled: true, top: 0, left: 0, blur: 2, opacity: 0.45 }
                    },
                    series: [{ name: '销量', data }],
                    colors: ['#206bc4'],
                    grid: { strokeDashArray: 4, padding: { top: -20, right: 10, left: mobile ? 2 : 10, bottom: 0 } },
                    xaxis: Object.assign({ categories }, buildIntAxisConfig(data, mobile, v => Math.round(v), { fontSize: mobile ? '10px' : '12px' })),
                    yaxis: { labels: { maxWidth: mobile ? 100 : 180, style: { fontSize: mobile ? '11px' : '12px' } } },
                    tooltip: {
                        theme: 'dark',
                        y: { formatter: (val, opt) => {
                            const item = items[opt.dataPointIndex];
                            return item ? val + ' 单 (¥' + Number(item.revenue || 0).toFixed(2) + ')' : val + ' 单';
                        }}
                    },
                    noData: { text: '暂无销售数据' }
                });
            };
            chartRenderers['chart-products']();
        }

        function renderOverviewTab(siteData, productItems) {
            if (currentMode === 'day') {
                const hourLabels = siteData.hours || [];
                setCardNote('income-card-note', '24 小时分时');
                setCardNote('users-card-note', '24 小时分时');
                setCardNote('traffic-card-note', '24 小时分时');
                setCardNote('class-card-note', siteData.isLive ? '当前实时分布' : '当日快照');
                setCardNote('activity-card-note', siteData.isLive ? '当前实时状态' : '当日快照汇总');

                renderLineChart('chart-income', '分时收入 (¥)', hourLabels, siteData.income || [], '#206bc4', v => '¥' + Number(v || 0).toFixed(2), true, 'currency');
                renderLineChart('chart-users', '分时新增用户', hourLabels, siteData.newUsers || [], '#2fb344', v => Math.round(v) + ' 人', true, 'int');
                renderClassSnapshotBar('chart-class', siteData.classSnapshot || {});
                renderActivitySnapshotBar('chart-activity', siteData.activeUsers?.[0] || 0, siteData.checkinUsers?.[0] || 0);
                renderAreaChart('chart-traffic', '分时流量', hourLabels, siteData.trafficBytes || siteData.trafficGb || [], Boolean(siteData.trafficBytes), true);
            } else {
                const xLabels = currentMode === 'month' ? (siteData.dates || []) : (siteData.months || []);
                const scopeNote = currentMode === 'month' ? '按日统计' : '按月汇总';
                setCardNote('income-card-note', scopeNote);
                setCardNote('users-card-note', scopeNote);
                setCardNote('traffic-card-note', scopeNote);
                setCardNote('class-card-note', scopeNote);
                setCardNote('activity-card-note', '每日凌晨快照汇总（含今日实时）');

                renderLineChart('chart-income', '收入 (¥)', xLabels, siteData.income || [], '#206bc4', v => '¥' + Number(v || 0).toFixed(2), false, 'currency');
                renderLineChart('chart-users', '新增用户', xLabels, siteData.newUsers || [], '#2fb344', v => Math.round(v) + ' 人', false, 'int');
                renderClassLineChart('chart-class', xLabels, siteData.classSeries || {});
                renderDualLineChart('chart-activity', xLabels, [
                    { name: '活跃用户', data: siteData.activeUsers || [] },
                    { name: '签到人数', data: siteData.checkinUsers || [] },
                ], ['#206bc4', '#17a589']);
                renderAreaChart('chart-traffic', '流量', xLabels, siteData.trafficBytes || siteData.trafficGb || [], Boolean(siteData.trafficBytes), false);
            }

            renderProductSalesChart(productItems);
        }

        async function loadOverview(renderCharts = true) {
            const key = getPeriodKey();
            try {
                if (renderCharts) {
                    const [siteData, productItems] = await Promise.all([
                        fetch(`/admin/analytics/ajax?type=site_stats&${buildQuery()}`).then(r => r.json()),
                        fetch(`/admin/analytics/ajax?type=product_sales&${buildQuery()}`).then(r => r.json()),
                    ]);
                    cachedOverviewData = { key, siteData };
                    updateTopKpi(siteData);
                    renderOverviewTab(siteData, productItems);
                    loadedPeriod.overview = key;
                } else if (!cachedOverviewData || cachedOverviewData.key !== key) {
                    const siteData = await fetch(`/admin/analytics/ajax?type=site_stats&${buildQuery()}`).then(r => r.json());
                    cachedOverviewData = { key, siteData };
                    updateTopKpi(siteData);
                }
            } catch (err) {
                console.error('Error loading overview:', err);
            }
        }

        // ── Tab 2: 营收与转化 ────────────────────────────────────────────
        async function loadRevenueTab() {
            const key = getPeriodKey();
            try {
                const res = await fetch(`/admin/analytics/ajax?type=revenue_analysis&${buildQuery()}`).then(r => r.json());
                const s = res.summary || {};
                const mix = res.purchaseMix || {};
                const ar = res.autoRenew || {};

                document.getElementById('rev-arppu').textContent = '¥' + Number(s.arppu || 0).toFixed(2);
                document.getElementById('rev-orders').textContent = `${s.paidOrders || 0} 单 / ${s.paidUsers || 0} 人（总额 ¥${Number(s.totalRevenue || 0).toFixed(2)}）`;

                document.getElementById('rev-conv-rate').textContent = Number(s.regConversionRate || 0).toFixed(1) + '%';
                document.getElementById('rev-conv-detail').textContent = `新注册 ${s.newRegUsers || 0} 人，期内付费 ${s.newRegPaidUsers || 0} 人`;

                const totalMix = (mix.newCount || 0) + (mix.renewalCount || 0);
                const newPct = totalMix > 0 ? Math.round((mix.newCount || 0) / totalMix * 100) : 0;
                document.getElementById('rev-mix-ratio').textContent = `新购 ${newPct}% / 续费 ${totalMix > 0 ? 100 - newPct : 0}%`;
                document.getElementById('rev-mix-detail').textContent = `新购 ${mix.newCount || 0} 单 (¥${Number(mix.newRevenue || 0).toFixed(2)}) · 续费 ${mix.renewalCount || 0} 单 (¥${Number(mix.renewalRevenue || 0).toFixed(2)})`;

                const failedCnt = Number(ar.failedCount || 0);
                const failedEl = document.getElementById('rev-autorenew-failed');
                failedEl.textContent = failedCnt + ' 笔扣款失败';
                failedEl.className = 'h2 mb-1 ' + (failedCnt > 0 ? 'text-danger' : 'text-success');
                document.getElementById('rev-autorenew-enabled').textContent = `当前生效中自动续费订单：${ar.enabledCount || 0} 笔`;

                renderDonutChart('chart-gateways', (res.gateways || []).map(g => g.gateway), (res.gateways || []).map(g => g.amount), (res.gateways || []).map(g => g.count), '单');
                renderDonutChart('chart-order-types', (res.orderTypes || []).map(o => o.label), (res.orderTypes || []).map(o => o.revenue), (res.orderTypes || []).map(o => o.count), '单');
                renderDonutChart('chart-invoice-methods', (res.invoiceMethods || []).map(m => m.label), (res.invoiceMethods || []).map(m => m.amount), (res.invoiceMethods || []).map(m => m.count), '笔');

                document.getElementById('rev-coupon-summary').textContent = `用码 ${s.couponOrders || 0} 单 (¥${Number(s.couponRevenue || 0).toFixed(2)})`;
                const coupons = res.topCoupons || [];
                document.getElementById('tbl-coupons').innerHTML = coupons.length === 0
                    ? '<tr><td colspan="3" class="text-center text-secondary py-3">期间暂无优惠码订单</td></tr>'
                    : coupons.map(c => `<tr>
                        <td><code>${escHtml(c.code)}</code></td>
                        <td class="text-end">${Number(c.order_count || 0)} 单</td>
                        <td class="text-end">¥${Number(c.revenue || 0).toFixed(2)}</td>
                    </tr>`).join('');

                const failedOrders = ar.failedOrders || [];
                document.getElementById('tbl-autorenew-failed').innerHTML = failedOrders.length === 0
                    ? '<tr><td colspan="5" class="text-center text-secondary py-3">当前无扣款失败订单</td></tr>'
                    : failedOrders.map(o => `<tr>
                        <td><a href="/admin/user/${o.user_id}/edit">${escHtml(o.user_name)}</a><div class="text-secondary small">${escHtml(o.email)}</div></td>
                        <td><a href="/admin/order/${o.order_id}/view">${escHtml(o.product_name)}</a><div class="text-secondary small">#${o.order_id}</div></td>
                        <td class="text-end">¥${Number(o.price || 0).toFixed(2)}</td>
                        <td class="text-end text-danger">¥${Number(o.money || 0).toFixed(2)}</td>
                        <td class="text-end small">${escHtml(o.class_expire)}</td>
                    </tr>`).join('');

                loadedPeriod.revenue = key;
            } catch (err) {
                console.error('Error loading revenue tab:', err);
            }
        }

        // ── Tab 3: 流量与客户端 ──────────────────────────────────────────
        function renderHourlyChart() {
            const res = cachedTrafficData;
            if (!res) return;

            const isAvg = hourlyDisplayMode === 'avg';
            document.getElementById('btn-hourly-avg').classList.toggle('active', isAvg);
            document.getElementById('btn-hourly-avg').classList.toggle('btn-primary', isAvg);
            document.getElementById('btn-hourly-avg').classList.toggle('btn-outline-primary', !isAvg);
            document.getElementById('btn-hourly-total').classList.toggle('active', !isAvg);
            document.getElementById('btn-hourly-total').classList.toggle('btn-primary', !isAvg);
            document.getElementById('btn-hourly-total').classList.toggle('btn-outline-primary', isAvg);

            const avgBytesArr = Array.isArray(res.hourlyAvgBytes)
                ? res.hourlyAvgBytes.map(v => Math.max(0, Number(v) || 0))
                : (res.hourlyAvgGb || []).map(v => Math.max(0, Number(v) || 0) * 1073741824);
            const totBytesArr = Array.isArray(res.hourlyBytes)
                ? res.hourlyBytes.map(v => Math.max(0, Number(v) || 0))
                : (res.hourlyGb || []).map(v => Math.max(0, Number(v) || 0) * 1073741824);
            const peakAvgBytesVal = res.peakAvgBytes !== undefined ? Number(res.peakAvgBytes || 0) : Number(res.peakAvgGb || 0) * 1073741824;
            const avgDailyTotalBytesVal = res.avgDailyTotalBytes !== undefined ? Number(res.avgDailyTotalBytes || 0) : Number(res.avgDailyTotalGb || 0) * 1073741824;
            const peakBytesVal = res.peakBytes !== undefined ? Number(res.peakBytes || 0) : Number(res.peakGb || 0) * 1073741824;
            const totalBytesVal = res.totalBytes !== undefined ? Number(res.totalBytes || 0) : Number(res.totalGb || 0) * 1073741824;

            const days = Number(res.daysCount || 0);
            const peakBadge = document.getElementById('peak-hour-badge');
            if (days === 0) {
                peakBadge.textContent = '暂无峰值数据';
            } else if (currentMode === 'day') {
                const hStr = String(res.peakTotalHour ?? 0).padStart(2, '0') + ':00';
                peakBadge.textContent = `当日高峰 ${hStr} (${formatAnalyticsBytesAuto(peakBytesVal)}) · 当日总计 ${formatAnalyticsBytesAuto(totalBytesVal)}`;
            } else if (isAvg) {
                const hStr = String(res.peakHour ?? 0).padStart(2, '0') + ':00';
                peakBadge.textContent = `日均高峰 ${hStr} (${formatAnalyticsBytesAuto(peakAvgBytesVal)}/时) · 统计 ${days} 天（日均 ${formatAnalyticsBytesAuto(avgDailyTotalBytesVal)}/天）`;
            } else {
                const hStr = String(res.peakTotalHour ?? 0).padStart(2, '0') + ':00';
                peakBadge.textContent = `累计高峰 ${hStr} (${formatAnalyticsBytesAuto(peakBytesVal)}) · ${days} 天总计 ${formatAnalyticsBytesAuto(totalBytesVal)}`;
            }

            const srcNote = document.getElementById('hourly-source-note');
            srcNote.textContent = res.hasFallback ? '含近期日志补全' : '每日快照';

            const hourLabels = Array.from({ length: 24 }, (_, h) => String(h).padStart(2, '0') + ':00');
            const activeBytesArr = isAvg ? avgBytesArr : totBytesArr;

            renderZoomableChart('chart-hourly', hourLabels.length, slice => {
                const mobile = isMobileView();
                const slicedLabels = hourLabels.slice(slice.start, slice.end + 1);
                const slicedBytes = activeBytesArr.slice(slice.start, slice.end + 1);
                const scale = getAnalyticsSliceScale(slicedBytes);
                const seriesData = slicedBytes.map(b => Number((b / scale.divisor).toFixed(4)));

                return {
                    chart: { type: 'bar', fontFamily: 'inherit', height: mobile ? 250 : 300, parentHeightOffset: 0, toolbar: { show: false } },
                    plotOptions: { bar: { columnWidth: mobile ? '65%' : '60%', borderRadius: 2 } },
                    dataLabels: { enabled: false },
                    series: [{ name: isAvg ? '日均流量' : `累计流量 (${days}天)`, data: seriesData }],
                    colors: ['#f76707'],
                    grid: { strokeDashArray: 4, padding: { top: -15, right: mobile ? 6 : 0, left: mobile ? 2 : 10, bottom: 0 } },
                    xaxis: buildTimeXAxis(slicedLabels, true),
                    yaxis: buildTrafficAxisConfig(scale, mobile),
                    tooltip: {
                        theme: 'dark',
                        y: {
                            formatter: (v, opt) => {
                                const realIndex = slice.start + opt.dataPointIndex;
                                if (currentMode === 'day') {
                                    return `时段流量 ${formatAnalyticsBytesAuto(totBytesArr[realIndex])}`;
                                }
                                return `日均 ${formatAnalyticsBytesAuto(avgBytesArr[realIndex])}/时 · ${days}天累计 ${formatAnalyticsBytesAuto(totBytesArr[realIndex])}`;
                            }
                        }
                    },
                    noData: { text: '暂无分时流量数据' }
                };
            });
        }

        document.getElementById('btn-hourly-avg')?.addEventListener('click', () => {
            hourlyDisplayMode = 'avg';
            renderHourlyChart();
        });
        document.getElementById('btn-hourly-total')?.addEventListener('click', () => {
            hourlyDisplayMode = 'total';
            renderHourlyChart();
        });

        async function loadTrafficTab() {
            const key = getPeriodKey();
            try {
                const res = await fetch(`/admin/analytics/ajax?type=traffic_clients&${buildQuery()}`).then(r => r.json());
                const nodeRes = await fetch(`/admin/analytics/ajax?type=node_retention&${buildQuery()}`).then(r => r.json());

                cachedTrafficData = res;
                renderHourlyChart();

                const clients = res.clients || [];
                renderDonutChart('chart-clients', clients.map(c => c.name), clients.map(c => c.count), null, '人次', false);

                const ns = nodeRes.nodeStats || {};
                const sum = ns.summary || {};
                document.getElementById('node-summary-badges').innerHTML = `
                    <span class="badge bg-green-lt">在线 ${sum.onlineNodes || 0}/${sum.totalNodes || 0}</span>
                    <span class="badge bg-blue-lt">在线连接 ${sum.totalOnlineUsers || 0}</span>
                    <span class="badge bg-orange-lt">近限额(≥80%) ${sum.nearLimitCount || 0}</span>
                    <span class="badge bg-secondary-lt">闲置零流量 ${sum.idleNodesCount || 0}</span>
                `;

                const protocols = ns.protocols || [];
                renderDonutChart('chart-protocols', protocols.map(p => p.protocol), protocols.map(p => p.used_gb), protocols.map(p => p.nodes), '节点', false, ' GB');

                const nodes = ns.nodes || [];
                document.getElementById('tbl-nodes').innerHTML = nodes.length === 0
                    ? '<tr><td colspan="5" class="text-center text-secondary py-3">暂无启用节点</td></tr>'
                    : nodes.map(n => {
                        const dot = n.online_status === 1 ? 'bg-green' : (n.online_status === 0 ? 'bg-orange' : 'bg-red');
                        const pct = n.usage_percent;
                        const barCls = pct !== null && pct >= 90 ? 'bg-red' : (pct !== null && pct >= 80 ? 'bg-orange' : 'bg-blue');
                        const pctHtml = pct === null
                            ? '<span class="text-secondary small">不限额</span>'
                            : `<div class="d-flex align-items-center gap-2"><div class="progress progress-sm flex-fill"><div class="progress-bar ${barCls}" style="width:${Math.min(100, pct)}%"></div></div><span class="small">${pct}%</span></div>`;
                        return `<tr>
                            <td><span class="status-dot ${dot} me-1"></span><a href="/admin/node/${n.id}/edit">${escHtml(n.name)}</a></td>
                            <td><span class="badge bg-blue-lt">${escHtml(n.protocol)}</span></td>
                            <td class="text-end">${n.online_user}</td>
                            <td class="text-end text-nowrap">${Number(n.used_gb).toFixed(2)} / ${n.limit_gb > 0 ? Number(n.limit_gb).toFixed(0) + ' GB' : '∞'}</td>
                            <td>${pctHtml}</td>
                        </tr>`;
                    }).join('');

                loadedPeriod.traffic = key;
                loadedPeriod.retention = key; // node_retention returns both node & retention data
                renderRetentionData(nodeRes);
            } catch (err) {
                console.error('Error loading traffic tab:', err);
            }
        }

        // ── Tab 4: 留存与推广 ────────────────────────────────────────────
        function renderRetentionData(nodeRes) {
            const r = nodeRes.retention || {};
            const ref = nodeRes.referrals || {};
            const rs = ref.summary || {};

            document.getElementById('ret-expiring-7d').textContent = (r.expiring7DaysCount || 0) + ' 人';
            document.getElementById('ret-expiring-no-renew').textContent = `其中 ${r.expiringNoAutoRenewCount || 0} 人未开启自动续费`;
            document.getElementById('ret-silent-paid').textContent = (r.silentPaidCount || 0) + ' 人';
            document.getElementById('ret-ref-sales').textContent = '¥' + Number(rs.totalSales || 0).toFixed(2);
            document.getElementById('ret-ref-detail').textContent = `${rs.orderCount || 0} 单 (${rs.invitedBuyers || 0} 人)，返利支出 ¥${Number(rs.totalReward || 0).toFixed(2)}`;

            const expUsers = r.expiringUsers || [];
            document.getElementById('tbl-expiring-users').innerHTML = expUsers.length === 0
                ? '<tr><td colspan="4" class="text-center text-secondary py-3">未来 7 天暂无未续费到期用户</td></tr>'
                : expUsers.map(u => `<tr>
                    <td><a href="/admin/user/${u.id}/edit">${escHtml(u.user_name)}</a><div class="text-secondary small">${escHtml(u.email)}</div></td>
                    <td><span class="badge bg-azure-lt">Lv.${u.class}</span></td>
                    <td class="small text-nowrap">${escHtml(u.class_expire)}</td>
                    <td class="text-end small">${u.last_use_days === null ? '从未' : u.last_use_days + ' 天前'}</td>
                </tr>`).join('');

            const refs = ref.topReferrers || [];
            document.getElementById('tbl-referrers').innerHTML = refs.length === 0
                ? '<tr><td colspan="4" class="text-center text-secondary py-3">期间暂无邀请返利记录</td></tr>'
                : refs.map(rf => `<tr>
                    <td><a href="/admin/user/${rf.ref_by}/edit">${escHtml(rf.user_name)}</a><div class="text-secondary small">${escHtml(rf.email)}</div></td>
                    <td class="text-end">${rf.order_count} 单 / ${rf.invited_buyers} 人</td>
                    <td class="text-end">¥${Number(rf.total_sales || 0).toFixed(2)}</td>
                    <td class="text-end text-success">¥${Number(rf.total_reward || 0).toFixed(2)}</td>
                </tr>`).join('');
        }

        async function loadRetentionTab() {
            const key = getPeriodKey();
            try {
                const nodeRes = await fetch(`/admin/analytics/ajax?type=node_retention&${buildQuery()}`).then(r => r.json());
                renderRetentionData(nodeRes);
                loadedPeriod.retention = key;
            } catch (err) {
                console.error('Error loading retention tab:', err);
            }
        }

        // ── 切换控制 & 标签懒加载 ────────────────────────────────────────
        function loadActiveTab() {
            const key = getPeriodKey();
            if (activeTab === 'overview') {
                if (loadedPeriod.overview !== key) loadOverview(true);
                return;
            }
            // 其他 Tab 时也保证顶部全局 KPI 随时间同步
            loadOverview(false);
            if (activeTab === 'revenue' && loadedPeriod.revenue !== key) loadRevenueTab();
            if (activeTab === 'traffic' && loadedPeriod.traffic !== key) loadTrafficTab();
            if (activeTab === 'retention' && loadedPeriod.retention !== key) loadRetentionTab();
        }

        function reloadAll() {
            Object.keys(loadedPeriod).forEach(k => { loadedPeriod[k] = ''; });
            cachedOverviewData = null;
            clearAllZoomSlices();
            loadActiveTab();
        }

        function switchMode(mode) {
            currentMode = mode;
            const isDay   = mode === 'day';
            const isMonth = mode === 'month';
            const isYear  = mode === 'year';
            document.getElementById('btn-day').classList.toggle('active', isDay);
            document.getElementById('btn-day').classList.toggle('btn-primary', isDay);
            document.getElementById('btn-day').classList.toggle('btn-outline-primary', !isDay);
            document.getElementById('btn-month').classList.toggle('active', isMonth);
            document.getElementById('btn-month').classList.toggle('btn-primary', isMonth);
            document.getElementById('btn-month').classList.toggle('btn-outline-primary', !isMonth);
            document.getElementById('btn-year').classList.toggle('active', isYear);
            document.getElementById('btn-year').classList.toggle('btn-primary', isYear);
            document.getElementById('btn-year').classList.toggle('btn-outline-primary', !isYear);
            document.getElementById('day-controls').classList.toggle('d-none', !isDay);
            document.getElementById('month-controls').classList.toggle('d-none', !isMonth);
            document.getElementById('year-controls').classList.toggle('d-none', !isYear);
            syncShortcutHighlights();
            reloadAll();
        }

        document.getElementById('btn-day').addEventListener('click', () => switchMode('day'));
        document.getElementById('btn-month').addEventListener('click', () => switchMode('month'));
        document.getElementById('btn-year').addEventListener('click', () => switchMode('year'));

        document.querySelectorAll('#analytics-tabs [data-bs-toggle="tab"]').forEach(tabEl => {
            tabEl.addEventListener('shown.bs.tab', e => {
                activeTab = e.target.dataset.tab || 'overview';
                loadActiveTab();
                refreshVisibleChartsTheme(false);
            });
        });

        // ── 图表渲染函数 ─────────────────────────────────────────────────
        function isMobileView() {
            return window.innerWidth < 768;
        }

        function buildTimeXAxis(labels, forceAll = false) {
            const mobile = isMobileView();
            const labelCfg = (forceAll && !mobile)
                ? { style: { fontSize: '11px' }, rotate: -45, rotateAlways: true, hideOverlappingLabels: false }
                : { style: { fontSize: mobile ? '10px' : '12px' }, rotate: -45, hideOverlappingLabels: true };
            return {
                categories: labels,
                tickAmount: mobile && labels.length > 8 ? 6 : undefined,
                labels: labelCfg,
                tooltip: { enabled: false }
            };
        }

        function renderLineChart(id, name, labels, data, color = '#206bc4', formatter = v => '¥' + Number(v || 0).toFixed(2), forceAllXLabels = false, axisMode = 'currency') {
            const safeLabels = Array.isArray(labels) ? labels : [];
            const safeData = Array.isArray(data) ? data : [];
            renderZoomableChart(id, safeLabels.length, slice => {
                const mobile = isMobileView();
                const slicedLabels = safeLabels.slice(slice.start, slice.end + 1);
                const slicedData = safeData.slice(slice.start, slice.end + 1);
                const yaxis = axisMode === 'int'
                    ? buildIntAxisConfig(slicedData, mobile, v => Math.round(v))
                    : buildCurrencyAxisConfig(slicedData, mobile, formatter);
                return {
                    chart: { type: 'line', fontFamily: 'inherit', height: mobile ? 250 : 300, parentHeightOffset: 0, toolbar: { show: false } },
                    stroke: { curve: 'smooth', width: 2 },
                    grid: { strokeDashArray: 4, padding: { top: -15, right: mobile ? 6 : 0, left: mobile ? 2 : 10, bottom: 0 } },
                    series: [{ name, data: slicedData }],
                    colors: [color],
                    xaxis: buildTimeXAxis(slicedLabels, forceAllXLabels),
                    yaxis,
                    tooltip: { theme: 'dark', y: { formatter } },
                    noData: { text: '暂无数据' }
                };
            }, 2);
        }

        function renderDualLineChart(id, labels, series, colors) {
            const safeLabels = Array.isArray(labels) ? labels : [];
            const safeSeries = Array.isArray(series) ? series : [];
            renderZoomableChart(id, safeLabels.length, slice => {
                const mobile = isMobileView();
                const slicedLabels = safeLabels.slice(slice.start, slice.end + 1);
                const slicedSeries = safeSeries.map(s => ({
                    name: s.name,
                    data: Array.isArray(s.data) ? s.data.slice(slice.start, slice.end + 1) : []
                }));
                const allValues = slicedSeries.flatMap(s => s.data);
                return {
                    chart: { type: 'line', fontFamily: 'inherit', height: mobile ? 250 : 300, parentHeightOffset: 0, toolbar: { show: false } },
                    stroke: { curve: 'smooth', width: 2 },
                    grid: { strokeDashArray: 4, padding: { top: -15, right: mobile ? 6 : 0, left: mobile ? 2 : 10, bottom: 0 } },
                    series: slicedSeries,
                    colors,
                    xaxis: buildTimeXAxis(slicedLabels, false),
                    yaxis: buildIntAxisConfig(allValues, mobile, v => Math.round(v)),
                    tooltip: { theme: 'dark', y: { formatter: v => Math.round(v) + ' 人' } },
                    legend: { position: 'top', horizontalAlign: mobile ? 'left' : 'right' },
                    noData: { text: '暂无数据' }
                };
            }, 2);
        }

        function renderAreaChart(id, name, labels, data, isBytes = false, forceAllXLabels = false) {
            const safeLabels = Array.isArray(labels) ? labels : [];
            const rawBytes = (Array.isArray(data) ? data : []).map(v => {
                const n = Math.max(0, Number(v) || 0);
                return isBytes ? n : n * 1073741824;
            });
            renderZoomableChart(id, safeLabels.length, slice => {
                const mobile = isMobileView();
                const slicedLabels = safeLabels.slice(slice.start, slice.end + 1);
                const slicedBytes = rawBytes.slice(slice.start, slice.end + 1);
                const scale = getAnalyticsSliceScale(slicedBytes);
                const seriesData = slicedBytes.map(b => Number((b / scale.divisor).toFixed(4)));
                return {
                    chart: { type: 'area', fontFamily: 'inherit', height: mobile ? 250 : 300, parentHeightOffset: 0, toolbar: { show: false } },
                    stroke: { curve: 'smooth', width: 2 },
                    fill: { type: 'gradient', gradient: { shadeIntensity: 1, opacityFrom: 0.45, opacityTo: 0.05, stops: [0, 90, 100] } },
                    grid: { strokeDashArray: 4, padding: { top: -15, right: mobile ? 6 : 0, left: mobile ? 2 : 10, bottom: 0 } },
                    series: [{ name, data: seriesData }],
                    colors: ['#f76707'],
                    xaxis: buildTimeXAxis(slicedLabels, forceAllXLabels),
                    yaxis: buildTrafficAxisConfig(scale, mobile),
                    tooltip: {
                        theme: 'dark',
                        y: {
                            formatter: (v, opt) => {
                                const realIdx = slice.start + opt.dataPointIndex;
                                return formatAnalyticsBytesAuto(rawBytes[realIdx] ?? 0);
                            }
                        }
                    },
                    noData: { text: '暂无数据' }
                };
            }, 2);
        }

        function renderClassLineChart(id, labels, classSeries) {
            const safeLabels = Array.isArray(labels) ? labels : [];
            const sorted = Object.keys(classSeries || {}).sort((a, b) => Number(a) - Number(b));
            renderZoomableChart(id, safeLabels.length, slice => {
                const mobile = isMobileView();
                const slicedLabels = safeLabels.slice(slice.start, slice.end + 1);
                const slicedSeries = sorted.map(cls => ({
                    name: '等级 ' + cls,
                    data: Array.isArray(classSeries[cls]) ? classSeries[cls].slice(slice.start, slice.end + 1) : []
                }));
                const allValues = slicedSeries.flatMap(s => s.data);
                return {
                    chart: { type: 'line', fontFamily: 'inherit', height: mobile ? 280 : 350, parentHeightOffset: 0, toolbar: { show: false } },
                    stroke: { curve: 'smooth', width: 2 },
                    dataLabels: { enabled: false },
                    series: slicedSeries,
                    colors: sorted.map(cls => classColor(cls)),
                    grid: { strokeDashArray: 4, padding: { top: -15, right: mobile ? 6 : 0, left: mobile ? 2 : 10, bottom: 0 } },
                    xaxis: buildTimeXAxis(slicedLabels, false),
                    yaxis: buildIntAxisConfig(allValues, mobile, v => Math.round(v)),
                    tooltip: { theme: 'dark', y: { formatter: v => Math.round(v) + ' 人' } },
                    legend: { position: 'top', horizontalAlign: mobile ? 'left' : 'right' },
                    noData: { text: '暂无数据' }
                };
            }, 2);
        }

        function renderClassSnapshotBar(id, snapshot) {
            const sorted = Object.keys(snapshot || {}).sort((a, b) => Number(a) - Number(b));
            const labels = sorted.map(cls => '等级 ' + cls);
            const values = sorted.map(cls => Number(snapshot[cls] || 0));
            chartRenderers[id] = () => {
                const mobile = isMobileView();
                destroyAndRender(id, {
                    chart: { type: 'bar', fontFamily: 'inherit', height: mobile ? 280 : 350, parentHeightOffset: 0, toolbar: { show: false } },
                    plotOptions: { bar: { columnWidth: '45%', borderRadius: 4, distributed: true } },
                    dataLabels: {
                        enabled: true,
                        formatter: v => (Number(v) > 0 ? Math.round(v) + ' 人' : ''),
                        dropShadow: { enabled: true, top: 0, left: 0, blur: 2, opacity: 0.45 }
                    },
                    series: [{ name: '用户数', data: values }],
                    colors: sorted.map(cls => classColor(cls)),
                    grid: { strokeDashArray: 4, padding: { top: -15, right: mobile ? 6 : 0, left: mobile ? 2 : 10, bottom: 0 } },
                    xaxis: { categories: labels, labels: { style: { fontSize: mobile ? '10px' : '12px' } }, tooltip: { enabled: false } },
                    yaxis: buildIntAxisConfig(values, mobile, v => Math.round(v)),
                    legend: { show: false },
                    tooltip: { theme: 'dark', y: { formatter: v => Math.round(v) + ' 人' } },
                    noData: { text: '暂无等级分布快照' }
                });
            };
            chartRenderers[id]();
        }

        function renderActivitySnapshotBar(id, activeCount, checkinCount) {
            const values = [Number(activeCount || 0), Number(checkinCount || 0)];
            chartRenderers[id] = () => {
                const mobile = isMobileView();
                destroyAndRender(id, {
                    chart: { type: 'bar', fontFamily: 'inherit', height: mobile ? 250 : 300, parentHeightOffset: 0, toolbar: { show: false } },
                    plotOptions: { bar: { columnWidth: '35%', borderRadius: 4, distributed: true } },
                    dataLabels: {
                        enabled: true,
                        formatter: v => (Number(v) > 0 ? Math.round(v) + ' 人' : ''),
                        dropShadow: { enabled: true, top: 0, left: 0, blur: 2, opacity: 0.45 }
                    },
                    series: [{ name: '人数', data: values }],
                    colors: ['#206bc4', '#17a589'],
                    grid: { strokeDashArray: 4, padding: { top: -15, right: mobile ? 6 : 0, left: mobile ? 2 : 10, bottom: 0 } },
                    xaxis: { categories: ['活跃用户', '当日签到'], labels: { style: { fontSize: mobile ? '11px' : '12px' } }, tooltip: { enabled: false } },
                    yaxis: buildIntAxisConfig(values, mobile, v => Math.round(v)),
                    legend: { show: false },
                    tooltip: { theme: 'dark', y: { formatter: v => Math.round(v) + ' 人' } },
                    noData: { text: '暂无活跃签到数据' }
                });
            };
            chartRenderers[id]();
        }

        function renderDonutChart(id, labels, values, extraCounts = null, countUnit = '单', isCurrency = true, suffix = '') {
            const total = (values || []).reduce((a, b) => a + Number(b || 0), 0);
            const hasData = (values || []).length > 0 && total > 0;
            destroyAndRender(id, {
                chart: { type: 'donut', fontFamily: 'inherit', height: 280, parentHeightOffset: 0 },
                series: hasData ? values : [],
                labels: hasData ? labels : [],
                colors: ['#206bc4', '#2fb344', '#f76707', '#ae3ec9', '#17a589', '#fab005', '#d63939', '#4263eb', '#6c757d'],
                legend: { position: 'bottom' },
                dataLabels: { enabled: true },
                tooltip: {
                    theme: 'dark',
                    y: {
                        formatter: (v, opt) => {
                            const main = isCurrency
                                ? '¥' + Number(v || 0).toFixed(2)
                                : (suffix ? Number(v || 0).toFixed(2) + suffix : Math.round(v) + ' ' + countUnit);
                            if (extraCounts && extraCounts[opt.seriesIndex] !== undefined) {
                                return `${main} (${extraCounts[opt.seriesIndex]} ${countUnit})`;
                            }
                            return main;
                        }
                    }
                },
                noData: { text: '暂无数据' }
            });
        }

        // ── 响应式断点切换重绘图表 ───────────────────────────────────────
        let lastMobileState = isMobileView();
        let resizeTimer = null;
        window.addEventListener('resize', () => {
            clearTimeout(resizeTimer);
            resizeTimer = setTimeout(() => {
                const nowMobile = isMobileView();
                if (nowMobile !== lastMobileState) {
                    lastMobileState = nowMobile;
                    refreshVisibleChartsTheme(false);
                }
            }, 200);
        });

        // ── 暗色/浅色主题切换重绘图表 ────────────────────────────────────
        if (typeof MutationObserver === 'function') {
            const themeObserver = new MutationObserver(() => {
                refreshVisibleChartsTheme(true);
            });
            themeObserver.observe(document.documentElement, { attributes: true, attributeFilter: ['data-bs-theme'] });
            themeObserver.observe(document.body, { attributes: true, attributeFilter: ['data-bs-theme'] });
        }

        // ── 初始化 ───────────────────────────────────────────────────────
        if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', reloadAll);
        } else {
            reloadAll();
        }
        {/literal}
    </script>

    {include file='admin/footer.tpl'}
