{include file='admin/header.tpl' page_title='节点列表' page_section='管理' page_subtitle='系统中所有节点的列表'}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none">
            <div class="row align-items-center">
                <div class="col next-page-header-moved">
                    <h2 class="page-title">
                        <span class="home-title">节点列表</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">
                            系统中所有节点的列表
                        </span>
                    </div>
                </div>
                <div class="col-auto ms-auto d-print-none">
                    <div class="btn-list">
                        <button class="btn btn-warning" onclick="upgradeAllNodes()">
                            <i class="icon ti ti-refresh me-1"></i>
                            升级所有节点服务端
                        </button>
                        <a href="/admin/node/create" class="btn btn-primary">
                            <i class="icon ti ti-plus"></i>
                            创建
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
                    <div class="card">
                        <div class="card-body border-bottom py-3">
                            <div class="row g-2 align-items-end">
                                <div class="col-6 col-sm-4 col-lg-2">
                                    <label class="form-label form-label-sm mb-1" for="filter-sort">类型</label>
                                    <select id="filter-sort" class="form-select form-select-sm node-filter">
                                        <option value="">全部类型</option>
                                        <option value="15">VLESS</option>
                                        <option value="14">Trojan</option>
                                        <option value="11">Vmess</option>
                                        <option value="2">TUIC</option>
                                        <option value="4">Hysteria2</option>
                                        <option value="5">AnyTLS</option>
                                        <option value="1">Shadowsocks2022</option>
                                        <option value="0">Shadowsocks</option>
                                        <option value="3">WireGuard</option>
                                    </select>
                                </div>
                                <div class="col-6 col-sm-4 col-lg-2">
                                    <label class="form-label form-label-sm mb-1" for="filter-class">等级</label>
                                    <select id="filter-class" class="form-select form-select-sm node-filter">
                                        <option value="">全部等级</option>
                                    </select>
                                </div>
                                <div class="col-6 col-sm-4 col-lg-2">
                                    <label class="form-label form-label-sm mb-1" for="filter-online">在线状态</label>
                                    <select id="filter-online" class="form-select form-select-sm node-filter">
                                        <option value="">全部状态</option>
                                        <option value="1">在线</option>
                                        <option value="0">未连接</option>
                                        <option value="-1">离线</option>
                                    </select>
                                </div>
                                <div class="col-6 col-sm-4 col-lg-2">
                                    <label class="form-label form-label-sm mb-1" for="filter-ipv6-status">IPv6 状态</label>
                                    <select id="filter-ipv6-status" class="form-select form-select-sm node-filter">
                                        <option value="">全部状态</option>
                                        <option value="1">正常</option>
                                        <option value="-1">异常回退</option>
                                        <option value="0">未上报</option>
                                        <option value="disabled">未开启</option>
                                    </select>
                                </div>
                                <div class="col-6 col-sm-4 col-lg-2">
                                    <label class="form-label form-label-sm mb-1" for="filter-type">显示状态</label>
                                    <select id="filter-type" class="form-select form-select-sm node-filter">
                                        <option value="">全部</option>
                                        <option value="1">显示</option>
                                        <option value="0">隐藏</option>
                                    </select>
                                </div>
                                <div class="col-6 col-sm-4 col-lg-2">
                                    <label class="form-label form-label-sm mb-1" for="filter-rate">倍率</label>
                                    <select id="filter-rate" class="form-select form-select-sm node-filter">
                                        <option value="">全部倍率</option>
                                    </select>
                                </div>
                                <div class="col-6 col-sm-4 col-lg-2 d-flex align-items-end">
                                    <button type="button" id="btn-reset-filters" class="btn btn-sm btn-outline-secondary w-100" disabled>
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
        function escapeFilterHtml(str) {
            return String(str)
                .replace(/&/g, '&amp;')
                .replace(/</g, '&lt;')
                .replace(/>/g, '&gt;')
                .replace(/"/g, '&quot;');
        }

        function syncNodeFilterOptions(nodes) {
            const classSelect = document.getElementById('filter-class');
            const rateSelect = document.getElementById('filter-rate');
            const classSet = new Set();
            const rateSet = new Set();

            nodes.forEach(function (node) {
                if (node.raw_node_class !== undefined && node.raw_node_class !== null) {
                    classSet.add(Number(node.raw_node_class));
                }
                if (node.raw_traffic_rate !== undefined && node.raw_traffic_rate !== null) {
                    rateSet.add(Number(Number(node.raw_traffic_rate).toFixed(2)));
                }
            });

            if (classSelect) {
                const prevClass = classSelect.value;
                const classes = Array.from(classSet).sort(function (a, b) { return a - b; });
                let html = '<option value="">全部等级</option>';
                classes.forEach(function (cls) {
                    html += '<option value="' + cls + '">Lv.' + cls + '</option>';
                });
                classSelect.innerHTML = html;
                if (prevClass !== '' && classes.map(String).includes(prevClass)) {
                    classSelect.value = prevClass;
                }
            }

            if (rateSelect) {
                const prevRate = rateSelect.value;
                const rates = Array.from(rateSet).sort(function (a, b) { return a - b; });
                let html = '<option value="">全部倍率</option>' +
                    '<optgroup label="条件">' +
                    '<option value="lt1">&lt; 1x（低倍率）</option>' +
                    '<option value="eq1">= 1x（标准）</option>' +
                    '<option value="gt1">&gt; 1x（高倍率）</option>' +
                    '<option value="dynamic">启用动态倍率</option>' +
                    '</optgroup>';
                if (rates.length > 0) {
                    html += '<optgroup label="具体倍率">';
                    rates.forEach(function (rate) {
                        const label = Number(rate.toFixed(2)) + 'x';
                        html += '<option value="exact:' + rate + '">' + escapeFilterHtml(label) + '</option>';
                    });
                    html += '</optgroup>';
                }
                rateSelect.innerHTML = html;
                if (prevRate !== '' && Array.from(rateSelect.options).some(function (opt) { return opt.value === prevRate; })) {
                    rateSelect.value = prevRate;
                }
            }

            updateResetFilterButton();
        }

        function updateResetFilterButton() {
            const btn = document.getElementById('btn-reset-filters');
            if (!btn) return;
            const hasFilter = Array.from(document.querySelectorAll('.node-filter')).some(function (el) {
                return el.value !== '';
            });
            btn.disabled = !hasFilter;
        }

        DataTable.ext.search.push(function (settings, searchData, index, rowData) {
            if (!settings || !settings.nTable || settings.nTable.id !== 'data-table' || !rowData) {
                return true;
            }

            const sortFilter = $('#filter-sort').val();
            if (sortFilter !== '' && String(rowData.raw_sort) !== sortFilter) {
                return false;
            }

            const classFilter = $('#filter-class').val();
            if (classFilter !== '' && String(rowData.raw_node_class) !== classFilter) {
                return false;
            }

            const onlineFilter = $('#filter-online').val();
            if (onlineFilter !== '' && String(rowData.raw_online_status) !== onlineFilter) {
                return false;
            }

            const ipv6StatusFilter = $('#filter-ipv6-status').val();
            if (ipv6StatusFilter !== '' && String(rowData.raw_user_ipv6_status) !== ipv6StatusFilter) {
                return false;
            }

            const typeFilter = $('#filter-type').val();
            if (typeFilter !== '' && String(rowData.raw_type) !== typeFilter) {
                return false;
            }

            const rateFilter = $('#filter-rate').val();
            if (rateFilter !== '') {
                const rate = Number(rowData.raw_traffic_rate);
                if (rateFilter === 'lt1' && !(rate < 1)) return false;
                if (rateFilter === 'eq1' && !(Math.abs(rate - 1) < 0.0001)) return false;
                if (rateFilter === 'gt1' && !(rate > 1)) return false;
                if (rateFilter === 'dynamic' && Number(rowData.raw_is_dynamic_rate) !== 1) return false;
                if (rateFilter.indexOf('exact:') === 0) {
                    const target = Number(rateFilter.slice(6));
                    if (!(Math.abs(rate - target) < 0.0001)) return false;
                }
            }

            return true;
        });

        tableConfig.ajax = {
            url: '/admin/node/ajax',
            type: 'POST',
            dataSrc: function (json) {
                const nodes = Array.isArray(json && json.nodes) ? json.nodes : [];
                syncNodeFilterOptions(nodes);
                return nodes;
            }
        };
        tableConfig.pageLength = 100;
        tableConfig.order = [
            [1, 'asc']
        ];
        tableConfig.columnDefs = [
            {
                targets: [0, -1],
                orderable: false
            },
        ];

        let table = new DataTable('#data-table', tableConfig);

        $('.node-filter').on('change', function () {
            updateResetFilterButton();
            table.draw();
        });

        $('#btn-reset-filters').on('click', function () {
            $('.node-filter').val('');
            updateResetFilterButton();
            table.draw();
        });

        function loadTable() {
            table;
        }

        function deleteNode(node_id) {
            $('#notice-message').text('确定删除此节点？');
            noticeDialog.show();
            $('#notice-confirm').off('click').on('click', function () {
                $.ajax({
                    url: "/admin/node/" + node_id,
                    type: 'DELETE',
                    dataType: "json",
                    success: function (data) {
                        if (data.ret === 1) {
                            $('#success-message').text(data.msg);
                            successDialog.show();
                            reloadTableAjax();
                        } else {
                            $('#fail-message').text(data.msg);
                            failDialog.show();
                        }
                    }
                })
            });
        }

        function copyNode(node_id) {
            $('#notice-message').text('确定复制此节点？');
            noticeDialog.show();
            $('#notice-confirm').off('click').on('click', function () {
                $.ajax({
                    url: "/admin/node/" + node_id + "/copy",
                    type: 'POST',
                    dataType: "json",
                    success: function (data) {
                        if (data.ret === 1) {
                            $('#success-message').text(data.msg);
                            successDialog.show();
                            reloadTableAjax();
                        } else {
                            $('#fail-message').text(data.msg);
                            failDialog.show();
                        }
                    }
                })
            });
        }

        function upgradeAllNodes() {
            $('#notice-message').text('确定触发所有节点服务端更新？所有节点后端将在下次心跳（约 60s 内）自动下载最新版并重启。');
            noticeDialog.show();
            $('#notice-confirm').off('click').on('click', function () {
                $.ajax({
                    url: "/admin/node/trigger_upgrade_all",
                    type: 'POST',
                    dataType: "json",
                    success: function (data) {
                        if (data.ret === 1) {
                            $('#success-message').text(data.msg);
                            successDialog.show();
                            reloadTableAjax();
                        } else {
                            $('#fail-message').text(data.msg);
                            failDialog.show();
                        }
                    }
                })
            });
        }

        function upgradeNode(node_id) {
            $('#notice-message').text('确定触发此节点后端更新？后端将在下次心跳（约 60s 内）自动下载最新版并重启。');
            noticeDialog.show();
            $('#notice-confirm').off('click').on('click', function () {
                $.ajax({
                    url: "/admin/node/" + node_id + "/trigger_upgrade",
                    type: 'POST',
                    dataType: "json",
                    success: function (data) {
                        if (data.ret === 1) {
                            $('#success-message').text(data.msg);
                            successDialog.show();
                            reloadTableAjax();
                        } else {
                            $('#fail-message').text(data.msg);
                            failDialog.show();
                        }
                    }
                })
            });
        }

        function restartNode(node_id) {
            $('#notice-message').text('确定重启此节点后端？后端将在下次心跳（约 60s 内）自动重启。');
            noticeDialog.show();
            $('#notice-confirm').off('click').on('click', function () {
                $.ajax({
                    url: "/admin/node/" + node_id + "/trigger_restart",
                    type: 'POST',
                    dataType: "json",
                    success: function (data) {
                        if (data.ret === 1) {
                            $('#success-message').text(data.msg);
                            successDialog.show();
                            reloadTableAjax();
                        } else {
                            $('#fail-message').text(data.msg);
                            failDialog.show();
                        }
                    }
                })
            });
        }

        function reloadTableAjax() {
            table.ajax.reload(null, false);
        }
        loadTable();
        {/literal}
    </script>

{include file='admin/footer.tpl'}
