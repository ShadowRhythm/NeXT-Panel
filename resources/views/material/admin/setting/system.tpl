{include file='admin/setting/header.tpl' title='系统设置' tabs=['site' => '站点', 'rate_limit' => '访问限流', 'geoip' => 'GeoIP', 'cdn_storage' => 'CDN 与存储']}

<div class="tab-pane fade active in" id="site">
    {include file='admin/setting/input.tpl' id='appName' label='站点名称（留空沿用 .config.php）'}
    {include file='admin/setting/input.tpl' id='site_logo' label='站点 LOGO 地址（以 http(s):// 或 / 开头）'}
    {include file='admin/setting/input.tpl' id='site_icon' label='浏览器图标地址（以 http(s):// 或 / 开头）'}
    <div class="form-group form-group-label">
        <label class="floating-label" for="theme">默认主题</label>
        <select class="form-control maxwidth-edit" id="theme">
            {foreach $themes as $t}
                <option value="{$t|escape}"{if $settings['theme'] === $t} selected{/if}>{$t|escape}</option>
            {/foreach}
        </select>
    </div>
    <div class="form-group form-group-label">
        <label class="floating-label" for="locale">默认语言</label>
        <select class="form-control maxwidth-edit" id="locale">
            {foreach $locales as $code}
                <option value="{$code|escape}"{if $settings['locale'] === $code} selected{/if}>{$code|escape}</option>
            {/foreach}
        </select>
    </div>
    {include file='admin/setting/select.tpl' id='locale_auto_detect' label='自动检测浏览器语言' options=[0 => '关闭', 1 => '开启']}
    {include file='admin/setting/input.tpl' id='jump_delay' label='跳转延时（毫秒）' type='number'}
    {include file='admin/setting/select.tpl' id='webAPI' label='开启 WebAPI（节点接口）' options=[0 => '关闭', 1 => '开启']}
    {include file='admin/setting/select.tpl' id='checkNodeIp' label='WebAPI 校验节点来源 IP' options=[0 => '关闭', 1 => '开启']}
</div>

<div class="tab-pane fade" id="rate_limit">
    {include file='admin/setting/select.tpl' id='enable_rate_limit' label='开启 API 访问限流' options=[0 => '关闭', 1 => '开启']}
    {include file='admin/setting/input.tpl' id='rate_limit_sub_ip' label='订阅 - 每 IP 每分钟请求限制' type='number'}
    {include file='admin/setting/input.tpl' id='rate_limit_sub' label='订阅 - 每用户每分钟请求限制' type='number'}
    {include file='admin/setting/input.tpl' id='rate_limit_webapi_ip' label='WebAPI - 每 IP 每分钟请求限制' type='number'}
    {include file='admin/setting/input.tpl' id='rate_limit_webapi' label='WebAPI 全局每分钟请求限制' type='number'}
    {include file='admin/setting/input.tpl' id='rate_limit_user_api_ip' label='用户 API - 每 IP 每分钟请求限制' type='number'}
    {include file='admin/setting/input.tpl' id='rate_limit_user_api' label='用户 API - 每用户每分钟请求限制' type='number'}
    {include file='admin/setting/input.tpl' id='rate_limit_admin_api_ip' label='管理 API - 每 IP 每分钟请求限制' type='number'}
    {include file='admin/setting/input.tpl' id='rate_limit_admin_api' label='管理 API - 每管理员每分钟请求限制' type='number'}
    {include file='admin/setting/input.tpl' id='rate_limit_node_api_ip' label='节点 API - 每 IP 每分钟请求限制' type='number'}
    {include file='admin/setting/input.tpl' id='rate_limit_node_api' label='节点 API - 每节点每分钟请求限制' type='number'}
    {include file='admin/setting/input.tpl' id='rate_limit_login_ip' label='登录 - 每 IP 每分钟请求限制' type='number'}
    {include file='admin/setting/input.tpl' id='rate_limit_register_ip' label='注册 - 每 IP 每小时请求限制' type='number'}
</div>

<div class="tab-pane fade" id="geoip">
    {include file='admin/setting/input.tpl' id='maxmind_account_id' label='MaxMind Account ID'}
    {include file='admin/setting/input.tpl' id='maxmind_license_key' label='MaxMind License Key'}
    {if $maxmind_info !== null}
        <p><span class="card-tag tag-green">GeoLite2-City 最后更新：{$maxmind_info}</span></p>
    {else}
        <p><span class="card-tag tag-orange">GeoLite2-City 未下载</span></p>
    {/if}
    {include file='admin/setting/input.tpl' id='geoip_locale' label='GeoIP 显示语言（en / zh-CN）'}
    {include file='admin/setting/input.tpl' id='qqwry_ipdb_url' label='qqwry.ipdb 下载地址'}
    {if $ipdb_info !== null}
        <p><span class="card-tag tag-green">qqwry.ipdb 构建时间：{$ipdb_info}</span></p>
    {else}
        <p><span class="card-tag tag-orange">qqwry.ipdb 未下载</span></p>
    {/if}
</div>

<div class="tab-pane fade" id="cdn_storage">
    {include file='admin/setting/input.tpl' id='jsdelivr_url' label='jsDelivr CDN 节点'}
    {include file='admin/setting/input.tpl' id='github_access_token' label='GitHub Access Token'}
    {include file='admin/setting/select.tpl' id='enable_r2_client_download' label='使用 Cloudflare R2 存储客户端' options=[0 => '关闭', 1 => '开启']}
    {include file='admin/setting/input.tpl' id='r2_bucket_name' label='R2 Bucket 名称'}
    {include file='admin/setting/input.tpl' id='r2_account_id' label='R2 Account ID'}
    {include file='admin/setting/input.tpl' id='r2_access_key_id' label='R2 Access Key ID'}
    {include file='admin/setting/input.tpl' id='r2_access_key_secret' label='R2 Access Key Secret'}
    {include file='admin/setting/input.tpl' id='r2_client_download_timeout' label='R2 下载超时（秒）' type='number'}
</div>

{include file='admin/setting/footer.tpl' url='/admin/setting/system'}
