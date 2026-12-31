{include file='admin/header.tpl' page_title='运营分析' page_section='运营' page_subtitle='站点运营状态与多维趋势分析'}

{literal}
<style>
    .analytics-toolbar {
        display: flex;
        align-items: center;
        gap: 0.75rem 1.25rem;
        flex-wrap: wrap;
    }

    .analytics-mode-group {
        order: 1;
    }

    .analytics-period-controls {
        order: 2;
    }

    .analytics-kpi-grid {
        order: 3;
        margin-left: auto;
        display: flex;
        align-items: center;
        flex-wrap: wrap;
        gap: 0.65rem 1.25rem;
    }

    .analytics-export-wrap {
        order: 4;
    }

    .analytics-kpi-item {
        display: flex;
        align-items: baseline;
        flex-wrap: wrap;
        gap: 0.2rem 0.35rem;
    }

    .analytics-kpi-label {
        font-size: 0.8125rem;
        color: var(--tblr-secondary-color, #6c7a91);
    }

    .analytics-kpi-value {
        font-weight: 600;
    }

    .analytics-kpi-sub {
        font-size: 0.75rem;
        color: var(--tblr-secondary-color, #6c7a91);
        line-height: 1.35;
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
        .page-header {
            margin-top: 0.75rem;
            margin-bottom: 0;
        }

        .page-header .page-pretitle {
            margin-top: 0.25rem !important;
            margin-bottom: 0 !important;
        }

        .analytics-toolbar {
            gap: 0.625rem 0.75rem;
        }

        .analytics-mode-group {
            order: 1;
        }

        .analytics-export-wrap {
            order: 2;
            margin-left: auto;
        }

        .analytics-period-controls {
            order: 3;
            width: 100%;
            gap: 0.375rem !important;
        }

        .analytics-kpi-grid {
            order: 4;
            width: 100%;
            margin-left: 0 !important;
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 0.5rem;
            padding-top: 0.625rem;
            border-top: 1px solid var(--tblr-border-color-translucent, rgba(0, 0, 0, 0.08));
        }

        .analytics-kpi-item {
            display: flex;
            flex-direction: column;
            align-items: flex-start;
            justify-content: flex-start;
            gap: 0.15rem;
            min-width: 0;
            padding: 0.5rem 0.625rem;
            border-radius: 6px;
            background: var(--tblr-bg-surface-secondary, rgba(98, 105, 118, 0.06));
        }

        [data-bs-theme="dark"] .analytics-kpi-item {
            background: rgba(255, 255, 255, 0.04);
        }

        .analytics-kpi-item--income {
            grid-column: 1 / -1;
            flex-direction: row;
            flex-wrap: wrap;
            align-items: center;
            gap: 0.25rem 0.45rem;
        }

        .analytics-kpi-label,
        .analytics-kpi-value,
        .analytics-kpi-sub {
            margin: 0 !important;
            max-width: 100%;
            overflow-wrap: anywhere;
        }

        .analytics-kpi-label {
            font-size: 0.75rem;
            line-height: 1.3;
        }

        .analytics-kpi-value {
            font-size: 0.95rem;
            line-height: 1.25;
        }

        .analytics-kpi-sub {
            font-size: 0.72rem;
            line-height: 1.3;
        }

        #analytics-tabs {
            flex-wrap: nowrap;
            overflow-x: auto;
            overflow-y: hidden;
            -webkit-overflow-scrolling: touch;
            scrollbar-width: none;
            scroll-snap-type: x proximity;
        }

        #analytics-tabs::-webkit-scrollbar {
            display: none;
        }

        #analytics-tabs .nav-link {
            padding: 0.5rem 0.75rem;
            font-size: 0.85rem;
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
            flex-wrap: wrap;
            gap: 0.375rem;
            justify-content: flex-start;
        }

        .tab-content .card-body {
            padding: 0.875rem;
        }

        #day-picker-panel,
        #month-picker-panel,
        #year-picker-panel {
            min-width: min(260px, calc(100vw - 2rem)) !important;
            max-width: calc(100vw - 2rem);
        }
    }

    @media (max-width: 575.98px) {
        .page-body .card-header .btn-group {
            flex-wrap: wrap;
            max-width: 100%;
        }

        .page-body .card-header .btn-group .btn {
            padding: 0.22rem 0.48rem;
            font-size: 0.75rem;
        }

        .badge-wrap {
            font-size: 0.72rem;
            line-height: 1.35;
        }
    }
</style>
{/literal}

<div class="page-wrapper">
    <div class="container-xl next-page-header-moved">
        <div class="page-header d-print-none next-page-header-moved">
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

            <!-- 系统定时任务与邮件队列健康告警（仅异常时展示） -->
            <div class="alert alert-warning mb-3 d-none" role="alert" id="analytics-health-alert">
                <div class="d-flex align-items-center gap-2 flex-wrap">
                    <i class="ti ti-alert-triangle icon alert-icon"></i>
                    <div class="flex-fill small" id="analytics-health-text"></div>
                    <a href="/admin/system" class="btn btn-sm btn-warning">查看系统状态</a>
                </div>
            </div>

            <!-- 接口请求错误提示（仅失败时展示） -->
            <div class="alert alert-danger mb-3 d-none" role="alert" id="analytics-error-alert">
                <div class="d-flex align-items-center gap-2 flex-wrap">
                    <i class="ti ti-alert-circle icon alert-icon"></i>
                    <div class="flex-fill small" id="analytics-error-text"></div>
                    <button type="button" class="btn btn-sm btn-danger" id="btn-retry-analytics">重试</button>
                </div>
            </div>

            <!-- 全局时间维度切换器 + 核心 KPI 摘要 -->
            <div class="card mb-3">
                <div class="card-body py-2 py-md-2">
                    <div class="analytics-toolbar">
                        <div class="btn-group btn-group-sm analytics-mode-group" role="group" aria-label="时间维度">
                            <button type="button" class="btn btn-outline-primary" id="btn-day">日</button>
                            <button type="button" class="btn btn-primary active" id="btn-month">月</button>
                            <button type="button" class="btn btn-outline-primary" id="btn-year">年</button>
                        </div>

                        <!-- 日视图：按某天查看 -->
                        <div id="day-controls" class="d-flex align-items-center gap-2 flex-wrap analytics-period-controls d-none">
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
                        <div id="month-controls" class="d-flex align-items-center gap-2 flex-wrap analytics-period-controls">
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
                        <div id="year-controls" class="d-flex align-items-center gap-2 flex-wrap analytics-period-controls d-none">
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

                        <!-- 导出按钮（桌面居最右，手机紧邻 日/月/年 切换器） -->
                        <div class="analytics-export-wrap d-flex align-items-center gap-2">
                            <span class="badge bg-blue-lt d-none align-items-center gap-1" id="analytics-loading-badge">
                                <span class="spinner-border spinner-border-sm" role="status" aria-hidden="true" style="width:0.75rem;height:0.75rem;"></span>加载中
                            </span>
                            <button type="button" class="btn btn-sm btn-outline-secondary" id="btn-export-csv" title="导出当前周期报表 CSV">
                                <i class="ti ti-download icon me-1"></i>导出 CSV
                            </button>
                        </div>

                        <!-- 右侧 KPI 摘要 -->
                        <div class="analytics-kpi-grid">
                            <div class="analytics-kpi-item analytics-kpi-item--income">
                                <span class="analytics-kpi-label">期间流水</span>
                                <span class="analytics-kpi-value" id="kpi-income">—</span>
                                <span class="badge d-none" id="kpi-income-diff"></span>
                                <span class="analytics-kpi-sub d-none" id="kpi-refund-note"></span>
                            </div>
                            <div class="analytics-kpi-item">
                                <span class="analytics-kpi-label">期间流量</span>
                                <span class="analytics-kpi-value" id="kpi-traffic">—</span>
                                <span class="analytics-kpi-sub d-none" id="kpi-billed-note"></span>
                            </div>
                            <div class="analytics-kpi-item">
                                <span class="analytics-kpi-label" id="kpi-active-label">活跃 / 连接DAU</span>
                                <span class="analytics-kpi-value" id="kpi-active">—</span>
                            </div>
                            <div class="analytics-kpi-item">
                                <span class="analytics-kpi-label">新增用户</span>
                                <span class="analytics-kpi-value" id="kpi-users">—</span>
                            </div>
                            <div class="analytics-kpi-item">
                                <span class="analytics-kpi-label">期间签到</span>
                                <span class="analytics-kpi-value" id="kpi-checkin">—</span>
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
                <li class="nav-item" role="presentation">
                    <a href="#tab-security" class="nav-link" data-bs-toggle="tab" data-tab="security" role="tab">
                        <i class="ti ti-shield-check icon me-1"></i>安全与工单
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
                                    <div class="subheader">套餐消费额 / 客单价 (去充值重算)</div>
                                    <div class="h2 mb-1" id="rev-arppu">—</div>
                                    <div class="text-secondary small" id="rev-orders">—</div>
                                    <div class="text-secondary small" id="rev-cash-note">—</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">新注册转化 &amp; 下单付款率</div>
                                    <div class="h2 mb-1" id="rev-conv-rate">—</div>
                                    <div class="text-secondary small" id="rev-conv-detail">—</div>
                                    <div class="text-secondary small" id="rev-funnel-detail">—</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">新购 vs 复购续费 (不含充值)</div>
                                    <div class="h2 mb-1" id="rev-mix-ratio">—</div>
                                    <div class="text-secondary small" id="rev-mix-detail">—</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">站内待核销余额 &amp; 自动续费</div>
                                    <div class="h2 mb-1" id="rev-balance-total">—</div>
                                    <div class="text-secondary small" id="rev-balance-flow">—</div>
                                    <div class="small mt-1" id="rev-autorenew-failed">—</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-4">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">支付网关占比与成功率</h3>
                                    <div class="card-actions text-secondary small" id="gateway-success-summary"></div>
                                </div>
                                <div class="card-body">
                                    <div id="chart-gateways" style="min-height: 280px;"></div>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-4">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">套餐 / 商品收入构成</h3>
                                    <div class="card-actions">
                                        <div class="btn-group btn-group-sm" role="group">
                                            <button type="button" class="btn btn-primary active" id="btn-rev-cycle">周期</button>
                                            <button type="button" class="btn btn-outline-primary" id="btn-rev-group">档位</button>
                                            <button type="button" class="btn btn-outline-primary" id="btn-rev-type">类型</button>
                                        </div>
                                    </div>
                                </div>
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
                        <div class="col-12 col-lg-6">
                            <div class="card">
                                <div class="card-header"><h3 class="card-title">注册渠道转化 (邮箱 vs OAuth)</h3></div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead>
                                            <tr>
                                                <th>渠道</th>
                                                <th class="text-end">期间注册</th>
                                                <th class="text-end">期内付费</th>
                                                <th class="text-end">转化率</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tbl-reg-channels">
                                            <tr><td colspan="4" class="text-center text-secondary py-3">加载中...</td></tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-6">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">支付网关成功率与余额流向</h3>
                                    <div class="card-actions text-secondary small" id="rev-balance-breakdown"></div>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead>
                                            <tr>
                                                <th>支付网关</th>
                                                <th class="text-end">发起 / 成功</th>
                                                <th class="text-end">成功率</th>
                                                <th class="text-end">净收金额</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tbl-gateway-funnel">
                                            <tr><td colspan="4" class="text-center text-secondary py-3">加载中...</td></tr>
                                        </tbody>
                                    </table>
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
                                    <h3 class="card-title">自动续费扣款失败待挽回</h3>
                                    <div class="card-actions d-flex align-items-center gap-2">
                                        <span class="text-secondary small" id="rev-autorenew-enabled"></span>
                                        <button type="button" class="btn btn-sm btn-outline-secondary d-none" id="btn-toggle-failed-orders">展开全部</button>
                                    </div>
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
                                        <div class="btn-group btn-group-sm" role="group" id="hourly-mode-group">
                                            <button type="button" class="btn btn-primary active" id="btn-hourly-avg">日均</button>
                                            <button type="button" class="btn btn-outline-primary" id="btn-hourly-total">累计</button>
                                        </div>
                                        <span class="text-secondary small" id="hourly-source-note"></span>
                                        <span class="badge bg-blue-lt badge-wrap" id="traffic-rate-badge"></span>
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
                                    <h3 class="card-title">订阅端分布</h3>
                                    <div class="card-actions d-flex align-items-center gap-1 flex-wrap">
                                        <div class="btn-group btn-group-sm" role="group">
                                            <button type="button" class="btn btn-primary active" id="btn-client-dim-app">客户端</button>
                                            <button type="button" class="btn btn-outline-primary" id="btn-client-dim-os">系统</button>
                                        </div>
                                        <div class="btn-group btn-group-sm" role="group">
                                            <button type="button" class="btn btn-primary active" id="btn-client-dedup-period">去重</button>
                                            <button type="button" class="btn btn-outline-primary" id="btn-client-dedup-daily">人次</button>
                                        </div>
                                        <button type="button" class="btn btn-sm btn-outline-secondary d-none" id="btn-toggle-unknown-ua">未知UA</button>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <div class="text-secondary small mb-2" id="client-dedup-note"></div>
                                    <div id="chart-clients" style="min-height: 280px;"></div>
                                    <div id="wrap-unknown-uas" class="mt-2 pt-2 border-top d-none">
                                        <div class="small fw-semibold mb-1">未匹配规则 UA Top 10</div>
                                        <div class="table-responsive">
                                            <table class="table table-sm table-vcenter mb-0">
                                                <thead><tr><th>User-Agent</th><th class="text-end">人/次</th></tr></thead>
                                                <tbody id="tbl-unknown-uas"></tbody>
                                            </table>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-6">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">期间流量消耗 Top 20 用户</h3>
                                    <div class="card-actions text-secondary small" id="top-traffic-note"></div>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead>
                                            <tr>
                                                <th>用户</th>
                                                <th>等级</th>
                                                <th class="text-end">实际消耗</th>
                                                <th class="text-end">计费扣除</th>
                                                <th class="text-end">总额度占用</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tbl-top-traffic-users">
                                            <tr><td colspan="5" class="text-center text-secondary py-3">加载中...</td></tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-6">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">各等级人均用流与带宽单价评估</h3>
                                    <div class="card-actions text-secondary small" id="class-eff-note"></div>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead>
                                            <tr>
                                                <th>等级</th>
                                                <th class="text-end">总 / 活跃</th>
                                                <th class="text-end">人均实际 / 计费</th>
                                                <th class="text-end">期间营收</th>
                                                <th class="text-end">营收/GB</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tbl-class-efficiency">
                                            <tr><td colspan="5" class="text-center text-secondary py-3">加载中...</td></tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-4">
                            <div class="card mb-3">
                                <div class="card-header"><h3 class="card-title">节点协议流量占比（当前周期）</h3></div>
                                <div class="card-body">
                                    <div id="chart-protocols" style="min-height: 260px;"></div>
                                </div>
                            </div>
                            <div class="card">
                                <div class="card-header"><h3 class="card-title">按节点分组负载汇总</h3></div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead>
                                            <tr>
                                                <th>分组</th>
                                                <th class="text-end">在线/总数</th>
                                                <th class="text-end">被墙</th>
                                                <th class="text-end">连接</th>
                                                <th class="text-end">流量</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tbl-node-groups">
                                            <tr><td colspan="5" class="text-center text-secondary py-3">加载中...</td></tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-8">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">当前计费周期节点流量负载</h3>
                                    <div class="card-actions d-flex align-items-center gap-2 flex-wrap">
                                        <div class="d-flex align-items-center gap-1 flex-wrap" id="node-summary-badges"></div>
                                        <div class="btn-group btn-group-sm" role="group" aria-label="节点筛选">
                                            <button type="button" class="btn btn-primary active" id="btn-node-filter-all">全部</button>
                                            <button type="button" class="btn btn-outline-primary" id="btn-node-filter-abnormal">异常</button>
                                        </div>
                                        <button type="button" class="btn btn-sm btn-outline-secondary d-none" id="btn-toggle-all-nodes">展开全部</button>
                                    </div>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead>
                                            <tr>
                                                <th>节点</th>
                                                <th>分组/协议</th>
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
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">7 日内即将到期（付费）</div>
                                    <div class="h2 mb-1" id="ret-expiring-7d">—</div>
                                    <div class="text-warning small" id="ret-expiring-no-renew">—</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">付费沉默 &amp; 从未使用</div>
                                    <div class="h2 mb-1" id="ret-silent-paid">—</div>
                                    <div class="text-secondary small" id="ret-never-used">—</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">已过期仍在拉订阅</div>
                                    <div class="h2 mb-1 text-orange" id="ret-expired-sub">—</div>
                                    <div class="text-secondary small">近 7 天仍有客户端请求，高意向续费</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">礼品卡核销 &amp; 邀请返利</div>
                                    <div class="h2 mb-1" id="ret-ref-sales">—</div>
                                    <div class="text-secondary small" id="ret-ref-detail">—</div>
                                    <div class="text-secondary small" id="ret-giftcard-detail">—</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-4">
                            <div class="card card-sm h-100">
                                <div class="card-body">
                                    <div class="subheader">套餐流量结转</div>
                                    <div class="h3 mb-1" id="ret-rollover-period">—</div>
                                    <div class="text-secondary small" id="ret-rollover-pool">—</div>
                                    <div class="text-secondary small" id="ret-rollover-pending">—</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-4">
                            <div class="card card-sm h-100">
                                <div class="card-body">
                                    <div class="subheader">流量兑换等级</div>
                                    <div class="h3 mb-1" id="ret-exchange-period">—</div>
                                    <div class="text-secondary small" id="ret-exchange-detail">—</div>
                                    <div class="text-secondary small" id="ret-exchange-classes">—</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-4">
                            <div class="card card-sm h-100">
                                <div class="card-body">
                                    <div class="subheader">节点独立 IPv6</div>
                                    <div class="h3 mb-1" id="ret-ipv6-alloc">—</div>
                                    <div class="text-secondary small" id="ret-ipv6-rotations">—</div>
                                    <div class="text-secondary small" id="ret-ipv6-nodes">—</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-6">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">即将到期且未开启自动续费</h3>
                                    <div class="card-actions">
                                        <button type="button" class="btn btn-sm btn-outline-secondary d-none" id="btn-toggle-expiring">展开全部</button>
                                    </div>
                                </div>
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
                                <div class="card-header">
                                    <h3 class="card-title" id="ret-action-title">高意向召回名单</h3>
                                    <div class="card-actions">
                                        <div class="btn-group btn-group-sm" role="group">
                                            <button type="button" class="btn btn-primary active" id="btn-ret-expired-sub">过期拉订阅</button>
                                            <button type="button" class="btn btn-outline-primary" id="btn-ret-never-used">付费从未使用</button>
                                        </div>
                                    </div>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead id="thead-ret-action">
                                            <tr>
                                                <th>用户</th>
                                                <th>状态 / 等级</th>
                                                <th>最后拉订阅</th>
                                                <th class="text-end">近7日次数</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tbl-ret-action">
                                            <tr><td colspan="4" class="text-center text-secondary py-3">加载中...</td></tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-6">
                            <div class="card">
                                <div class="card-header"><h3 class="card-title">近 6 月注册同期群首购与复购 (Cohort LTV)</h3></div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead>
                                            <tr>
                                                <th>注册月</th>
                                                <th class="text-end">注册</th>
                                                <th class="text-end">首购(转化)</th>
                                                <th class="text-end">复购(复购率)</th>
                                                <th class="text-end">总营收 / 人均LTV</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tbl-cohorts">
                                            <tr><td colspan="5" class="text-center text-secondary py-3">加载中...</td></tr>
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

                <!-- ════════════════════ Tab 5：安全与工单 ════════════════════ -->
                <div class="tab-pane" id="tab-security" role="tabpanel">
                    <div class="row row-cards mb-3">
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">超 IP 踢出 / 当前在线连接</div>
                                    <div class="h2 mb-1" id="sec-kick-count">—</div>
                                    <div class="text-secondary small" id="sec-online-now">—</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">审计触发 / 自动封禁</div>
                                    <div class="h2 mb-1" id="sec-detect-hits">—</div>
                                    <div class="text-secondary small" id="sec-detect-bans">—</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">期间登录异常率</div>
                                    <div class="h2 mb-1" id="sec-login-fail-rate">—</div>
                                    <div class="text-secondary small" id="sec-login-detail">—</div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card card-sm">
                                <div class="card-body">
                                    <div class="subheader">工单待办积压</div>
                                    <div class="h2 mb-1" id="sec-ticket-backlog">—</div>
                                    <div class="text-secondary small" id="sec-ticket-detail">—</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-8">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">超 IP 被踢与审计规则触发趋势</h3>
                                    <div class="card-actions d-flex align-items-center gap-2">
                                        <button type="button" class="btn btn-sm btn-outline-secondary d-none" data-zoom-reset="chart-security-trend"><i class="ti ti-zoom-reset me-1"></i>重置</button>
                                        <span class="text-secondary small" id="sec-trend-note">已按日归档持久化</span>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <div id="chart-security-trend" style="min-height: 300px;"></div>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-4">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">工单与设备分布</h3>
                                    <div class="card-actions">
                                        <div class="btn-group btn-group-sm" role="group">
                                            <button type="button" class="btn btn-primary active" id="btn-sec-donut-tickets">工单类型</button>
                                            <button type="button" class="btn btn-outline-primary" id="btn-sec-donut-sessions">Web会话</button>
                                        </div>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <div id="chart-security-donut" style="min-height: 280px;"></div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row row-cards mb-3">
                        <div class="col-12 col-lg-6">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">待管理员回复工单 (最新 15 条)</h3>
                                    <div class="card-actions"><a href="/admin/ticket" class="btn btn-sm btn-outline-secondary">全部工单</a></div>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead>
                                            <tr>
                                                <th>主题</th>
                                                <th>用户</th>
                                                <th>类型</th>
                                                <th class="text-end">创建时间</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tbl-waiting-tickets">
                                            <tr><td colspan="4" class="text-center text-secondary py-3">加载中...</td></tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-6">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title">风控明细</h3>
                                    <div class="card-actions">
                                        <div class="btn-group btn-group-sm" role="group">
                                            <button type="button" class="btn btn-primary active" id="btn-sec-tbl-kicks">IP踢出</button>
                                            <button type="button" class="btn btn-outline-primary" id="btn-sec-tbl-rules">审计规则</button>
                                            <button type="button" class="btn btn-outline-primary" id="btn-sec-tbl-bans">封禁记录</button>
                                            <button type="button" class="btn btn-outline-primary" id="btn-sec-tbl-logins">失败IP</button>
                                        </div>
                                    </div>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-vcenter card-table table-sm">
                                        <thead id="thead-sec-detail"></thead>
                                        <tbody id="tbl-sec-detail">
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
        const loadedPeriod = { overview: '', revenue: '', traffic: '', retention: '', security: '' };
        let cachedOverviewData = null;
        let cachedRevenueData = null;
        let cachedTrafficData = null;
        let cachedNodeData = null;
        let cachedRetentionData = null;
        let cachedSecurityData = null;
        let hourlyDisplayMode = 'avg'; // 'avg' | 'total'
        let revOrderBreakdownMode = 'cycle'; // 'cycle' | 'group' | 'type'
        let showAllFailedOrders = false;
        let clientDimension = 'app'; // 'app' | 'os'
        let clientDedupMode = 'period'; // 'period' | 'daily'
        let nodeFilterMode = 'all'; // 'all' | 'abnormal'
        let showAllNodes = false;
        let showAllExpiring = false;
        let retActionMode = 'expired_sub'; // 'expired_sub' | 'never_used'
        let secDonutMode = 'tickets'; // 'tickets' | 'sessions'
        let secTableMode = 'kicks'; // 'kicks' | 'rules' | 'bans' | 'logins'
        let pendingFetches = 0;
        const loadErrors = new Map();

        function escHtml(v) {
            return String(v ?? '').replace(/[&<>"']/g, ch => ({
                '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
            }[ch]));
        }

        function syncLoadingBadge() {
            const badge = document.getElementById('analytics-loading-badge');
            if (!badge) return;
            badge.classList.toggle('d-none', pendingFetches <= 0);
            badge.classList.toggle('d-inline-flex', pendingFetches > 0);
        }

        function syncErrorBanner() {
            const box = document.getElementById('analytics-error-alert');
            const txt = document.getElementById('analytics-error-text');
            if (!box || !txt) return;
            if (loadErrors.size === 0) {
                txt.textContent = '';
                box.classList.add('d-none');
                return;
            }
            txt.textContent = Array.from(loadErrors.values()).join('；');
            box.classList.remove('d-none');
        }

        function reportLoadError(scope, label, err) {
            console.error(`Error loading ${scope}:`, err);
            const msg = (err && err.message) ? err.message : '请求失败';
            loadErrors.set(scope, `${label}加载失败（${msg}）`);
            syncErrorBanner();
        }

        function clearLoadError(scope) {
            if (loadErrors.delete(scope)) {
                syncErrorBanner();
            }
        }

        async function fetchJson(url) {
            pendingFetches++;
            syncLoadingBadge();
            try {
                const resp = await fetch(url);
                if (!resp.ok) {
                    throw new Error('HTTP ' + resp.status);
                }
                return await resp.json();
            } finally {
                pendingFetches = Math.max(0, pendingFetches - 1);
                syncLoadingBadge();
            }
        }

        function setToggleGroup(activeId, allIds) {
            allIds.forEach(id => {
                const el = document.getElementById(id);
                if (!el) return;
                const on = id === activeId;
                el.classList.toggle('active', on);
                el.classList.toggle('btn-primary', on);
                el.classList.toggle('btn-outline-primary', !on);
            });
        }

        function syncUrlQuery() {
            if (!window.history || typeof window.history.replaceState !== 'function') return;
            const params = new URLSearchParams(window.location.search);
            params.set('mode', currentMode);
            if (currentMode === 'day') {
                params.set('date', currentDate);
                params.delete('month');
                params.delete('year');
            } else if (currentMode === 'year') {
                params.set('year', String(currentYear));
                params.delete('date');
                params.delete('month');
            } else {
                params.set('month', currentMonth);
                params.delete('date');
                params.delete('year');
            }
            params.set('tab', activeTab);
            const nextUrl = window.location.pathname + '?' + params.toString();
            window.history.replaceState(null, '', nextUrl);
        }

        function initStateFromUrl() {
            const params = new URLSearchParams(window.location.search);
            const qMode = params.get('mode');
            if (qMode === 'day' || qMode === 'month' || qMode === 'year') {
                currentMode = qMode;
            }
            const qDate = params.get('date') || '';
            if (/^\d{4}-\d{2}-\d{2}$/.test(qDate)) {
                currentDate = qDate;
            }
            const qMonth = params.get('month') || '';
            if (/^\d{4}-\d{2}$/.test(qMonth)) {
                currentMonth = qMonth;
            }
            const qYear = parseInt(params.get('year') || '', 10);
            if (qYear >= 1970 && qYear <= 2100) {
                currentYear = qYear;
            }
            const qTab = params.get('tab') || '';
            if (['overview', 'revenue', 'traffic', 'retention', 'security'].includes(qTab)) {
                activeTab = qTab;
            }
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
                    cls += 'btn-ghost-secondary text-secondary opacity-50';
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

        // ── 系统健康提醒 & 顶部 KPI 摘要 ─────────────────────────────────
        function renderSystemHealth(health) {
            const box = document.getElementById('analytics-health-alert');
            const txt = document.getElementById('analytics-health-text');
            if (!box || !txt) return;
            if (!health || !health.hasIssue) {
                box.classList.add('d-none');
                return;
            }
            const msgs = [];
            if (!health.dailyJobOk) {
                msgs.push(`每日定时任务异常（${health.dailyJobStatus || ''}）`);
            }
            if (health.dailyJobStale) {
                msgs.push(`每日定时任务已超过 ${Number(health.dailyJobAgeHours || 0)} 小时未执行`);
            }
            if (Number(health.emailFailedCount || 0) > 0) {
                msgs.push(`邮件队列有 ${health.emailFailedCount} 封发送失败重试中`);
            }
            if (Number(health.emailPendingCount || 0) > 0) {
                msgs.push(`邮件队列有 ${health.emailPendingCount} 封超过 10 分钟未投递`);
            }
            if (Number(health.ipv6FallbackCount || 0) > 0) {
                msgs.push(`${health.ipv6FallbackCount} 个启用节点独立 IPv6 异常回退`);
            }
            txt.textContent = msgs.join('；');
            box.classList.remove('d-none');
        }

        function updateTopKpi(data) {
            renderSystemHealth(data.systemHealth);

            const sum = arr => (arr || []).reduce((a, b) => a + Number(b || 0), 0);
            const last = arr => (arr && arr.length > 0) ? Number(arr[arr.length - 1] || 0) : 0;
            const avgNonZero = arr => {
                const vals = (arr || []).map(v => Number(v || 0)).filter(v => v > 0);
                return vals.length > 0 ? Math.round(vals.reduce((a, b) => a + b, 0) / vals.length) : 0;
            };
            const s = data.summary || null;

            const incomeVal  = s ? Number(s.income || 0) : sum(data.income);
            const refundVal  = s ? Number(s.refundAmount || 0) : sum(data.refundAmount);
            const usersVal   = s ? Number(s.newUsers || 0) : sum(data.newUsers);
            const trafficVal = s ? Number(s.trafficGb || 0) : sum(data.trafficGb);
            const hasTrafficBytes = Boolean((s && s.trafficBytes !== undefined) || Array.isArray(data.trafficBytes));
            const trafficBytesVal = s && s.trafficBytes !== undefined
                ? Number(s.trafficBytes || 0)
                : (Array.isArray(data.trafficBytes) ? sum(data.trafficBytes) : 0);
            const billedBytesVal = s && s.billedTrafficBytes !== undefined
                ? Number(s.billedTrafficBytes || 0)
                : (Array.isArray(data.billedTrafficBytes) ? sum(data.billedTrafficBytes) : 0);
            const activeVal  = s ? Number(s.activeUsers || 0) : last(data.activeUsers);
            const dauVal     = s ? Number(s.activeTrafficUsers || 0) : avgNonZero(data.activeTrafficUsers);
            const checkinVal = s ? Number(s.checkinUsers || 0) : sum(data.checkinUsers);

            document.getElementById('kpi-income').textContent  = '¥' + incomeVal.toFixed(2);
            const refundEl = document.getElementById('kpi-refund-note');
            if (refundEl) {
                if (refundVal > 0) {
                    refundEl.textContent = `(退款 ¥${refundVal.toFixed(2)})`;
                    refundEl.classList.remove('d-none');
                } else {
                    refundEl.classList.add('d-none');
                }
            }

            document.getElementById('kpi-users').textContent   = Math.round(usersVal) + ' 人';
            document.getElementById('kpi-traffic').textContent = hasTrafficBytes
                ? formatAnalyticsBytesAuto(trafficBytesVal)
                : (trafficVal.toFixed(2) + ' GB');
            const billedEl = document.getElementById('kpi-billed-note');
            if (billedEl) {
                if (hasTrafficBytes && billedBytesVal > 0 && billedBytesVal !== trafficBytesVal) {
                    billedEl.textContent = `(计费 ${formatAnalyticsBytesAuto(billedBytesVal)})`;
                    billedEl.classList.remove('d-none');
                } else {
                    billedEl.classList.add('d-none');
                }
            }

            document.getElementById('kpi-active').textContent  = dauVal > 0
                ? `${Math.round(activeVal)} / DAU ${dauVal}`
                : (Math.round(activeVal) + ' 人');
            document.getElementById('kpi-checkin').textContent = Math.round(checkinVal) + ' 人次';
            document.getElementById('kpi-active-label').textContent =
                currentMode === 'day'
                    ? (data.isLive ? '当前活跃 / 今日DAU' : '当日活跃 / DAU')
                    : (currentMode === 'year' ? '活跃存量 / 月均DAU' : '活跃存量 / 日均DAU');

            const diffEl = document.getElementById('kpi-income-diff');
            const diff = data.incomeComparison?.diffPercent;
            if (diff === null || diff === undefined) {
                diffEl.classList.add('d-none');
            } else {
                const isUp = diff >= 0;
                const compLabel = currentMode === 'day' ? '较前日' : (currentMode === 'year' ? '较上年' : '较上月');
                diffEl.textContent = (isUp ? '+' : '') + diff + '% ' + compLabel;
                diffEl.className = 'badge ' + (isUp ? 'bg-green-lt text-green' : 'bg-red-lt text-red');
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
                setCardNote('traffic-card-note', '24 小时分时 (实际 vs 计费)');
                setCardNote('class-card-note', siteData.isLive ? '当前实时分布' : '当日快照');
                setCardNote('activity-card-note', siteData.isLive ? '当前实时状态' : '当日快照汇总');

                renderLineChart('chart-income', '分时收入 (¥)', hourLabels, siteData.income || [], '#206bc4', v => '¥' + Number(v || 0).toFixed(2), true, 'currency');
                renderLineChart('chart-users', '分时新增用户', hourLabels, siteData.newUsers || [], '#2fb344', v => Math.round(v) + ' 人', true, 'int');
                renderClassSnapshotBar('chart-class', siteData.classSnapshot || {});
                renderActivitySnapshotBar(
                    'chart-activity',
                    siteData.activeUsers?.[0] || 0,
                    siteData.activeTrafficUsers?.[0] || 0,
                    siteData.checkinUsers?.[0] || 0
                );
                renderMultiTrafficChart('chart-traffic', hourLabels, siteData.trafficBytes || [], siteData.billedTrafficBytes || [], true);
            } else {
                const xLabels = currentMode === 'month' ? (siteData.dates || []) : (siteData.months || []);
                const scopeNote = currentMode === 'month' ? '按日统计' : '按月汇总';
                setCardNote('income-card-note', scopeNote);
                setCardNote('users-card-note', scopeNote);
                setCardNote('traffic-card-note', scopeNote + ' (实际 vs 计费)');
                setCardNote('class-card-note', scopeNote);
                setCardNote('activity-card-note', '每日凌晨快照汇总（含今日实时）');

                renderLineChart('chart-income', '收入 (¥)', xLabels, siteData.income || [], '#206bc4', v => '¥' + Number(v || 0).toFixed(2), false, 'currency');
                renderLineChart('chart-users', '新增用户', xLabels, siteData.newUsers || [], '#2fb344', v => Math.round(v) + ' 人', false, 'int');
                renderClassLineChart('chart-class', xLabels, siteData.classSeries || {});
                renderDualLineChart('chart-activity', xLabels, [
                    { name: currentMode === 'year' ? '月均连接DAU' : '连接日活(DAU)', data: siteData.activeTrafficUsers || [] },
                    { name: '未闲置存量', data: siteData.activeUsers || [] },
                    { name: '签到人数', data: siteData.checkinUsers || [] },
                ], ['#f76707', '#206bc4', '#17a589']);
                renderMultiTrafficChart('chart-traffic', xLabels, siteData.trafficBytes || [], siteData.billedTrafficBytes || [], false);
            }

            renderProductSalesChart(productItems);
        }

        async function loadOverview(renderCharts = true) {
            const key = getPeriodKey();
            try {
                if (renderCharts) {
                    const [siteData, productItems] = await Promise.all([
                        fetchJson(`/admin/analytics/ajax?type=site_stats&${buildQuery()}`),
                        fetchJson(`/admin/analytics/ajax?type=product_sales&${buildQuery()}`),
                    ]);
                    if (getPeriodKey() !== key) return;
                    cachedOverviewData = { key, siteData, productItems };
                    updateTopKpi(siteData);
                    renderOverviewTab(siteData, productItems);
                    loadedPeriod.overview = key;
                    clearLoadError('overview');
                } else if (!cachedOverviewData || cachedOverviewData.key !== key) {
                    const siteData = await fetchJson(`/admin/analytics/ajax?type=site_stats&${buildQuery()}`);
                    if (getPeriodKey() !== key) return;
                    cachedOverviewData = { key, siteData, productItems: [] };
                    updateTopKpi(siteData);
                    clearLoadError('overview');
                }
            } catch (err) {
                if (getPeriodKey() === key) {
                    reportLoadError('overview', '总览数据', err);
                }
            }
        }

        // ── Tab 2: 营收与转化 ────────────────────────────────────────────
        function renderRevenueOrderCompositionChart() {
            const res = cachedRevenueData;
            if (!res) return;
            if (revOrderBreakdownMode === 'group') {
                setToggleGroup('btn-rev-group', ['btn-rev-cycle', 'btn-rev-group', 'btn-rev-type']);
                const rows = res.planGroups || [];
                renderDonutChart('chart-order-types', rows.map(r => r.label), rows.map(r => r.revenue), rows.map(r => r.count), '单');
            } else if (revOrderBreakdownMode === 'type') {
                setToggleGroup('btn-rev-type', ['btn-rev-cycle', 'btn-rev-group', 'btn-rev-type']);
                const rows = res.orderTypes || [];
                renderDonutChart('chart-order-types', rows.map(r => r.label), rows.map(r => r.revenue), rows.map(r => r.count), '单');
            } else {
                setToggleGroup('btn-rev-cycle', ['btn-rev-cycle', 'btn-rev-group', 'btn-rev-type']);
                const rows = res.planCycles || [];
                renderDonutChart('chart-order-types', rows.map(r => r.label), rows.map(r => r.revenue), rows.map(r => r.count), '单');
            }
        }

        function renderFailedAutoRenewTable() {
            const ar = cachedRevenueData?.autoRenew || {};
            const failedOrders = ar.failedOrders || [];
            const visible = showAllFailedOrders ? failedOrders : failedOrders.slice(0, 10);
            const btn = document.getElementById('btn-toggle-failed-orders');
            if (btn) {
                btn.classList.toggle('d-none', failedOrders.length <= 10);
                btn.textContent = showAllFailedOrders ? '收起 (仅前10)' : `展开全部 (${failedOrders.length})`;
            }
            document.getElementById('tbl-autorenew-failed').innerHTML = visible.length === 0
                ? '<tr><td colspan="5" class="text-center text-secondary py-3">当前无扣款失败订单</td></tr>'
                : visible.map(o => `<tr>
                    <td><a href="/admin/user/${o.user_id}/edit">${escHtml(o.user_name)}</a><div class="text-secondary small">${escHtml(o.email)}</div></td>
                    <td><a href="/admin/order/${o.order_id}/view">${escHtml(o.product_name)}</a><div class="text-secondary small">#${o.order_id}</div></td>
                    <td class="text-end">¥${Number(o.price || 0).toFixed(2)}</td>
                    <td class="text-end text-danger">¥${Number(o.money || 0).toFixed(2)}</td>
                    <td class="text-end small">${escHtml(o.class_expire)}</td>
                </tr>`).join('');
        }

        document.getElementById('btn-rev-cycle')?.addEventListener('click', () => { revOrderBreakdownMode = 'cycle'; renderRevenueOrderCompositionChart(); });
        document.getElementById('btn-rev-group')?.addEventListener('click', () => { revOrderBreakdownMode = 'group'; renderRevenueOrderCompositionChart(); });
        document.getElementById('btn-rev-type')?.addEventListener('click', () => { revOrderBreakdownMode = 'type'; renderRevenueOrderCompositionChart(); });
        document.getElementById('btn-toggle-failed-orders')?.addEventListener('click', () => { showAllFailedOrders = !showAllFailedOrders; renderFailedAutoRenewTable(); });

        async function loadRevenueTab() {
            const key = getPeriodKey();
            try {
                const res = await fetchJson(`/admin/analytics/ajax?type=revenue_analysis&${buildQuery()}`);
                if (getPeriodKey() !== key) return;
                cachedRevenueData = res;
                const s = res.summary || {};
                const mix = res.purchaseMix || {};
                const ar = res.autoRenew || {};
                const funnel = res.orderFunnel || {};
                const bh = res.balanceHealth || {};

                document.getElementById('rev-arppu').textContent = '¥' + Number(s.arppu || 0).toFixed(2);
                document.getElementById('rev-orders').textContent = `套餐 ${s.paidOrders || 0} 单 / ${s.paidUsers || 0} 人（消费额 ¥${Number(s.totalRevenue || 0).toFixed(2)}）`;
                document.getElementById('rev-cash-note').textContent = `网关实收 ¥${Number(s.cashIncome || 0).toFixed(2)}（净收 ¥${Number(s.netCashIncome || 0).toFixed(2)}）· 充值 ${s.topupOrders || 0} 单 ¥${Number(s.topupRevenue || 0).toFixed(2)}`;

                document.getElementById('rev-conv-rate').textContent = `${Number(s.regConversionRate || 0).toFixed(1)}% / ${Number(funnel.payConversionRate || 0).toFixed(1)}%`;
                document.getElementById('rev-conv-detail').textContent = `新注册 ${s.newRegUsers || 0} 人，期内付费 ${s.newRegPaidUsers || 0} 人`;
                document.getElementById('rev-funnel-detail').textContent = `建单 ${funnel.createdOrders || 0} → 成交 ${funnel.paidOrders || 0}（待付 ${funnel.pendingOrders || 0} / 取消 ${funnel.cancelledOrders || 0}）`;

                const totalMix = (mix.newCount || 0) + (mix.renewalCount || 0);
                const newPct = totalMix > 0 ? Math.round((mix.newCount || 0) / totalMix * 100) : 0;
                document.getElementById('rev-mix-ratio').textContent = `新购 ${newPct}% / 续费 ${totalMix > 0 ? 100 - newPct : 0}%`;
                document.getElementById('rev-mix-detail').textContent = `新购 ${mix.newCount || 0} 单 (¥${Number(mix.newRevenue || 0).toFixed(2)}) · 续费 ${mix.renewalCount || 0} 单 (¥${Number(mix.renewalRevenue || 0).toFixed(2)})`;

                document.getElementById('rev-balance-total').textContent = '¥' + Number(bh.totalUserBalance || 0).toFixed(2);
                document.getElementById('rev-balance-flow').textContent = `有余额 ${bh.usersWithBalance || 0} 人 · 期内入 ¥${Number(bh.periodInflow || 0).toFixed(2)} / 出 ¥${Number(bh.periodOutflow || 0).toFixed(2)}`;
                const failedCnt = Number(ar.failedCount || 0);
                const failedEl = document.getElementById('rev-autorenew-failed');
                failedEl.textContent = `自动续费：${failedCnt} 笔扣款失败（生效 ${ar.enabledCount || 0} 笔）`;
                failedEl.className = 'small mt-1 ' + (failedCnt > 0 ? 'text-danger fw-medium' : 'text-success');
                document.getElementById('rev-autorenew-enabled').textContent = `生效中 ${ar.enabledCount || 0} 笔`;

                const gateways = res.gateways || [];
                const totalAttempts = gateways.reduce((a, g) => a + Number(g.attempts || 0), 0);
                const totalPaidGw = gateways.reduce((a, g) => a + Number(g.count || 0), 0);
                document.getElementById('gateway-success-summary').textContent = totalAttempts > 0
                    ? `总成功率 ${(totalPaidGw / totalAttempts * 100).toFixed(1)}%`
                    : '';
                renderDonutChart('chart-gateways', gateways.map(g => g.gateway), gateways.map(g => g.amount), gateways.map(g => g.count), '单');
                renderRevenueOrderCompositionChart();
                renderDonutChart('chart-invoice-methods', (res.invoiceMethods || []).map(m => m.label), (res.invoiceMethods || []).map(m => m.amount), (res.invoiceMethods || []).map(m => m.count), '笔');

                const regChannels = res.regChannels || [];
                document.getElementById('tbl-reg-channels').innerHTML = regChannels.map(ch => `<tr>
                    <td>${escHtml(ch.channel)}</td>
                    <td class="text-end">${ch.registered}</td>
                    <td class="text-end">${ch.paid}</td>
                    <td class="text-end"><span class="badge bg-blue-lt">${Number(ch.conversionRate || 0).toFixed(1)}%</span></td>
                </tr>`).join('');

                document.getElementById('rev-balance-breakdown').textContent =
                    `充值 ¥${Number(bh.topupIn || 0).toFixed(0)} · 卡密 ¥${Number(bh.giftCardIn || 0).toFixed(0)} · 返利 ¥${Number(bh.referralIn || 0).toFixed(0)} · 退回 ¥${Number(bh.refundIn || 0).toFixed(0)}`;
                document.getElementById('tbl-gateway-funnel').innerHTML = gateways.length === 0
                    ? '<tr><td colspan="4" class="text-center text-secondary py-3">期间暂无网关下单记录</td></tr>'
                    : gateways.map(g => `<tr>
                        <td>${escHtml(g.gateway)}</td>
                        <td class="text-end">${g.attempts} / ${g.count}</td>
                        <td class="text-end"><span class="badge ${g.successRate >= 60 ? 'bg-green-lt' : 'bg-orange-lt'}">${Number(g.successRate || 0).toFixed(1)}%</span></td>
                        <td class="text-end">¥${Number(g.amount || 0).toFixed(2)}</td>
                    </tr>`).join('');

                document.getElementById('rev-coupon-summary').textContent = `用码 ${s.couponOrders || 0} 单 (¥${Number(s.couponRevenue || 0).toFixed(2)})`;
                const coupons = res.topCoupons || [];
                document.getElementById('tbl-coupons').innerHTML = coupons.length === 0
                    ? '<tr><td colspan="3" class="text-center text-secondary py-3">期间暂无优惠码订单</td></tr>'
                    : coupons.map(c => `<tr>
                        <td><code>${escHtml(c.code)}</code></td>
                        <td class="text-end">${Number(c.order_count || 0)} 单</td>
                        <td class="text-end">¥${Number(c.revenue || 0).toFixed(2)}</td>
                    </tr>`).join('');

                renderFailedAutoRenewTable();
                loadedPeriod.revenue = key;
                clearLoadError('revenue');
            } catch (err) {
                if (getPeriodKey() === key) {
                    reportLoadError('revenue', '营收与转化', err);
                }
            }
        }

        // ── Tab 3: 流量与客户端 ──────────────────────────────────────────
        function renderHourlyChart() {
            const res = cachedTrafficData;
            if (!res) return;

            const isSingleDay = currentMode === 'day';
            const modeGroup = document.getElementById('hourly-mode-group');
            if (modeGroup) modeGroup.classList.toggle('d-none', isSingleDay);

            const isAvg = !isSingleDay && hourlyDisplayMode === 'avg';
            setToggleGroup(isAvg ? 'btn-hourly-avg' : 'btn-hourly-total', ['btn-hourly-avg', 'btn-hourly-total']);

            const avgBytesArr = Array.isArray(res.hourlyAvgBytes)
                ? res.hourlyAvgBytes.map(v => Math.max(0, Number(v) || 0))
                : (res.hourlyAvgGb || []).map(v => Math.max(0, Number(v) || 0) * 1073741824);
            const totBytesArr = Array.isArray(res.hourlyBytes)
                ? res.hourlyBytes.map(v => Math.max(0, Number(v) || 0))
                : (res.hourlyGb || []).map(v => Math.max(0, Number(v) || 0) * 1073741824);
            const avgBilledArr = Array.isArray(res.hourlyAvgBilledBytes)
                ? res.hourlyAvgBilledBytes.map(v => Math.max(0, Number(v) || 0))
                : avgBytesArr;
            const totBilledArr = Array.isArray(res.hourlyBilledBytes)
                ? res.hourlyBilledBytes.map(v => Math.max(0, Number(v) || 0))
                : totBytesArr;

            const peakAvgBytesVal = res.peakAvgBytes !== undefined ? Number(res.peakAvgBytes || 0) : Number(res.peakAvgGb || 0) * 1073741824;
            const avgDailyTotalBytesVal = res.avgDailyTotalBytes !== undefined ? Number(res.avgDailyTotalBytes || 0) : Number(res.avgDailyTotalGb || 0) * 1073741824;
            const peakBytesVal = res.peakBytes !== undefined ? Number(res.peakBytes || 0) : Number(res.peakGb || 0) * 1073741824;
            const totalBytesVal = res.totalBytes !== undefined ? Number(res.totalBytes || 0) : Number(res.totalGb || 0) * 1073741824;
            const totalBilledVal = Number(res.totalBilledBytes || totalBytesVal);

            const days = Number(res.daysCount || 0);
            const peakBadge = document.getElementById('peak-hour-badge');
            if (days === 0) {
                peakBadge.textContent = '暂无峰值数据';
            } else if (isSingleDay) {
                const hStr = String(res.peakTotalHour ?? 0).padStart(2, '0') + ':00';
                peakBadge.textContent = `当日高峰 ${hStr} (${formatAnalyticsBytesAuto(peakBytesVal)}) · 当日总计 ${formatAnalyticsBytesAuto(totalBytesVal)}`;
            } else if (isAvg) {
                const hStr = String(res.peakHour ?? 0).padStart(2, '0') + ':00';
                peakBadge.textContent = `日均高峰 ${hStr} (${formatAnalyticsBytesAuto(peakAvgBytesVal)}/时) · 统计 ${days} 天（日均 ${formatAnalyticsBytesAuto(avgDailyTotalBytesVal)}/天）`;
            } else {
                const hStr = String(res.peakTotalHour ?? 0).padStart(2, '0') + ':00';
                peakBadge.textContent = `累计高峰 ${hStr} (${formatAnalyticsBytesAuto(peakBytesVal)}) · ${days} 天总计 ${formatAnalyticsBytesAuto(totalBytesVal)}`;
            }

            const rateBadge = document.getElementById('traffic-rate-badge');
            if (rateBadge) {
                rateBadge.textContent = totalBytesVal > 0
                    ? `实际 ${formatAnalyticsBytesAuto(totalBytesVal)} · 计费 ${formatAnalyticsBytesAuto(totalBilledVal)} (${Number(res.avgTrafficRate || 1).toFixed(2)}x)`
                    : '暂无倍率数据';
            }

            const srcNote = document.getElementById('hourly-source-note');
            srcNote.textContent = res.hasFallback ? '含近期日志补全' : '每日快照';

            const hourLabels = Array.from({ length: 24 }, (_, h) => String(h).padStart(2, '0') + ':00');
            const activeBytesArr = isAvg ? avgBytesArr : totBytesArr;
            const activeBilledArr = isAvg ? avgBilledArr : totBilledArr;
            const hasDiff = activeBytesArr.some((v, idx) => Math.abs(v - (activeBilledArr[idx] || 0)) > 1024);

            renderZoomableChart('chart-hourly', hourLabels.length, slice => {
                const mobile = isMobileView();
                const slicedLabels = hourLabels.slice(slice.start, slice.end + 1);
                const slicedBytes = activeBytesArr.slice(slice.start, slice.end + 1);
                const slicedBilled = activeBilledArr.slice(slice.start, slice.end + 1);
                const scale = getAnalyticsSliceScale(hasDiff ? [...slicedBytes, ...slicedBilled] : slicedBytes);
                const seriesList = [{
                    name: isAvg ? '实际日均' : (isSingleDay ? '实际流量' : `实际累计 (${days}天)`),
                    data: slicedBytes.map(b => Number((b / scale.divisor).toFixed(4)))
                }];
                if (hasDiff) {
                    seriesList.push({
                        name: isAvg ? '计费日均' : '计费扣量',
                        data: slicedBilled.map(b => Number((b / scale.divisor).toFixed(4)))
                    });
                }

                return {
                    chart: { type: 'bar', fontFamily: 'inherit', height: mobile ? 250 : 300, parentHeightOffset: 0, toolbar: { show: false } },
                    plotOptions: { bar: { columnWidth: hasDiff ? '72%' : (mobile ? '65%' : '60%'), borderRadius: 2 } },
                    dataLabels: { enabled: false },
                    series: seriesList,
                    colors: hasDiff ? ['#f76707', '#206bc4'] : ['#f76707'],
                    legend: { show: hasDiff, position: 'top', horizontalAlign: 'right' },
                    grid: { strokeDashArray: 4, padding: { top: -15, right: mobile ? 6 : 0, left: mobile ? 2 : 10, bottom: 0 } },
                    xaxis: buildTimeXAxis(slicedLabels, true),
                    yaxis: buildTrafficAxisConfig(scale, mobile),
                    tooltip: {
                        theme: 'dark',
                        y: {
                            formatter: (v, opt) => {
                                const realIndex = slice.start + opt.dataPointIndex;
                                if (isSingleDay) {
                                    return `实际 ${formatAnalyticsBytesAuto(totBytesArr[realIndex])} · 计费 ${formatAnalyticsBytesAuto(totBilledArr[realIndex])}`;
                                }
                                return `日均实际 ${formatAnalyticsBytesAuto(avgBytesArr[realIndex])}/时 · 累计 ${formatAnalyticsBytesAuto(totBytesArr[realIndex])}（计费 ${formatAnalyticsBytesAuto(totBilledArr[realIndex])}）`;
                            }
                        }
                    },
                    noData: { text: '暂无分时流量数据' }
                };
            });
        }

        function renderClientsCard() {
            const res = cachedTrafficData;
            if (!res) return;

            setToggleGroup(clientDimension === 'os' ? 'btn-client-dim-os' : 'btn-client-dim-app', ['btn-client-dim-app', 'btn-client-dim-os']);
            setToggleGroup(clientDedupMode === 'daily' ? 'btn-client-dedup-daily' : 'btn-client-dedup-period', ['btn-client-dedup-period', 'btn-client-dedup-daily']);

            let items = [];
            let unit = clientDedupMode === 'daily' ? '人次' : '人';
            if (clientDimension === 'os') {
                items = clientDedupMode === 'daily' ? (res.osDaily || []) : (res.osPeriod || []);
            } else {
                items = clientDedupMode === 'daily' ? (res.clients || []) : (res.clientsPeriod || []);
            }

            const noteEl = document.getElementById('client-dedup-note');
            if (clientDedupMode === 'period' && items.length === 0) {
                const fallbackItems = clientDimension === 'os' ? (res.osDaily || []) : (res.clients || []);
                if (fallbackItems.length > 0) {
                    items = fallbackItems;
                    unit = '人次(归档)';
                }
            }
            if (noteEl) {
                noteEl.textContent = clientDedupMode === 'period'
                    ? (res.subWindowTruncated ? `期间唯一用户（仅最近 ${res.subRetainedDays} 天保留日志）` : '按所选时期唯一用户去重')
                    : '按每日去重人数累加（含历史快照）';
            }

            renderDonutChart('chart-clients', items.map(c => c.name), items.map(c => c.count), null, unit, false);

            const unknownUas = res.unknownUas || [];
            const uBtn = document.getElementById('btn-toggle-unknown-ua');
            if (uBtn) {
                uBtn.classList.toggle('d-none', unknownUas.length === 0);
                uBtn.textContent = `未知UA (${unknownUas.length})`;
            }
            document.getElementById('tbl-unknown-uas').innerHTML = unknownUas.length === 0
                ? '<tr><td colspan="2" class="text-center text-secondary py-2">无未识别 UA</td></tr>'
                : unknownUas.map(u => `<tr>
                    <td class="text-break small"><code>${escHtml(u.ua)}</code> <span class="text-secondary">(${escHtml(u.type)})</span></td>
                    <td class="text-end text-nowrap small">${u.users}人 / ${u.requests}次</td>
                </tr>`).join('');
        }

        function isAbnormalNode(n) {
            return Number(n.online_status) === -1
                || Boolean(n.gfw_block)
                || (Boolean(n.ipv6_enabled) && Number(n.user_ipv6_status) === -1)
                || (n.usage_percent !== null && Number(n.usage_percent) >= 80);
        }

        function renderNodesTable() {
            const ns = cachedNodeData || {};
            const allNodes = ns.nodes || [];
            const abnormalNodes = allNodes.filter(isAbnormalNode);
            setToggleGroup(nodeFilterMode === 'abnormal' ? 'btn-node-filter-abnormal' : 'btn-node-filter-all', ['btn-node-filter-all', 'btn-node-filter-abnormal']);
            const abBtn = document.getElementById('btn-node-filter-abnormal');
            if (abBtn) {
                abBtn.textContent = allNodes.length > 0 ? `异常 (${abnormalNodes.length})` : '异常';
            }
            const nodes = nodeFilterMode === 'abnormal' ? abnormalNodes : allNodes;
            const visible = showAllNodes ? nodes : nodes.slice(0, 20);
            const btn = document.getElementById('btn-toggle-all-nodes');
            if (btn) {
                btn.classList.toggle('d-none', nodes.length <= 20);
                btn.textContent = showAllNodes ? '仅看 Top 20' : `展开全部 (${nodes.length})`;
            }
            document.getElementById('tbl-nodes').innerHTML = visible.length === 0
                ? `<tr><td colspan="5" class="text-center text-secondary py-3">${nodeFilterMode === 'abnormal' ? '当前无异常节点' : '暂无启用节点'}</td></tr>`
                : visible.map(n => {
                    const dot = n.online_status === 1 ? 'bg-green' : (n.online_status === 0 ? 'bg-orange' : 'bg-red');
                    const pct = n.usage_percent;
                    const barCls = pct !== null && pct >= 90 ? 'bg-red' : (pct !== null && pct >= 80 ? 'bg-orange' : 'bg-blue');
                    const pctHtml = pct === null
                        ? '<span class="text-secondary small">不限额</span>'
                        : `<div class="d-flex align-items-center gap-2"><div class="progress progress-sm flex-fill"><div class="progress-bar ${barCls}" style="width:${Math.min(100, pct)}%"></div></div><span class="small">${pct}%</span></div>`;
                    const blockBadge = n.gfw_block ? '<span class="badge bg-red-lt ms-1">被墙</span>' : '';
                    const ipv6Badge = (n.ipv6_enabled && Number(n.user_ipv6_status) === -1) ? '<span class="badge bg-orange-lt ms-1">IPv6回退</span>' : '';
                    const remarkHtml = n.remark ? `<div class="text-secondary small text-truncate" style="max-width:220px;" title="${escHtml(n.remark)}">${escHtml(n.remark)}</div>` : '';
                    return `<tr>
                        <td><span class="status-dot ${dot} me-1"></span><a href="/admin/node/${n.id}/edit">${escHtml(n.name)}</a>${blockBadge}${ipv6Badge}${remarkHtml}</td>
                        <td><span class="badge bg-secondary-lt me-1">组${n.node_group ?? 0}</span><span class="badge bg-blue-lt">${escHtml(n.protocol)}</span></td>
                        <td class="text-end">${n.online_user}</td>
                        <td class="text-end text-nowrap">${Number(n.used_gb).toFixed(2)} / ${n.limit_gb > 0 ? Number(n.limit_gb).toFixed(0) + ' GB' : '∞'}</td>
                        <td>${pctHtml}</td>
                    </tr>`;
                }).join('');
        }

        document.getElementById('btn-hourly-avg')?.addEventListener('click', () => { hourlyDisplayMode = 'avg'; renderHourlyChart(); });
        document.getElementById('btn-hourly-total')?.addEventListener('click', () => { hourlyDisplayMode = 'total'; renderHourlyChart(); });
        document.getElementById('btn-client-dim-app')?.addEventListener('click', () => { clientDimension = 'app'; renderClientsCard(); });
        document.getElementById('btn-client-dim-os')?.addEventListener('click', () => { clientDimension = 'os'; renderClientsCard(); });
        document.getElementById('btn-client-dedup-period')?.addEventListener('click', () => { clientDedupMode = 'period'; renderClientsCard(); });
        document.getElementById('btn-client-dedup-daily')?.addEventListener('click', () => { clientDedupMode = 'daily'; renderClientsCard(); });
        document.getElementById('btn-toggle-unknown-ua')?.addEventListener('click', () => {
            document.getElementById('wrap-unknown-uas')?.classList.toggle('d-none');
        });
        document.getElementById('btn-node-filter-all')?.addEventListener('click', () => {
            nodeFilterMode = 'all';
            renderNodesTable();
        });
        document.getElementById('btn-node-filter-abnormal')?.addEventListener('click', () => {
            nodeFilterMode = 'abnormal';
            renderNodesTable();
        });
        document.getElementById('btn-toggle-all-nodes')?.addEventListener('click', () => {
            showAllNodes = !showAllNodes;
            renderNodesTable();
        });

        async function loadTrafficTab() {
            const key = getPeriodKey();
            try {
                const [res, nodeRes] = await Promise.all([
                    fetchJson(`/admin/analytics/ajax?type=traffic_clients&${buildQuery()}`),
                    fetchJson(`/admin/analytics/ajax?type=node_retention&${buildQuery()}`),
                ]);
                if (getPeriodKey() !== key) return;

                cachedTrafficData = res;
                cachedRetentionData = nodeRes;
                cachedNodeData = nodeRes.nodeStats || {};

                renderHourlyChart();
                renderClientsCard();

                const windowNote = res.trafficWindowTruncated
                    ? `仅含近保留期 (${res.trafficWindowStart} ~ ${res.trafficWindowEnd})`
                    : `${res.trafficWindowStart || ''} ~ ${res.trafficWindowEnd || ''}`;
                document.getElementById('top-traffic-note').textContent = windowNote;
                document.getElementById('class-eff-note').textContent = res.trafficWindowTruncated ? '用流基于保留日志，营收为完整周期' : '实际成本 vs 计费效率';

                const topUsers = res.topTrafficUsers || [];
                document.getElementById('tbl-top-traffic-users').innerHTML = topUsers.length === 0
                    ? '<tr><td colspan="5" class="text-center text-secondary py-3">期间暂无用户耗流记录</td></tr>'
                    : topUsers.map(u => `<tr>
                        <td><a href="/admin/user/${u.user_id}/edit">${escHtml(u.user_name)}</a><div class="text-secondary small">${escHtml(u.email)}</div></td>
                        <td><span class="badge bg-azure-lt">Lv.${u.class}</span></td>
                        <td class="text-end text-nowrap">${formatAnalyticsBytesAuto(u.raw_bytes)}</td>
                        <td class="text-end text-nowrap fw-medium">${formatAnalyticsBytesAuto(u.billed_bytes)}</td>
                        <td class="text-end">${u.usage_percent === null ? '∞' : u.usage_percent + '%'}</td>
                    </tr>`).join('');

                const classEff = res.classTrafficEfficiency || [];
                document.getElementById('tbl-class-efficiency').innerHTML = classEff.length === 0
                    ? '<tr><td colspan="5" class="text-center text-secondary py-3">暂无等级效能数据</td></tr>'
                    : classEff.map(c => `<tr>
                        <td><span class="badge bg-azure-lt">Lv.${escHtml(c.class)}</span></td>
                        <td class="text-end text-nowrap">${c.total_users} / ${c.active_users}</td>
                        <td class="text-end text-nowrap">${Number(c.avg_raw_gb).toFixed(1)} / ${Number(c.avg_billed_gb).toFixed(1)} GB</td>
                        <td class="text-end text-nowrap">¥${Number(c.revenue || 0).toFixed(2)}</td>
                        <td class="text-end text-nowrap">${c.revenue_per_gb === null ? '—' : '¥' + Number(c.revenue_per_gb).toFixed(2)}</td>
                    </tr>`).join('');

                const ns = cachedNodeData;
                const sum = ns.summary || {};
                const gfwEnabled = Boolean(sum.gfwDetectEnabled);
                const ipv6Stats = nodeRes.ipv6Stats || {};
                const gfwSummaryBadge = gfwEnabled
                    ? `<span class="badge bg-red-lt">离线 ${sum.offlineNodes || 0} · 被墙 ${sum.blockedNodes || 0}</span>`
                    : `<span class="badge bg-red-lt">离线 ${sum.offlineNodes || 0}</span><span class="badge bg-secondary-lt">GFW检测关闭</span>`;
                const ipv6SummaryBadge = Number(sum.ipv6EnabledNodes || 0) > 0
                    ? `<span class="badge ${Number(sum.ipv6FallbackNodes || 0) > 0 ? 'bg-orange-lt' : 'bg-teal-lt'}">IPv6 ${sum.ipv6HealthyNodes || 0}/${sum.ipv6EnabledNodes}${Number(sum.ipv6FallbackNodes || 0) > 0 ? ' · 回退 ' + sum.ipv6FallbackNodes : ''}${ipv6Stats.periodRotations ? ' · 更换 ' + ipv6Stats.periodRotations + ' 次' : ''}</span>`
                    : '';
                document.getElementById('node-summary-badges').innerHTML = `
                    <span class="badge bg-green-lt">在线 ${sum.onlineNodes || 0}/${sum.totalNodes || 0}</span>
                    ${gfwSummaryBadge}
                    ${ipv6SummaryBadge}
                    <span class="badge bg-blue-lt">连接 ${sum.totalOnlineUsers || 0}</span>
                    <span class="badge bg-orange-lt">近限额 ${sum.nearLimitCount || 0}</span>
                    <span class="badge bg-secondary-lt">闲置 ${sum.idleNodesCount || 0}${sum.hiddenNodes ? ' · 隐藏 ' + sum.hiddenNodes : ''}</span>
                `;

                const protocols = ns.protocols || [];
                renderDonutChart('chart-protocols', protocols.map(p => p.protocol), protocols.map(p => p.used_gb), protocols.map(p => p.nodes), '节点', false, ' GB');

                const nodeGroups = ns.nodeGroups || [];
                document.getElementById('tbl-node-groups').innerHTML = nodeGroups.length === 0
                    ? '<tr><td colspan="5" class="text-center text-secondary py-3">暂无分组数据</td></tr>'
                    : nodeGroups.map(g => {
                        const groupIpv6Badge = Number(g.ipv6FallbackNodes || 0) > 0
                            ? ` <span class="badge bg-orange-lt">IPv6回退 ${g.ipv6FallbackNodes}</span>`
                            : '';
                        const blockedCell = gfwEnabled
                            ? `<td class="text-end ${g.blockedNodes > 0 ? 'text-danger fw-medium' : ''}">${g.blockedNodes}</td>`
                            : '<td class="text-end text-secondary" title="GFW 检测未开启">—</td>';
                        return `<tr>
                            <td>组 ${g.group}${groupIpv6Badge}</td>
                            <td class="text-end">${g.onlineNodes}/${g.nodes}</td>
                            ${blockedCell}
                            <td class="text-end">${g.onlineUsers}</td>
                            <td class="text-end text-nowrap">${Number(g.used_gb).toFixed(2)} GB</td>
                        </tr>`;
                    }).join('');

                renderNodesTable();

                loadedPeriod.traffic = key;
                loadedPeriod.retention = key;
                renderRetentionData(nodeRes);
                clearLoadError('traffic');
                clearLoadError('retention');
            } catch (err) {
                if (getPeriodKey() === key) {
                    reportLoadError('traffic', '流量与客户端', err);
                }
            }
        }

        // ── Tab 4: 留存与推广 ────────────────────────────────────────────
        function renderExpiringTable() {
            const expUsers = cachedRetentionData?.retention?.expiringUsers || [];
            const visible = showAllExpiring ? expUsers : expUsers.slice(0, 10);
            const btn = document.getElementById('btn-toggle-expiring');
            if (btn) {
                btn.classList.toggle('d-none', expUsers.length <= 10);
                btn.textContent = showAllExpiring ? '仅看前 10' : `展开全部 (${expUsers.length})`;
            }
            document.getElementById('tbl-expiring-users').innerHTML = visible.length === 0
                ? '<tr><td colspan="4" class="text-center text-secondary py-3">未来 7 天暂无未续费到期用户</td></tr>'
                : visible.map(u => `<tr>
                    <td><a href="/admin/user/${u.id}/edit">${escHtml(u.user_name)}</a><div class="text-secondary small">${escHtml(u.email)}</div></td>
                    <td><span class="badge bg-azure-lt">Lv.${u.class}</span></td>
                    <td class="small text-nowrap">${escHtml(u.class_expire)}</td>
                    <td class="text-end small">${u.last_use_days === null ? '从未' : u.last_use_days + ' 天前'}</td>
                </tr>`).join('');
        }

        function renderRetentionActionTable() {
            const r = cachedRetentionData?.retention || {};
            const isExpiredSub = retActionMode === 'expired_sub';
            setToggleGroup(isExpiredSub ? 'btn-ret-expired-sub' : 'btn-ret-never-used', ['btn-ret-expired-sub', 'btn-ret-never-used']);
            document.getElementById('ret-action-title').textContent = isExpiredSub ? '高意向召回：已过期仍在拉订阅' : '新手流失风险：已付费从未使用';

            const thead = document.getElementById('thead-ret-action');
            const tbody = document.getElementById('tbl-ret-action');
            if (isExpiredSub) {
                thead.innerHTML = '<tr><th>用户</th><th>等级/过期日</th><th>最后拉订阅</th><th class="text-end">近7日次数</th></tr>';
                const list = r.expiredSubUsers || [];
                tbody.innerHTML = list.length === 0
                    ? '<tr><td colspan="4" class="text-center text-secondary py-3">近 7 天暂无已过期用户的订阅请求</td></tr>'
                    : list.map(u => `<tr>
                        <td><a href="/admin/user/${u.id}/edit">${escHtml(u.user_name)}</a><div class="text-secondary small">${escHtml(u.email)}</div></td>
                        <td class="small"><span class="badge bg-secondary-lt">Lv.${u.class}</span> <span class="text-secondary">${escHtml(String(u.class_expire).slice(0, 10))}</span></td>
                        <td class="small text-nowrap">${escHtml(u.last_sub_str)}</td>
                        <td class="text-end fw-medium">${u.req_count} 次</td>
                    </tr>`).join('');
            } else {
                thead.innerHTML = '<tr><th>用户</th><th>等级</th><th>到期时间</th><th class="text-end">注册时间</th></tr>';
                const list = r.paidNeverUsedUsers || [];
                tbody.innerHTML = list.length === 0
                    ? '<tr><td colspan="4" class="text-center text-secondary py-3">暂无已付费但从未使用用户</td></tr>'
                    : list.map(u => `<tr>
                        <td><a href="/admin/user/${u.id}/edit">${escHtml(u.user_name)}</a><div class="text-secondary small">${escHtml(u.email)}</div></td>
                        <td><span class="badge bg-azure-lt">Lv.${u.class}</span></td>
                        <td class="small text-nowrap">${escHtml(u.class_expire)}</td>
                        <td class="text-end small text-nowrap">${escHtml(String(u.reg_date).slice(0, 10))}</td>
                    </tr>`).join('');
            }
        }

        document.getElementById('btn-toggle-expiring')?.addEventListener('click', () => { showAllExpiring = !showAllExpiring; renderExpiringTable(); });
        document.getElementById('btn-ret-expired-sub')?.addEventListener('click', () => { retActionMode = 'expired_sub'; renderRetentionActionTable(); });
        document.getElementById('btn-ret-never-used')?.addEventListener('click', () => { retActionMode = 'never_used'; renderRetentionActionTable(); });

        function renderRetentionData(nodeRes) {
            cachedRetentionData = nodeRes;
            const r = nodeRes.retention || {};
            const ref = nodeRes.referrals || {};
            const rs = ref.summary || {};
            const gc = nodeRes.giftCards || {};
            const cohorts = nodeRes.cohorts || [];

            document.getElementById('ret-expiring-7d').textContent = (r.expiring7DaysCount || 0) + ' 人';
            document.getElementById('ret-expiring-no-renew').textContent = `其中 ${r.expiringNoAutoRenewCount || 0} 人未开启自动续费`;
            document.getElementById('ret-silent-paid').textContent = (r.silentPaidCount || 0) + ' 人';
            document.getElementById('ret-never-used').textContent = `其中已付费从未连接使用：${r.paidNeverUsedCount || 0} 人`;
            document.getElementById('ret-expired-sub').textContent = (r.expiredSubCount || 0) + ' 人';

            document.getElementById('ret-ref-sales').textContent = '¥' + Number(rs.totalSales || 0).toFixed(2);
            document.getElementById('ret-ref-detail').textContent = `返利 ${rs.orderCount || 0} 单 (${rs.invitedBuyers || 0} 人)，支出 ¥${Number(rs.totalReward || 0).toFixed(2)}`;
            document.getElementById('ret-giftcard-detail').textContent = `礼品卡期内核销 ${gc.usedCount || 0} 张 (¥${Number(gc.usedAmount || 0).toFixed(0)}) · 未用 ${gc.unusedCount || 0} 张 (¥${Number(gc.unusedAmount || 0).toFixed(0)})`;

            const ro = nodeRes.rollover || {};
            document.getElementById('ret-rollover-period').textContent = formatAnalyticsBytesAuto(ro.periodRolloverBytes || 0);
            document.getElementById('ret-rollover-pool').textContent = `期内结转 ${ro.periodCount || 0} 笔 (${ro.periodUsers || 0} 人) · 当前结转池 ${formatAnalyticsBytesAuto(ro.activeRolloverBytes || 0)} (${ro.activeRolloverUsers || 0} 人)`;
            document.getElementById('ret-rollover-pending').textContent = `待生效结转：${formatAnalyticsBytesAuto(ro.pendingBytes || 0)} (${ro.pendingUsers || 0} 人)`;

            const ex = nodeRes.exchange || {};
            document.getElementById('ret-exchange-period').textContent = `${ex.periodCount || 0} 笔 / ${ex.periodDays || 0} 天`;
            document.getElementById('ret-exchange-detail').textContent = `消耗 ${formatAnalyticsBytesAuto(ex.periodCostBytes || 0)} · ${ex.periodUsers || 0} 人参与`;
            const exClasses = ex.byClass || [];
            document.getElementById('ret-exchange-classes').textContent = exClasses.length === 0
                ? '期间暂无流量兑换等级记录'
                : '分布：' + exClasses.map(c => `Lv.${c.class} ${c.count}笔/${c.days}天`).join(' · ');

            const ipv6 = nodeRes.ipv6Stats || {};
            const nSum = nodeRes.nodeStats?.summary || {};
            document.getElementById('ret-ipv6-alloc').textContent = `${ipv6.activeAllocations || 0} 条活跃分配`;
            document.getElementById('ret-ipv6-rotations').textContent = `期内主动更换 ${ipv6.periodRotations || 0} 次 (${ipv6.periodRotatedUsers || 0} 人)`;
            document.getElementById('ret-ipv6-nodes').textContent = `启用节点 ${nSum.ipv6EnabledNodes || 0}（正常 ${nSum.ipv6HealthyNodes || 0} · 回退 ${nSum.ipv6FallbackNodes || 0}）`;

            renderExpiringTable();
            renderRetentionActionTable();

            document.getElementById('tbl-cohorts').innerHTML = cohorts.length === 0
                ? '<tr><td colspan="5" class="text-center text-secondary py-3">暂无同期群数据</td></tr>'
                : cohorts.map(c => `<tr>
                    <td class="fw-medium">${escHtml(c.month)}</td>
                    <td class="text-end">${c.regUsers}</td>
                    <td class="text-end">${c.paidUsers} <span class="text-secondary small">(${Number(c.conversionRate).toFixed(1)}%)</span></td>
                    <td class="text-end">${c.repeatBuyers} <span class="text-secondary small">(${Number(c.repeatRate).toFixed(1)}%)</span></td>
                    <td class="text-end text-nowrap">¥${Number(c.totalLtv).toFixed(0)} <span class="text-secondary small">(¥${Number(c.avgLtv).toFixed(1)}/人)</span></td>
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
                const nodeRes = await fetchJson(`/admin/analytics/ajax?type=node_retention&${buildQuery()}`);
                if (getPeriodKey() !== key) return;
                renderRetentionData(nodeRes);
                loadedPeriod.retention = key;
                clearLoadError('retention');
            } catch (err) {
                if (getPeriodKey() === key) {
                    reportLoadError('retention', '留存与推广', err);
                }
            }
        }

        // ── Tab 5: 安全与工单 ────────────────────────────────────────────
        function renderSecurityDonut() {
            const res = cachedSecurityData;
            if (!res) return;
            const isTickets = secDonutMode === 'tickets';
            setToggleGroup(isTickets ? 'btn-sec-donut-tickets' : 'btn-sec-donut-sessions', ['btn-sec-donut-tickets', 'btn-sec-donut-sessions']);
            if (isTickets) {
                const list = res.tickets?.types || [];
                renderDonutChart('chart-security-donut', list.map(x => x.label), list.map(x => x.count), null, '单', false);
            } else {
                const list = res.webSessions?.breakdown || [];
                renderDonutChart('chart-security-donut', list.map(x => x.label), list.map(x => x.count), null, '个会话', false);
            }
        }

        function renderSecurityDetailTable() {
            const res = cachedSecurityData;
            if (!res) return;
            setToggleGroup('btn-sec-tbl-' + secTableMode, ['btn-sec-tbl-kicks', 'btn-sec-tbl-rules', 'btn-sec-tbl-bans', 'btn-sec-tbl-logins']);

            const thead = document.getElementById('thead-sec-detail');
            const tbody = document.getElementById('tbl-sec-detail');

            if (secTableMode === 'rules') {
                thead.innerHTML = '<tr><th>审计规则</th><th class="text-end">触发次数</th><th class="text-end">涉及用户</th></tr>';
                const list = res.detect?.topRules || [];
                tbody.innerHTML = list.length === 0
                    ? '<tr><td colspan="3" class="text-center text-secondary py-3">期间暂无审计规则命中明细</td></tr>'
                    : list.map(r => `<tr>
                        <td><a href="/admin/detect/log?rule_id=${encodeURIComponent(r.rule_id)}">${escHtml(r.name)}</a> <span class="text-secondary small">#${r.rule_id}</span></td>
                        <td class="text-end fw-medium">${r.hit_count}</td>
                        <td class="text-end">${r.users} 人</td>
                    </tr>`).join('');
            } else if (secTableMode === 'bans') {
                thead.innerHTML = '<tr><th>用户</th><th class="text-end">违规/累计</th><th class="text-end">封禁(分)</th><th class="text-end">时间</th></tr>';
                const list = res.detect?.recentBans || [];
                tbody.innerHTML = list.length === 0
                    ? '<tr><td colspan="4" class="text-center text-secondary py-3">期间暂无自动封禁记录</td></tr>'
                    : list.map(b => `<tr>
                        <td><a href="/admin/user/${b.user_id}/edit">${escHtml(b.user_name)}</a> <a href="/admin/detect/log?user_id=${encodeURIComponent(b.user_id)}" class="text-secondary small ms-1" title="查看审计碰撞记录">碰撞</a></td>
                        <td class="text-end">${b.detect_number} / ${b.all_detect_number}</td>
                        <td class="text-end">${b.ban_time}</td>
                        <td class="text-end small text-nowrap">${escHtml(b.end_time_str)}</td>
                    </tr>`).join('');
            } else if (secTableMode === 'logins') {
                thead.innerHTML = '<tr><th>异常登录 IP</th><th class="text-end">失败次数</th><th class="text-end">最近一次</th></tr>';
                const list = res.loginSecurity?.topFailedIps || [];
                tbody.innerHTML = list.length === 0
                    ? '<tr><td colspan="3" class="text-center text-secondary py-3">期间暂无登录失败记录</td></tr>'
                    : list.map(ip => `<tr>
                        <td><code>${escHtml(ip.ip)}</code></td>
                        <td class="text-end text-danger fw-medium">${ip.fail_count}</td>
                        <td class="text-end small text-nowrap">${escHtml(ip.last_time)}</td>
                    </tr>`).join('');
            } else {
                thead.innerHTML = '<tr><th>用户</th><th>IP</th><th>节点</th><th class="text-end">踢出时间</th></tr>';
                const list = res.ipSecurity?.recentKicks || [];
                tbody.innerHTML = list.length === 0
                    ? '<tr><td colspan="4" class="text-center text-secondary py-3">期间暂无超IP被踢记录（近1日留存明细）</td></tr>'
                    : list.map(k => `<tr>
                        <td><a href="/admin/user/${k.user_id}/edit">${escHtml(k.user_name)}</a> <a href="/admin/detect/log?user_id=${encodeURIComponent(k.user_id)}" class="text-secondary small ms-1" title="查看审计碰撞记录">碰撞</a></td>
                        <td><code>${escHtml(k.ip)}</code></td>
                        <td class="small"><a href="/admin/detect/log?node=${encodeURIComponent(k.node_id || k.node_name)}">${escHtml(k.node_name)}</a></td>
                        <td class="text-end small text-nowrap">${escHtml(k.time_str)}</td>
                    </tr>`).join('');
            }
        }

        document.getElementById('btn-sec-donut-tickets')?.addEventListener('click', () => { secDonutMode = 'tickets'; renderSecurityDonut(); });
        document.getElementById('btn-sec-donut-sessions')?.addEventListener('click', () => { secDonutMode = 'sessions'; renderSecurityDonut(); });
        document.getElementById('btn-sec-tbl-kicks')?.addEventListener('click', () => { secTableMode = 'kicks'; renderSecurityDetailTable(); });
        document.getElementById('btn-sec-tbl-rules')?.addEventListener('click', () => { secTableMode = 'rules'; renderSecurityDetailTable(); });
        document.getElementById('btn-sec-tbl-bans')?.addEventListener('click', () => { secTableMode = 'bans'; renderSecurityDetailTable(); });
        document.getElementById('btn-sec-tbl-logins')?.addEventListener('click', () => { secTableMode = 'logins'; renderSecurityDetailTable(); });

        function renderSecurityData(res) {
            cachedSecurityData = res;
            const ip = res.ipSecurity || {};
            const det = res.detect || {};
            const lg = res.loginSecurity || {};
            const tk = res.tickets || {};
            const tr = res.trend || {};

            document.getElementById('sec-kick-count').textContent = (ip.kickCountPeriod || 0) + ' 次踢出';
            document.getElementById('sec-online-now').textContent = `当前实时活跃在线连接：${ip.activeOnlineNow || 0}`;
            document.getElementById('sec-detect-hits').textContent = (det.hitsCount || 0) + ' 次触发';
            document.getElementById('sec-detect-bans').textContent = `自动封禁：${det.bansCount || 0} 人次`;
            document.getElementById('sec-login-fail-rate').textContent = Number(lg.failureRate || 0).toFixed(1) + '%';
            document.getElementById('sec-login-detail').textContent = `总登录 ${lg.totalLogins || 0} · 失败 ${lg.failedLogins || 0} 次`;
            document.getElementById('sec-ticket-backlog').textContent = (tk.backlogAdmin || 0) + ' 待回复';
            document.getElementById('sec-ticket-detail').textContent = `待用户 ${tk.backlogUser || 0} · 期内新建 ${tk.periodTotal || 0} / 已关 ${tk.closedInPeriod || 0}`;

            document.getElementById('sec-trend-note').textContent = currentMode === 'day' ? '24 小时分时统计' : '已按日归档持久化';
            const xLabels = tr.labels || [];
            renderZoomableChart('chart-security-trend', xLabels.length, slice => {
                const mobile = isMobileView();
                const slicedLabels = xLabels.slice(slice.start, slice.end + 1);
                const kicksSlice = (tr.kicks || []).slice(slice.start, slice.end + 1);
                const hitsSlice = (tr.detectHits || []).slice(slice.start, slice.end + 1);
                return {
                    chart: { type: 'line', fontFamily: 'inherit', height: mobile ? 250 : 300, parentHeightOffset: 0, toolbar: { show: false } },
                    stroke: { curve: 'smooth', width: 2 },
                    grid: { strokeDashArray: 4, padding: { top: -15, right: mobile ? 6 : 0, left: mobile ? 2 : 10, bottom: 0 } },
                    series: [
                        { name: '超IP被踢', data: kicksSlice },
                        { name: '审计命中', data: hitsSlice },
                    ],
                    colors: ['#f76707', '#d63939'],
                    xaxis: buildTimeXAxis(slicedLabels, currentMode === 'day'),
                    yaxis: buildIntAxisConfig([...kicksSlice, ...hitsSlice], mobile, v => Math.round(v)),
                    tooltip: { theme: 'dark', y: { formatter: v => Math.round(v) + ' 次' } },
                    legend: { position: 'top', horizontalAlign: mobile ? 'left' : 'right' },
                    noData: { text: '暂无安全事件' }
                };
            }, 2);

            renderSecurityDonut();
            renderSecurityDetailTable();

            const waiting = tk.waitingList || [];
            document.getElementById('tbl-waiting-tickets').innerHTML = waiting.length === 0
                ? '<tr><td colspan="4" class="text-center text-secondary py-3">当前无待管理员回复工单</td></tr>'
                : waiting.map(w => `<tr>
                    <td><a href="/admin/ticket/${w.id}/view">${escHtml(w.title || ('工单 #' + w.id))}</a></td>
                    <td><a href="/admin/user/${w.user_id}/edit">${escHtml(w.user_name)}</a></td>
                    <td><span class="badge bg-blue-lt">${escHtml(w.type)}</span></td>
                    <td class="text-end small text-nowrap">${escHtml(w.time_str)}</td>
                </tr>`).join('');
        }

        async function loadSecurityTab() {
            const key = getPeriodKey();
            try {
                const res = await fetchJson(`/admin/analytics/ajax?type=security_tickets&${buildQuery()}`);
                if (getPeriodKey() !== key) return;
                renderSecurityData(res);
                loadedPeriod.security = key;
                clearLoadError('security');
            } catch (err) {
                if (getPeriodKey() === key) {
                    reportLoadError('security', '安全与工单', err);
                }
            }
        }

        // ── CSV 导出 ─────────────────────────────────────────────────────
        function exportAnalyticsCsv() {
            const csvCell = v => {
                let s = String(v ?? '');
                if (typeof v !== 'number' && /^[=+\-@\t\r]/.test(s) && !/^-?\d+(\.\d+)?$/.test(s)) {
                    s = "'" + s;
                }
                return `"${s.replace(/"/g, '""')}"`;
            };
            const rows = [];
            const periodStr = currentMode === 'day' ? currentDate : (currentMode === 'year' ? String(currentYear) : currentMonth);
            rows.push(['运营分析导出', `模式: ${currentMode}`, `周期: ${periodStr}`, `当前分页: ${activeTab}`]);
            rows.push([]);

            if (cachedOverviewData?.siteData) {
                const sd = cachedOverviewData.siteData;
                const labels = currentMode === 'day' ? (sd.hours || []) : (currentMode === 'year' ? (sd.months || []) : (sd.dates || []));
                rows.push(['时间点', '收入(¥)', '退款(¥)', '新增用户', '连接DAU', '未闲置存量', '签到人数', '实际流量(GB)', '计费流量(GB)']);
                labels.forEach((lbl, i) => {
                    rows.push([
                        lbl,
                        sd.income?.[i] ?? 0,
                        sd.refundAmount?.[i] ?? 0,
                        sd.newUsers?.[i] ?? 0,
                        sd.activeTrafficUsers?.[i] ?? (sd.activeTrafficUsers?.[0] ?? 0),
                        sd.activeUsers?.[i] ?? (sd.activeUsers?.[0] ?? 0),
                        sd.checkinUsers?.[i] ?? (sd.checkinUsers?.[0] ?? 0),
                        sd.trafficGb?.[i] ?? 0,
                        sd.billedTrafficGb?.[i] ?? (sd.trafficGb?.[i] ?? 0),
                    ]);
                });
                rows.push([]);
            }

            if (activeTab === 'overview' && (cachedOverviewData?.productItems || []).length > 0) {
                rows.push(['商品销量排行', '商品类型', '成交单数', '营收(¥)']);
                cachedOverviewData.productItems.forEach(p => rows.push([p.product_name || ('商品 #' + p.product_id), p.product_type ?? '', p.order_count ?? 0, p.revenue ?? 0]));
            } else if (activeTab === 'revenue' && cachedRevenueData) {
                rows.push(['支付网关', '发起次数', '成功单数', '成功率(%)', '净收(¥)']);
                (cachedRevenueData.gateways || []).forEach(g => rows.push([g.gateway, g.attempts, g.count, g.successRate, g.amount]));
                rows.push([]);
                rows.push(['套餐周期', '单数', '营收(¥)']);
                (cachedRevenueData.planCycles || []).forEach(c => rows.push([c.label, c.count, c.revenue]));
                rows.push([]);
                rows.push(['套餐分组', '单数', '营收(¥)']);
                (cachedRevenueData.planGroups || []).forEach(g => rows.push([g.label, g.count, g.revenue]));
                rows.push([]);
                rows.push(['订单类型', '单数', '营收(¥)']);
                (cachedRevenueData.orderTypes || []).forEach(t => rows.push([t.label, t.count, t.revenue]));
                rows.push([]);
                rows.push(['注册渠道', '注册人数', '付费人数', '转化率(%)']);
                (cachedRevenueData.regChannels || []).forEach(ch => rows.push([ch.channel, ch.registered, ch.paid, ch.conversionRate]));
                rows.push([]);
                rows.push(['优惠码', '订单数', '营收(¥)']);
                (cachedRevenueData.topCoupons || []).forEach(c => rows.push([c.code, c.order_count, c.revenue]));
                rows.push([]);
                rows.push(['自动续费失败订单ID', '用户', '邮箱', '商品', '订单金额(¥)', '当前余额(¥)', '到期时间']);
                (cachedRevenueData.autoRenew?.failedOrders || []).forEach(o => rows.push([o.order_id, o.user_name, o.email, o.product_name, o.price, o.money, o.class_expire]));
            } else if (activeTab === 'traffic' && cachedTrafficData) {
                rows.push(['耗流Top用户', '邮箱', '等级', '实际流量', '计费流量']);
                (cachedTrafficData.topTrafficUsers || []).forEach(u => rows.push([u.user_name, u.email, u.class, formatAnalyticsBytesAuto(u.raw_bytes), formatAnalyticsBytesAuto(u.billed_bytes)]));
                rows.push([]);
                rows.push(['等级', '总用户', '活跃用户', '人均实际(GB)', '人均计费(GB)', '营收(¥)', '单GB营收(¥)']);
                (cachedTrafficData.classTrafficEfficiency || []).forEach(c => rows.push([c.class, c.total_users, c.active_users, c.avg_raw_gb, c.avg_billed_gb, c.revenue, c.revenue_per_gb ?? '']));
                rows.push([]);
                rows.push(['节点分组', '在线节点', '总节点', '被墙节点', 'IPv6回退节点', '在线连接', '流量(GB)']);
                (cachedNodeData?.nodeGroups || []).forEach(g => rows.push([g.group, g.onlineNodes, g.nodes, g.blockedNodes, g.ipv6FallbackNodes ?? 0, g.onlineUsers, g.used_gb]));
                rows.push([]);
                rows.push(['节点', '分组', '协议', '在线人数', '已用(GB)', '限额(GB)', 'IPv6启用', 'IPv6状态']);
                (cachedNodeData?.nodes || []).forEach(n => rows.push([n.name, n.node_group, n.protocol, n.online_user, n.used_gb, n.limit_gb, n.ipv6_enabled ? 1 : 0, n.user_ipv6_status ?? 0]));
                rows.push([]);
                rows.push(['客户端(期间去重)', '用户数']);
                (cachedTrafficData.clientsPeriod || []).forEach(c => rows.push([c.name, c.count]));
                rows.push([]);
                rows.push(['操作系统(期间去重)', '用户数']);
                (cachedTrafficData.osPeriod || []).forEach(o => rows.push([o.name, o.count]));
                const ipv6 = cachedRetentionData?.ipv6Stats || {};
                rows.push([]);
                rows.push(['独立IPv6统计', '活跃分配', ipv6.activeAllocations ?? 0, '期内主动更换', ipv6.periodRotations ?? 0, '更换人数', ipv6.periodRotatedUsers ?? 0]);
            } else if (activeTab === 'retention' && cachedRetentionData) {
                const gc = cachedRetentionData.giftCards || {};
                const ro = cachedRetentionData.rollover || {};
                const ex = cachedRetentionData.exchange || {};
                rows.push(['礼品卡统计', '核销张数', gc.usedCount ?? 0, '核销金额(¥)', gc.usedAmount ?? 0, '未用张数', gc.unusedCount ?? 0, '未用金额(¥)', gc.unusedAmount ?? 0]);
                rows.push(['流量结转统计', '期内笔数', ro.periodCount ?? 0, '期内人数', ro.periodUsers ?? 0, '期内结转', formatAnalyticsBytesAuto(ro.periodRolloverBytes || 0), '当前结转池', formatAnalyticsBytesAuto(ro.activeRolloverBytes || 0), '待生效', formatAnalyticsBytesAuto(ro.pendingBytes || 0)]);
                rows.push(['流量兑换等级统计', '期内笔数', ex.periodCount ?? 0, '期内人数', ex.periodUsers ?? 0, '兑换天数', ex.periodDays ?? 0, '消耗流量', formatAnalyticsBytesAuto(ex.periodCostBytes || 0)]);
                rows.push([]);
                rows.push(['注册同期群', '注册数', '首购人数', '首购率(%)', '复购人数', '复购率(%)', '总营收(¥)', '人均LTV(¥)']);
                (cachedRetentionData.cohorts || []).forEach(c => rows.push([c.month, c.regUsers, c.paidUsers, c.conversionRate, c.repeatBuyers, c.repeatRate, c.totalLtv, c.avgLtv]));
                rows.push([]);
                rows.push(['即将到期未续费用户', '邮箱', '等级', '到期时间', '未活跃天数']);
                (cachedRetentionData.retention?.expiringUsers || []).forEach(u => rows.push([u.user_name, u.email, u.class, u.class_expire, u.last_use_days ?? '']));
                rows.push([]);
                rows.push(['已过期仍拉订阅用户', '邮箱', '等级', '过期时间', '最后拉订阅', '近7日次数']);
                (cachedRetentionData.retention?.expiredSubUsers || []).forEach(u => rows.push([u.user_name, u.email, u.class, u.class_expire, u.last_sub_str, u.req_count]));
                rows.push([]);
                rows.push(['已付费从未使用用户', '邮箱', '等级', '到期时间', '注册时间']);
                (cachedRetentionData.retention?.paidNeverUsedUsers || []).forEach(u => rows.push([u.user_name, u.email, u.class, u.class_expire, u.reg_date]));
                rows.push([]);
                rows.push(['推广排行', '邮箱', '单数', '邀请购买人数', '带单销售额(¥)', '获得返利(¥)']);
                (cachedRetentionData.referrals?.topReferrers || []).forEach(rf => rows.push([rf.user_name, rf.email, rf.order_count, rf.invited_buyers, rf.total_sales, rf.total_reward]));
            } else if (activeTab === 'security' && cachedSecurityData) {
                rows.push(['安全统计', '超IP被踢次数', cachedSecurityData.ipSecurity?.kickCountPeriod ?? 0, '审计触发', cachedSecurityData.detect?.hitsCount ?? 0, '封禁数', cachedSecurityData.detect?.bansCount ?? 0]);
                rows.push([]);
                rows.push(['审计命中规则ID', '规则名称', '触发次数', '涉及用户']);
                (cachedSecurityData.detect?.topRules || []).forEach(r => rows.push([r.rule_id, r.name, r.hit_count, r.users]));
                rows.push([]);
                rows.push(['自动封禁用户', '当前违规', '累计违规', '封禁分钟', '结束时间']);
                (cachedSecurityData.detect?.recentBans || []).forEach(b => rows.push([b.user_name, b.detect_number, b.all_detect_number, b.ban_time, b.end_time_str]));
                rows.push([]);
                rows.push(['异常登录IP', '失败次数', '最近时间']);
                (cachedSecurityData.loginSecurity?.topFailedIps || []).forEach(ip => rows.push([ip.ip, ip.fail_count, ip.last_time]));
                rows.push([]);
                rows.push(['超IP被踢用户', 'IP', '节点ID', '节点', '踢出时间']);
                (cachedSecurityData.ipSecurity?.recentKicks || []).forEach(k => rows.push([k.user_name, k.ip, k.node_id ?? '', k.node_name, k.time_str]));
                rows.push([]);
                rows.push(['待处理工单', '用户', '类型', '创建时间']);
                (cachedSecurityData.tickets?.waitingList || []).forEach(w => rows.push([w.title, w.user_name, w.type, w.time_str]));
            }

            const csvContent = '\uFEFF' + rows.map(r => r.map(csvCell).join(',')).join('\r\n');
            const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
            const url = URL.createObjectURL(blob);
            const a = document.createElement('a');
            a.href = url;
            a.download = `analytics-${currentMode}-${periodStr}.csv`;
            document.body.appendChild(a);
            a.click();
            document.body.removeChild(a);
            URL.revokeObjectURL(url);
        }

        document.getElementById('btn-export-csv')?.addEventListener('click', exportAnalyticsCsv);
        document.getElementById('btn-retry-analytics')?.addEventListener('click', () => {
            loadErrors.clear();
            syncErrorBanner();
            loadActiveTab();
        });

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
            if (activeTab === 'security' && loadedPeriod.security !== key) loadSecurityTab();
        }

        function reloadAll() {
            Object.keys(loadedPeriod).forEach(k => { loadedPeriod[k] = ''; });
            cachedOverviewData = null;
            cachedRevenueData = null;
            cachedTrafficData = null;
            cachedNodeData = null;
            cachedRetentionData = null;
            cachedSecurityData = null;
            loadErrors.clear();
            syncErrorBanner();
            clearAllZoomSlices();
            syncUrlQuery();
            loadActiveTab();
        }

        function switchMode(mode, triggerReload = true) {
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
            if (triggerReload) reloadAll();
        }

        document.getElementById('btn-day').addEventListener('click', () => switchMode('day'));
        document.getElementById('btn-month').addEventListener('click', () => switchMode('month'));
        document.getElementById('btn-year').addEventListener('click', () => switchMode('year'));

        document.querySelectorAll('#analytics-tabs [data-bs-toggle="tab"]').forEach(tabEl => {
            tabEl.addEventListener('shown.bs.tab', e => {
                activeTab = e.target.dataset.tab || 'overview';
                if (isMobileView() && typeof e.target.scrollIntoView === 'function') {
                    e.target.scrollIntoView({ behavior: 'smooth', block: 'nearest', inline: 'center' });
                }
                syncUrlQuery();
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

        function renderMultiTrafficChart(id, labels, rawBytesInput, billedBytesInput, forceAllXLabels = false) {
            const safeLabels = Array.isArray(labels) ? labels : [];
            const rawBytes = (Array.isArray(rawBytesInput) ? rawBytesInput : []).map(v => Math.max(0, Number(v) || 0));
            const billedBytes = (Array.isArray(billedBytesInput) ? billedBytesInput : []).map(v => Math.max(0, Number(v) || 0));
            const hasDiff = billedBytes.length === rawBytes.length && rawBytes.some((v, idx) => Math.abs(v - (billedBytes[idx] || 0)) > 1024);

            renderZoomableChart(id, safeLabels.length, slice => {
                const mobile = isMobileView();
                const slicedLabels = safeLabels.slice(slice.start, slice.end + 1);
                const slicedRaw = rawBytes.slice(slice.start, slice.end + 1);
                const slicedBilled = billedBytes.slice(slice.start, slice.end + 1);
                const scale = getAnalyticsSliceScale(hasDiff ? [...slicedRaw, ...slicedBilled] : slicedRaw);
                const seriesList = [{
                    name: '实际流量',
                    data: slicedRaw.map(b => Number((b / scale.divisor).toFixed(4)))
                }];
                if (hasDiff) {
                    seriesList.push({
                        name: '计费扣量',
                        data: slicedBilled.map(b => Number((b / scale.divisor).toFixed(4)))
                    });
                }
                return {
                    chart: { type: 'area', fontFamily: 'inherit', height: mobile ? 250 : 300, parentHeightOffset: 0, toolbar: { show: false } },
                    stroke: { curve: 'smooth', width: 2 },
                    fill: { type: 'gradient', gradient: { shadeIntensity: 1, opacityFrom: 0.35, opacityTo: 0.05, stops: [0, 90, 100] } },
                    grid: { strokeDashArray: 4, padding: { top: -15, right: mobile ? 6 : 0, left: mobile ? 2 : 10, bottom: 0 } },
                    series: seriesList,
                    colors: hasDiff ? ['#f76707', '#206bc4'] : ['#f76707'],
                    legend: { show: hasDiff, position: 'top', horizontalAlign: mobile ? 'left' : 'right' },
                    xaxis: buildTimeXAxis(slicedLabels, forceAllXLabels),
                    yaxis: buildTrafficAxisConfig(scale, mobile),
                    tooltip: {
                        theme: 'dark',
                        y: {
                            formatter: (v, opt) => {
                                const realIdx = slice.start + opt.dataPointIndex;
                                const arr = opt.seriesIndex === 1 ? billedBytes : rawBytes;
                                return formatAnalyticsBytesAuto(arr[realIdx] ?? 0);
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

        function renderActivitySnapshotBar(id, activeCount, dauCount, checkinCount) {
            const values = [Number(activeCount || 0), Number(dauCount || 0), Number(checkinCount || 0)];
            chartRenderers[id] = () => {
                const mobile = isMobileView();
                destroyAndRender(id, {
                    chart: { type: 'bar', fontFamily: 'inherit', height: mobile ? 250 : 300, parentHeightOffset: 0, toolbar: { show: false } },
                    plotOptions: { bar: { columnWidth: '40%', borderRadius: 4, distributed: true } },
                    dataLabels: {
                        enabled: true,
                        formatter: v => (Number(v) > 0 ? Math.round(v) + ' 人' : ''),
                        dropShadow: { enabled: true, top: 0, left: 0, blur: 2, opacity: 0.45 }
                    },
                    series: [{ name: '人数', data: values }],
                    colors: ['#206bc4', '#f76707', '#17a589'],
                    grid: { strokeDashArray: 4, padding: { top: -15, right: mobile ? 6 : 0, left: mobile ? 2 : 10, bottom: 0 } },
                    xaxis: { categories: ['未闲置存量', '当日连接DAU', '当日签到'], labels: { style: { fontSize: mobile ? '11px' : '12px' } }, tooltip: { enabled: false } },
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
        function bootAnalyticsPage() {
            initStateFromUrl();
            applyDate(currentDate, false);
            applyMonth(currentMonth, false);
            applyYear(currentYear, false);
            switchMode(currentMode, false);

            if (activeTab !== 'overview') {
                const targetLink = document.querySelector(`#analytics-tabs a[data-tab="${activeTab}"]`);
                const targetPane = document.getElementById('tab-' + activeTab);
                if (targetLink && targetPane) {
                    document.querySelectorAll('#analytics-tabs .nav-link').forEach(a => a.classList.remove('active'));
                    document.querySelectorAll('.tab-content .tab-pane').forEach(p => p.classList.remove('active', 'show'));
                    targetLink.classList.add('active');
                    targetPane.classList.add('active', 'show');
                    if (isMobileView() && typeof targetLink.scrollIntoView === 'function') {
                        targetLink.scrollIntoView({ block: 'nearest', inline: 'center' });
                    }
                }
            }
            reloadAll();
        }

        if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', bootAnalyticsPage);
        } else {
            bootAnalyticsPage();
        }
        {/literal}
    </script>

    {include file='admin/footer.tpl'}
