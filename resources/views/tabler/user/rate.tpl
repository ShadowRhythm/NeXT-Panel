{include file='user/header.tpl' page_title='user.rate_title'|trans page_section='common.usage'|trans page_subtitle='user.rate_subtitle'|trans}

<div class="page-wrapper">
    <div class="container-xl next-page-header-moved">
        <div class="page-header d-print-none next-page-header-moved">
            <div class="row align-items-center">
                <div class="col">
                    <h2 class="page-title">
                        <span class="home-title">{trans key='user.rate_title'}</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">{trans key='user.rate_subtitle'}</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            <div class="row row-deck row-cards">
                <div class="col-sm-12 col-lg-12">
                    <div class="card">
                        <div class="card-body">
                            <div class="d-flex">
                                <h3 class="card-title">{trans key='user.rate_chart'}</h3>
                                <div class="ms-auto">
                                    <div class="dropdown">
                                        <a id="dropdown-toggle" class="dropdown-toggle text-secondary" href="#" data-bs-toggle="dropdown"
                                           aria-haspopup="true" aria-expanded="false">{$node_list[0]['name']}</a>
                                        <div class="dropdown-menu dropdown-menu-end">
                                            {foreach $node_list as $node}
                                            <a class="dropdown-item" hx-post="/user/rate" hx-swap="none"
                                                hx-vals='{ "node_id": "{$node['id']}" }'>
                                                {$node['name']}
                                            </a>
                                            {/foreach}
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div id="rate-chart" dir="ltr"></div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        document.body.addEventListener("drawChart", function(evt) {
            const isDark = (document.body.getAttribute('data-bs-theme') || document.documentElement.getAttribute('data-bs-theme')) === 'dark';
            const foreColor = isDark ? '#a0a8b5' : '#4b5563';
            const gridColor = isDark ? 'rgba(255, 255, 255, 0.08)' : 'rgba(24, 36, 51, 0.08)';
            let chart = window.ApexCharts && new ApexCharts(document.getElementById('rate-chart'), {
                chart: {
                    type: "bar",
                    fontFamily: 'inherit',
                    background: 'transparent',
                    foreColor: foreColor,
                    height: '250%',
                    parentHeightOffset: 0,
                    toolbar: {
                        show: false,
                    },
                    animations: {
                        enabled: false,
                    },
                },
                theme: {
                    mode: isDark ? 'dark' : 'light',
                },
                plotOptions: {
                    bar: {
                        columnWidth: '70%',
                        borderRadius: 5,
                        dataLabels: {
                            position: 'top'
                        }
                    }
                },
                dataLabels: {
                    enabled: true,
                    style: {
                        fontSize: '13px',
                        colors: [isDark ? '#e6e9ee' : '#1f2937'],
                    }
                },
                fill: {
                    opacity: 1,
                },
                series: [{
                    name: "{trans key='user.rate_multiplier' escape='js'}",
                    data: []
                }],
                tooltip: {
                    theme: isDark ? 'dark' : 'light'
                },
                grid: {
                    borderColor: gridColor,
                    padding: {
                        top: -10,
                        right: 12,
                        left: 12,
                        bottom: -4
                    },
                    strokeDashArray: 4,
                },
                xaxis: {
                    title: {
                        text: "{trans key='user.hour' escape='js'}",
                    },
                    labels: {
                        padding: 0,
                    },
                    tooltip: {
                        enabled: false
                    },
                    axisBorder: {
                        show: false,
                    },
                    categories: ['00', '01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12',
                        '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23'],
                },
                yaxis: {
                    title: {
                        text: "{trans key='user.rate_multiplier' escape='js'}",
                        rotate: 0,
                    },
                    labels: {
                        padding: 4,
                    },
                },
                colors: [tabler.tabler.getColor("azure")],
                legend: {
                    show: false,
                },
            });
            document.getElementById('dropdown-toggle').innerHTML = evt.detail.msg;
            chart.render();
            chart.updateOptions({
                series: [{
                    name: "{trans key='user.rate_multiplier' escape='js'}",
                    data: evt.detail.data
                }],
            });
        })
    </script>

    <script src="//{$config['jsdelivr_url']}/npm/@tabler/core@latest/dist/libs/apexcharts/dist/apexcharts.min.js"></script>

{include file='user/footer.tpl'}
