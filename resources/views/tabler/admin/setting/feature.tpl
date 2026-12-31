{include file='admin/header.tpl' page_title='其他设置' page_section='管理' page_subtitle='设置站点的其他设置'}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none">
            <div class="row align-items-center">
                <div class="col next-page-header-moved">
                    <h2 class="page-title">
                        <span class="home-title">其他设置</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">设置站点的其他设置</span>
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
                                    <a href="#display" class="nav-link active" data-bs-toggle="tab">功能显示</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#log" class="nav-link" data-bs-toggle="tab">用户日志</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#checkin" class="nav-link" data-bs-toggle="tab">签到</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#account" class="nav-link" data-bs-toggle="tab">用户账号</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#login_security" class="nav-link" data-bs-toggle="tab">登录安全</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#traffic_exchange" class="nav-link" data-bs-toggle="tab">流量兑换等级</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#user_ipv6" class="nav-link" data-bs-toggle="tab">独立 IPv6</a>
                                </li>
                            </ul>
                        </div>
                        <div class="card-body">
                            <div class="tab-content">
                                <div class="tab-pane active show" id="display">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">显示用户审计记录</label>
                                            <div class="col">
                                                <select id="display_detect_log" class="col form-select"
                                                        value="{$settings['display_detect_log']}">
                                                    <option value="0"
                                                            {if ! $settings['display_detect_log']}selected{/if}>关闭
                                                    </option>
                                                    <option value="1" {if $settings['display_detect_log']}selected{/if}>
                                                        开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">显示文档</label>
                                            <div class="col">
                                                <select id="display_docs" class="col form-select"
                                                        value="{$settings['display_docs']}">
                                                    <option value="0" {if ! $settings['display_docs']}selected{/if}>
                                                        关闭
                                                    </option>
                                                    <option value="1" {if $settings['display_docs']}selected{/if}>开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">文档仅付费用户可见</label>
                                            <div class="col">
                                                <select id="display_docs_only_for_paid_user" class="col form-select"
                                                        value="{$settings['display_docs_only_for_paid_user']}">
                                                    <option value="0"
                                                            {if ! $settings['display_docs_only_for_paid_user']}selected{/if}>
                                                        关闭
                                                    </option>
                                                    <option value="1"
                                                            {if $settings['display_docs_only_for_paid_user']}selected{/if}>
                                                        开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="log">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">启用每小时使用流量日志</label>
                                            <div class="col">
                                                <select id="traffic_log" class="col form-select"
                                                        value="{$settings['traffic_log']}">
                                                    <option value="0" {if ! $settings['traffic_log']}selected{/if}>
                                                        关闭
                                                    </option>
                                                    <option value="1" {if $settings['traffic_log']}selected{/if}>开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">流量日志保留天数</label>
                                            <div class="col">
                                                <input id="traffic_log_retention_days" type="text" class="form-control"
                                                       value="{$settings['traffic_log_retention_days']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">启用订阅日志</label>
                                            <div class="col">
                                                <select id="subscribe_log" class="col form-select"
                                                        value="{$settings['subscribe_log']}">
                                                    <option value="0" {if ! $settings['subscribe_log']}selected{/if}>
                                                        关闭
                                                    </option>
                                                    <option value="1" {if $settings['subscribe_log']}selected{/if}>
                                                        开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">订阅日志保留天数</label>
                                            <div class="col">
                                                <input id="subscribe_log_retention_days" type="text"
                                                       class="form-control"
                                                       value="{$settings['subscribe_log_retention_days']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">通知用户新IP订阅</label>
                                            <div class="col">
                                                <select id="notify_new_subscribe" class="col form-select"
                                                        value="{$settings['notify_new_subscribe']}">
                                                    <option value="0"
                                                            {if ! $settings['notify_new_subscribe']}selected{/if}>关闭
                                                    </option>
                                                    <option value="1"
                                                            {if $settings['notify_new_subscribe']}selected{/if}>开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">启用登录日志</label>
                                            <div class="col">
                                                <select id="login_log" class="col form-select"
                                                        value="{$settings['login_log']}">
                                                    <option value="0" {if ! $settings['login_log']}selected{/if}>关闭
                                                    </option>
                                                    <option value="1" {if $settings['login_log']}selected{/if}>开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">通知用户新IP登录</label>
                                            <div class="col">
                                                <select id="notify_new_login" class="col form-select"
                                                        value="{$settings['notify_new_login']}">
                                                    <option value="0" {if ! $settings['notify_new_login']}selected{/if}>
                                                        关闭
                                                    </option>
                                                    <option value="1" {if $settings['notify_new_login']}selected{/if}>
                                                        开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="checkin">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">启用签到</label>
                                            <div class="col">
                                                <select id="enable_checkin" class="col form-select"
                                                        value="{$settings['enable_checkin']}">
                                                    <option value="0" {if ! $settings['enable_checkin']}selected{/if}>
                                                        关闭
                                                    </option>
                                                    <option value="1" {if $settings['enable_checkin']}selected{/if}>开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">签到最少流量（MB）</label>
                                            <div class="col">
                                                <input id="checkin_min" type="text" class="form-control"
                                                       value="{$settings['checkin_min']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">签到最多流量（MB）</label>
                                            <div class="col">
                                                <input id="checkin_max" type="text"
                                                       class="form-control"
                                                       value="{$settings['checkin_max']}">
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="account">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">等级到期重置为的流量(GB，小于0不重置)</label>
                                            <div class="col">
                                                <input id="class_expire_reset_traffic" type="text" class="form-control"
                                                       value="{$settings['class_expire_reset_traffic']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">允许用户注销账户</label>
                                            <div class="col">
                                                <select id="enable_kill" class="col form-select"
                                                        value="{$settings['enable_kill']}">
                                                    <option value="0" {if ! $settings['enable_kill']}selected{/if}>关闭
                                                    </option>
                                                    <option value="1" {if $settings['enable_kill']}selected{/if}>开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">允许用户修改账户邮箱</label>
                                            <div class="col">
                                                <select id="enable_change_email" class="col form-select"
                                                        value="{$settings['enable_change_email']}">
                                                    <option value="0"
                                                            {if ! $settings['enable_change_email']}selected{/if}>关闭
                                                    </option>
                                                    <option value="1"
                                                            {if $settings['enable_change_email']}selected{/if}>开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">流量不足提醒模式（可填 false/per/mb）</label>
                                            <div class="col">
                                                <input id="notify_limit_mode" type="text" class="form-control"
                                                       value="{$settings['notify_limit_mode']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">流量不足提醒阈值(百分比或MB)</label>
                                            <div class="col">
                                                <input id="notify_limit_value" type="text" class="form-control"
                                                       value="{$settings['notify_limit_value']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">流量耗尽用户限速至1Mbps</label>
                                            <div class="col">
                                                <select id="keep_connect" class="col form-select"
                                                        value="{$settings['keep_connect']}">
                                                    <option value="0" {if ! $settings['keep_connect']}selected{/if}>关闭
                                                    </option>
                                                    <option value="1" {if $settings['keep_connect']}selected{/if}>开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="login_security">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">登录绑定IP</label>
                                            <div class="col">
                                                <select id="enable_login_bind_ip" class="col form-select"
                                                        value="{$settings['enable_login_bind_ip']}">
                                                    <option value="0"
                                                            {if ! $settings['enable_login_bind_ip']}selected{/if}>关闭
                                                    </option>
                                                    <option value="1"
                                                            {if $settings['enable_login_bind_ip']}selected{/if}>开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">登录绑定设备</label>
                                            <div class="col">
                                                <select id="enable_login_bind_device" class="col form-select"
                                                        value="{$settings['enable_login_bind_device']}">
                                                    <option value="0"
                                                            {if ! $settings['enable_login_bind_device']}selected{/if}>关闭
                                                    </option>
                                                    <option value="1"
                                                            {if $settings['enable_login_bind_device']}selected{/if}>开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">记住登录天数</label>
                                            <div class="col">
                                                <input id="rememberMeDuration" type="text" class="form-control"
                                                       value="{$settings['rememberMeDuration']}">
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="traffic_exchange">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">启用流量兑换等级</label>
                                            <div class="col">
                                                <select id="enable_traffic_exchange_class" class="col form-select"
                                                        value="{$settings['enable_traffic_exchange_class']}">
                                                    <option value="0"
                                                            {if ! $settings['enable_traffic_exchange_class']}selected{/if}>关闭
                                                    </option>
                                                    <option value="1"
                                                            {if $settings['enable_traffic_exchange_class']}selected{/if}>开启
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">等级兑换规则（JSON）</label>
                                            <div class="col">
                                                <textarea id="traffic_exchange_class_rates" class="form-control font-monospace"
                                                          rows="4">{$settings['traffic_exchange_class_rates']|escape}</textarea>
                                                <div class="form-hint">
                                                    支持按等级配置每日消耗流量与限速/IP/分组，例如：
                                                    <code>{literal}{"1":{"gb_per_day":10,"speed_limit":0,"ip_limit":0,"node_group":0}}{/literal}</code>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">单次兑换最少天数</label>
                                            <div class="col">
                                                <input id="traffic_exchange_min_days" type="number" min="1" class="form-control"
                                                       value="{$settings['traffic_exchange_min_days']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">单次兑换最多天数</label>
                                            <div class="col">
                                                <input id="traffic_exchange_max_days" type="number" min="1" class="form-control"
                                                       value="{$settings['traffic_exchange_max_days']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">兑换后保底保留流量（GB）</label>
                                            <div class="col">
                                                <input id="traffic_exchange_min_remain_gb" type="number" min="0" class="form-control"
                                                       value="{$settings['traffic_exchange_min_remain_gb']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">两次兑换冷却天数（0不限制）</label>
                                            <div class="col">
                                                <input id="traffic_exchange_cooldown_days" type="number" min="0" class="form-control"
                                                       value="{$settings['traffic_exchange_cooldown_days']}">
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="user_ipv6">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">更换 IP 冷却时间（秒，0不限制）</label>
                                            <div class="col">
                                                <input id="user_ipv6_rotate_cooldown" type="number" min="0" class="form-control"
                                                       value="{$settings['user_ipv6_rotate_cooldown']|default:60}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">单节点每日更换次数上限（0不限制）</label>
                                            <div class="col">
                                                <input id="user_ipv6_rotate_daily_limit" type="number" min="0" class="form-control"
                                                       value="{$settings['user_ipv6_rotate_daily_limit']|default:5}">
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
                    url: '/admin/setting/feature',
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
