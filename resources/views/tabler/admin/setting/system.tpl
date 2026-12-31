{include file='admin/header.tpl' page_title='系统设置' page_section='管理' page_subtitle='设置站点的基础系统配置'}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none">
            <div class="row align-items-center">
                <div class="col next-page-header-moved">
                    <h2 class="page-title">
                        <span class="home-title">系统设置</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">设置站点的基础系统配置</span>
                    </div>
                </div>
                <div class="col-auto ms-auto d-print-none">
                    <div class="btn-list">
                        <a id="save-setting" href="#" class="btn btn-primary">
                            <i class="icon ti ti-device-floppy"></i>
                            保存
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            <div class="row row-deck row-cards">
                <div class="col-md-12">
                    <div class="card">
                        <div class="card-header">
                            <ul class="nav nav-tabs card-header-tabs" data-bs-toggle="tabs">
                                <li class="nav-item">
                                    <a href="#site" class="nav-link active" data-bs-toggle="tab">站点</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#rate_limit" class="nav-link" data-bs-toggle="tab">访问限流</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#geoip" class="nav-link" data-bs-toggle="tab">GeoIP</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#cdn_storage" class="nav-link" data-bs-toggle="tab">CDN 与存储</a>
                                </li>
                            </ul>
                        </div>
                        <div class="card-body">
                            <div class="tab-content">
                                <div class="tab-pane active show" id="site">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">站点名称</label>
                                            <div class="col">
                                                <input id="appName" type="text" class="form-control"
                                                       value="{$settings['appName']|escape}">
                                                <small class="text-muted">留空则沿用 .config.php 中的 appName</small>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">站点 LOGO 地址</label>
                                            <div class="col">
                                                <input id="site_logo" type="text" class="form-control"
                                                       placeholder="/images/uim-logo-round_96x96.png"
                                                       value="{$settings['site_logo']|escape}">
                                                <small class="text-muted">支持 https://、http:// 或 / 开头；留空使用自带默认图标</small>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">浏览器标签图标 (Favicon)</label>
                                            <div class="col">
                                                <input id="site_icon" type="text" class="form-control"
                                                       placeholder="/favicon.ico"
                                                       value="{$settings['site_icon']|escape}">
                                                <small class="text-muted">支持 https://、http:// 或 / 开头；留空使用 /favicon.ico</small>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">默认主题</label>
                                            <div class="col">
                                                <select id="theme" class="col form-select">
                                                    {foreach $themes as $t}
                                                        <option value="{$t|escape}" {if $settings['theme'] === $t}selected{/if}>{$t|escape}</option>
                                                    {/foreach}
                                                </select>
                                                <small class="text-muted">新访客及未单独设置主题的用户将使用此默认主题</small>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">默认语言</label>
                                            <div class="col">
                                                <select id="locale" class="col form-select">
                                                    {foreach $locales as $code}
                                                        <option value="{$code|escape}" {if $settings['locale'] === $code}selected{/if}>{$code|escape}</option>
                                                    {/foreach}
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">自动检测浏览器语言</label>
                                            <div class="col">
                                                <select id="locale_auto_detect" class="col form-select">
                                                    <option value="0" {if ! $settings['locale_auto_detect']}selected{/if}>关闭</option>
                                                    <option value="1" {if $settings['locale_auto_detect']}selected{/if}>开启</option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">跳转延时（毫秒）</label>
                                            <div class="col">
                                                <input id="jump_delay" type="number" min="0" class="form-control"
                                                       value="{$settings['jump_delay']}">
                                            </div>
                                        </div>
                                        <hr class="my-4">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">开启 WebAPI（节点接口）</label>
                                            <div class="col">
                                                <select id="webAPI" class="col form-select">
                                                    <option value="0" {if ! $settings['webAPI']}selected{/if}>关闭</option>
                                                    <option value="1" {if $settings['webAPI']}selected{/if}>开启</option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">WebAPI 校验节点来源 IP</label>
                                            <div class="col">
                                                <select id="checkNodeIp" class="col form-select">
                                                    <option value="0" {if ! $settings['checkNodeIp']}selected{/if}>关闭</option>
                                                    <option value="1" {if $settings['checkNodeIp']}selected{/if}>开启</option>
                                                </select>
                                                <small class="text-muted">开启后仅允许节点表记录的 IPv4 / IPv6 或本机回环地址请求节点接口</small>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="rate_limit">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">开启API访问限流</label>
                                            <div class="col">
                                                <select id="enable_rate_limit" class="col form-select"
                                                        value="{$settings['enable_rate_limit']}">
                                                    <option value="0"
                                                            {if ! $settings['enable_rate_limit']}selected{/if}>关闭
                                                    </option>
                                                    <option value="1"
                                                            {if $settings['enable_rate_limit']}selected{/if}>开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">订阅-每IP每分钟请求限制</label>
                                            <div class="col">
                                                <input id="rate_limit_sub_ip" type="text" class="form-control"
                                                       value="{$settings['rate_limit_sub_ip']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">订阅-每用户每分钟请求限制</label>
                                            <div class="col">
                                                <input id="rate_limit_sub" type="text" class="form-control"
                                                       value="{$settings['rate_limit_sub']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">WebAPI-每IP每分钟请求限制</label>
                                            <div class="col">
                                                <input id="rate_limit_webapi_ip" type="text" class="form-control"
                                                       value="{$settings['rate_limit_webapi_ip']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">WebAPI全局每分钟请求限制</label>
                                            <div class="col">
                                                <input id="rate_limit_webapi" type="text" class="form-control"
                                                       value="{$settings['rate_limit_webapi']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">用户API-每IP每分钟请求限制</label>
                                            <div class="col">
                                                <input id="rate_limit_user_api_ip" type="text" class="form-control"
                                                       value="{$settings['rate_limit_user_api_ip']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">用户API-每用户每分钟请求限制</label>
                                            <div class="col">
                                                <input id="rate_limit_user_api" type="text" class="form-control"
                                                       value="{$settings['rate_limit_user_api']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">管理API-每IP每分钟请求限制</label>
                                            <div class="col">
                                                <input id="rate_limit_admin_api_ip" type="text" class="form-control"
                                                       value="{$settings['rate_limit_admin_api_ip']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">管理API-每管理员每分钟请求限制</label>
                                            <div class="col">
                                                <input id="rate_limit_admin_api" type="text" class="form-control"
                                                       value="{$settings['rate_limit_admin_api']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">节点API-每IP每分钟请求限制</label>
                                            <div class="col">
                                                <input id="rate_limit_node_api_ip" type="text" class="form-control"
                                                       value="{$settings['rate_limit_node_api_ip']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">节点API-每节点每分钟请求限制</label>
                                            <div class="col">
                                                <input id="rate_limit_node_api" type="text" class="form-control"
                                                       value="{$settings['rate_limit_node_api']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">登录-每IP每分钟请求限制</label>
                                            <div class="col">
                                                <input id="rate_limit_login_ip" type="text" class="form-control"
                                                       value="{$settings['rate_limit_login_ip']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">注册-每IP每小时请求限制</label>
                                            <div class="col">
                                                <input id="rate_limit_register_ip" type="text" class="form-control"
                                                       value="{$settings['rate_limit_register_ip']}">
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="geoip">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">Maxmind Account ID</label>
                                            <div class="col">
                                                <input id="maxmind_account_id" type="text" class="form-control"
                                                       value="{$settings['maxmind_account_id']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">Maxmind License Key</label>
                                            <div class="col">
                                                <input id="maxmind_license_key" type="text" class="form-control"
                                                       value="{$settings['maxmind_license_key']}">
                                            </div>
                                        </div>
                                        {if $maxmind_info !== null}
                                        <div class="form-group mb-3 row">
                                            <div class="col offset-3">
                                                <span class="badge bg-green-lt">GeoLite2-City 最后更新：{$maxmind_info}</span>
                                            </div>
                                        </div>
                                        {else}
                                        <div class="form-group mb-3 row">
                                            <div class="col offset-3">
                                                <span class="badge bg-secondary-lt">GeoLite2-City 未下载</span>
                                            </div>
                                        </div>
                                        {/if}
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">GeoIP显示语言（en/zh-CN）</label>
                                            <div class="col">
                                                <input id="geoip_locale" type="text" class="form-control"
                                                       value="{$settings['geoip_locale']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">qqwry.ipdb 下载地址</label>
                                            <div class="col">
                                                <input id="qqwry_ipdb_url" type="text" class="form-control"
                                                       placeholder="https://github.com/nmgliangwei/qqwry.ipdb/releases/latest/download/qqwry.ipdb"
                                                       value="{$settings['qqwry_ipdb_url']}">
                                                <small class="text-muted">支持 GitHub Releases 或 CDN 直链（如 https://unpkg.com/qqwry.ipdb/qqwry.ipdb），留空则不自动更新。每日自动下载更新。</small>
                                                {if $ipdb_info !== null}
                                                <span class="badge bg-green-lt mt-1">qqwry.ipdb 构建时间：{$ipdb_info}</span>
                                                {else}
                                                <span class="badge bg-secondary-lt mt-1">qqwry.ipdb 未下载</span>
                                                {/if}
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="cdn_storage">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">jsDelivr CDN节点（可选 cdn.jsdelivr.net/fastly.jsdelivr.net/testingcf.jsdelivr.net）</label>
                                            <div class="col">
                                                <input id="jsdelivr_url" type="text" class="form-control"
                                                       value="{$settings['jsdelivr_url']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">GitHub Access Token</label>
                                            <div class="col">
                                                <input id="github_access_token" type="text" class="form-control"
                                                       value="{$settings['github_access_token']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">使用Cloudflare R2存储客户端</label>
                                            <div class="col">
                                                <select id="enable_r2_client_download" class="col form-select"
                                                        value="{$settings['enable_r2_client_download']}">
                                                    <option value="0"
                                                            {if ! $settings['enable_r2_client_download']}selected{/if}>关闭
                                                    </option>
                                                    <option value="1"
                                                            {if $settings['enable_r2_client_download']}selected{/if}>开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">R2 Bucket名称</label>
                                            <div class="col">
                                                <input id="r2_bucket_name" type="text" class="form-control"
                                                       value="{$settings['r2_bucket_name']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">R2 Account ID</label>
                                            <div class="col">
                                                <input id="r2_account_id" type="text" class="form-control"
                                                       value="{$settings['r2_account_id']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">R2 Access Key ID</label>
                                            <div class="col">
                                                <input id="r2_access_key_id" type="text" class="form-control"
                                                       value="{$settings['r2_access_key_id']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">R2 Access Key Secret</label>
                                            <div class="col">
                                                <input id="r2_access_key_secret" type="text" class="form-control"
                                                       value="{$settings['r2_access_key_secret']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">R2下载超时(秒)</label>
                                            <div class="col">
                                                <input id="r2_client_download_timeout" type="text" class="form-control"
                                                       value="{$settings['r2_client_download_timeout']}">
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script>
            $("#save-setting").click(function () {
                $.ajax({
                    url: '/admin/setting/system',
                    type: 'POST',
                    dataType: "json",
                    data: {
                        {foreach $update_field as $key}
                        {$key}: $('#{$key}').val(),
                        {/foreach}
                    },
                    success: function (data) {
                        if (data.ret === 1) {
                            $('#success-message').text(data.msg);
                            successDialog.show();
                        } else {
                            $('#fail-message').text(data.msg);
                            failDialog.show();
                        }
                    }
                })
            });
        </script>

        {include file='admin/footer.tpl'}
