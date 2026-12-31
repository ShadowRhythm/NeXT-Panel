{include file='admin/header.tpl' page_title='站点概况' page_subtitle='Overview'}

<div class="page-wrapper">
    <div class="page-header d-print-none">
        <div class="container-xl">
            <div class="row g-2 align-items-center">
                <div class="col next-page-header-moved">
                    <div class="page-pretitle">Overview</div>
                    <h2 class="page-title">
                        <span class="home-title">站点概况</span>
                    </h2>
                </div>
                <div class="col-auto ms-auto d-print-none">
                    <div class="btn-list">
                        <a href="/admin/analytics" class="btn d-none d-sm-inline-flex align-items-center">
                            <i class="ti ti-chart-bar icon me-1"></i>
                            运营分析
                        </a>
                        <a href="/admin/user" class="btn btn-primary d-none d-sm-inline-flex align-items-center">
                            <i class="ti ti-users icon me-1"></i>
                            用户列表
                        </a>
                        <a href="/admin/user" class="btn btn-primary btn-icon d-sm-none" aria-label="用户列表">
                            <i class="ti ti-users icon"></i>
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            <div class="row row-deck row-cards">
                <div class="col-12">
                    <div class="row row-deck row-cards">
                        <div class="col-sm-6 col-lg-3">
                            <div class="card next-kpi-card">
                                <div class="card-body">
                                    <div class="next-kpi-header">
                                        <div class="next-kpi-label">本日流水</div>
                                        <span class="next-kpi-icon bg-azure-lt text-azure">
                                            <i class="ti ti-calendar-event icon"></i>
                                        </span>
                                    </div>
                                    <div class="next-kpi-value">￥{$today_income}</div>
                                    <div class="next-kpi-meta">
                                        <span>今日实收统计</span>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card next-kpi-card">
                                <div class="card-body">
                                    <div class="next-kpi-header">
                                        <div class="next-kpi-label">昨日流水</div>
                                        <span class="next-kpi-icon bg-blue-lt text-blue">
                                            <i class="ti ti-calendar-minus icon"></i>
                                        </span>
                                    </div>
                                    <div class="next-kpi-value">￥{$yesterday_income}</div>
                                    <div class="next-kpi-meta">
                                        <span>上一自然日实收</span>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card next-kpi-card">
                                <div class="card-body">
                                    <div class="next-kpi-header">
                                        <div class="next-kpi-label">本月流水</div>
                                        <span class="next-kpi-icon bg-yellow-lt text-yellow">
                                            <i class="ti ti-calendar-stats icon"></i>
                                        </span>
                                    </div>
                                    <div class="next-kpi-value">￥{$this_month_income}</div>
                                    <div class="next-kpi-meta">
                                        <span>当月累计实收</span>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6 col-lg-3">
                            <div class="card next-kpi-card">
                                <div class="card-body">
                                    <div class="next-kpi-header">
                                        <div class="next-kpi-label">累计流水</div>
                                        <span class="next-kpi-icon bg-red-lt text-red">
                                            <i class="ti ti-calendar-plus icon"></i>
                                        </span>
                                    </div>
                                    <div class="next-kpi-value">￥{$total_income}</div>
                                    <div class="next-kpi-meta">
                                        <span>历史总计实收</span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-sm-12 col-md-6">
                    <div class="card">
                        <div class="card-header">
                            <h3 class="card-title">{$total_user} 位用户的签到情况</h3>
                        </div>
                        <div class="card-body">
                            <div id="check-in"></div>
                        </div>
                    </div>
                </div>
                <div class="col-sm-12 col-md-6">
                    <div class="card">
                        <div class="card-header">
                            <h3 class="card-title">{$total_node} 个服务器的在线情况</h3>
                        </div>
                        <div class="card-body">
                            <div id="node-online"></div>
                        </div>
                    </div>
                </div>
                <div class="col-sm-12 col-md-6">
                    <div class="card">
                        <div class="card-header">
                            <h3 class="card-title">闲置账户</h3>
                        </div>
                        <div class="card-body">
                            <div id="user-inactive"></div>
                        </div>
                    </div>
                </div>
                <div class="col-sm-12 col-md-6">
                    <div class="card">
                        <div class="card-header">
                            <h3 class="card-title">流量用量</h3>
                        </div>
                        <div class="card-body">
                            <div id="traffic-usage"></div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener("DOMContentLoaded", function () {
            if (!window.ApexCharts) return;

            const isDark = (document.body.getAttribute('data-bs-theme') || document.documentElement.getAttribute('data-bs-theme')) === 'dark';
            const rootStyles = getComputedStyle(document.body);
            const surfaceColor = (rootStyles.getPropertyValue('--tblr-bg-surface') || '').trim() || (isDark ? '#1b1f26' : '#ffffff');
            const legendColor = (rootStyles.getPropertyValue('--tblr-secondary-color') || '').trim() || (isDark ? '#a0a8b5' : '#4b5563');

            function renderDonut(elId, series, labels, colors, dashArray) {
                const el = document.getElementById(elId);
                if (!el) return;
                new ApexCharts(el, {
                    chart: {
                        type: "donut",
                        fontFamily: 'inherit',
                        background: 'transparent',
                        foreColor: legendColor,
                        height: 300,
                        sparkline: {
                            enabled: true
                        },
                        animations: {
                            enabled: false
                        },
                    },
                    theme: {
                        mode: isDark ? 'dark' : 'light'
                    },
                    stroke: {
                        show: true,
                        colors: [surfaceColor],
                        width: 2
                    },
                    fill: {
                        opacity: 1,
                    },
                    series: series,
                    labels: labels,
                    grid: {
                        strokeDashArray: dashArray,
                    },
                    colors: colors,
                    legend: {
                        show: true,
                        position: 'bottom',
                        offsetY: 8,
                        labels: {
                            colors: legendColor,
                            useSeriesColors: false
                        },
                        markers: {
                            width: 10,
                            height: 10,
                            radius: 100,
                            strokeWidth: 0,
                            strokeColor: 'transparent',
                        },
                        itemMargin: {
                            horizontal: 10,
                            vertical: 8
                        },
                    },
                    tooltip: {
                        theme: isDark ? 'dark' : 'light',
                        fillSeriesColor: false
                    },
                }).render();
            }

            renderDonut(
                'check-in',
                [{$total_user-$checkin_user}, {$checkin_user-$today_checkin_user}, {$today_checkin_user}],
                ["没有签到", "曾经签到", "今日签到"],
                [tabler.tabler.getColor("azure"), tabler.tabler.getColor("cyan"), tabler.tabler.getColor("orange")],
                3
            );

            renderDonut(
                'node-online',
                [{$alive_node}, {$total_node-$alive_node}],
                ["在线", "离线"],
                [tabler.tabler.getColor("lime"), tabler.tabler.getColor("red")],
                2
            );

            renderDonut(
                'user-inactive',
                [{$inactive_user}, {$active_user}],
                ["闲置账户", "活动账户"],
                [tabler.tabler.getColor("yellow"), tabler.tabler.getColor("lime")],
                4
            );

            renderDonut(
                'traffic-usage',
                [{$raw_today_traffic}, {$raw_last_traffic}, {$raw_unused_traffic}],
                ["今日已用({$today_traffic})", "过去已用({$last_traffic})", "剩余流量({$unused_traffic})"],
                [tabler.tabler.getColor("green"), tabler.tabler.getColor("lime"), tabler.tabler.getColor("yellow")],
                3
            );
        });
    </script>

    <script src="//{$config['jsdelivr_url']}/npm/@tabler/core@latest/dist/libs/apexcharts/dist/apexcharts.min.js"></script>

    {include file='admin/footer.tpl'}
