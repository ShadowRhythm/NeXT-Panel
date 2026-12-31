{include file='admin/header.tpl' page_title='系统状态' page_section='管理' page_subtitle='查看系统的运行状态'}

<div class="page-wrapper">
    <div class="container-xl next-page-header-moved">
        <div class="page-header d-print-none next-page-header-moved">
            <div class="row align-items-center">
                <div class="col">
                    <h2 class="page-title">
                        <span class="home-title">系统状态</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">查看系统的运行状态</span>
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
                            <table class="table table-transparent table-responsive">
                                <tr>
                                    <td>SSPanel-UIM 版本</td>
                                    <td class="text-end" id="version"><a href="#" id="version_check">{$version} </a>
                                    </td>
                                </tr>
                                <tr>
                                    <td>数据库版本</td>
                                    <td class="text-end">{$db_version}</td>
                                </tr>
                                <tr>
                                    <td>最后一次每日任务执行时间</td>
                                    <td class="text-end">{$last_daily_job_time}</td>
                                </tr>
                                <tr>
                                    <td>每日任务执行状态</td>
                                    <td class="text-end">
                                        {if $last_daily_job_status === 'success'}
                                            <span class="badge bg-green text-green-fg">正常完成</span>
                                        {else}
                                            <span class="badge bg-red text-red-fg" title="{$last_daily_job_status}">部分任务失败</span>
                                            <div class="text-secondary small mt-1">{$last_daily_job_status}</div>
                                        {/if}
                                    </td>
                                </tr>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        $('#version_check').click(function () {
            $.ajax({
                url: '/admin/system/check_update',
                type: 'POST',
                dataType: "json",
                success: function (data) {
                    if (data.is_upto_date) {
                        $('.badge').remove();
                        $('#version').append('<span class="badge bg-green text-green-fg">已是最新版本</span>');
                    } else {
                        $('.badge').remove();
                        $('#version').append('<span class="badge bg-red text-red-fg">有新版本 ' + data.latest_version + ' 可用</span>');
                    }
                }
            })
        });
    </script>

    {include file='admin/footer.tpl'}
