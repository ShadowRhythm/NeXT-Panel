{include file='admin/header.tpl' page_title='流量结转记录' page_section='日志' page_subtitle='查看用户的套餐流量结转记录'}

<div class="page-wrapper">
    <div class="container-xl next-page-header-moved">
        <div class="page-header d-print-none next-page-header-moved">
            <div class="row align-items-center">
                <div class="col">
                    <h2 class="page-title">
                        <span class="home-title">流量结转记录</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">查看用户的套餐流量结转记录</span>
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
        tableConfig.ajax = {
            url: '/admin/traffic_rollover/ajax',
            type: 'POST',
            dataSrc: function (json) { return json.rollover_logs; }
        };
        tableConfig.serverSide = true;
        tableConfig.order = [
            [0, 'desc']
        ];
        if (DataTable && DataTable.render && typeof DataTable.render.text === 'function') {
            tableConfig.columnDefs = [
                {
                    targets: '_all',
                    render: DataTable.render.text()
                }
            ];
        }

        let table = new DataTable('#data-table', tableConfig);

        function loadTable() {
            table;
        }

        loadTable();
    </script>

    {include file='admin/footer.tpl'}
