{include file='admin/header.tpl' page_title='财务设置' page_section='管理' page_subtitle='设置站点的财务系统'}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none">
            <div class="row align-items-center">
                <div class="col next-page-header-moved">
                    <h2 class="page-title">
                        <span class="home-title">财务设置</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">设置站点的财务系统</span>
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
                                    <a href="#gateway" class="nav-link active" data-bs-toggle="tab">网关选择</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#tabp_upgrade" class="nav-link" data-bs-toggle="tab">套餐升级</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#traffic_rollover" class="nav-link" data-bs-toggle="tab">流量结转</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#f2f" class="nav-link" data-bs-toggle="tab">支付宝当面付</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#stripe" class="nav-link" data-bs-toggle="tab">Stripe</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#epay" class="nav-link" data-bs-toggle="tab">EPay</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#paypal" class="nav-link" data-bs-toggle="tab">PayPal</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#smogate" class="nav-link" data-bs-toggle="tab">Smogate</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#cryptomus" class="nav-link" data-bs-toggle="tab">Cryptomus</a>
                                </li>
                                <li class="nav-item">
                                    <a href="#bepusdt" class="nav-link" data-bs-toggle="tab">BEpusdt</a>
                                </li>
                            </ul>
                        </div>
                        <div class="card-body">
                            <div class="tab-content">
                                <div class="tab-pane active show" id="gateway">
                                    {foreach $payment_gateways as $key => $value}
                                    <div class="form-group mb-3 row">
                                        <div class="row align-items-center">
                                            <label class="form-label col-3 col-form-label">{$key}</label>
                                            <label class="col-auto ms-auto form-check form-check-single form-switch">
                                                <input id="{$value}_enable" class="form-check-input" type="checkbox"
                                                       {if in_array($value, $active_payment_gateway)}checked="" {/if}>
                                            </label>
                                        </div>
                                    </div>
                                    {/foreach}
                                </div>
                                <div class="tab-pane" id="tabp_upgrade">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">允许 TABP 套餐中途升级</label>
                                            <div class="col">
                                                <select id="enable_tabp_upgrade" class="col form-select"
                                                        value="{$settings['enable_tabp_upgrade']}">
                                                    <option value="0" {if ! $settings['enable_tabp_upgrade']}selected{/if}>关闭</option>
                                                    <option value="1" {if $settings['enable_tabp_upgrade']}selected{/if}>开启</option>
                                                </select>
                                                <small class="form-hint">开启后，正在使用 TABP 套餐的用户可以在商店中按时间与流量剩余比例折旧抵扣，升级换购更高价格的 TABP 套餐</small>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">TABP 升级最高折抵比例 (1-100%)</label>
                                            <div class="col">
                                                <input id="tabp_upgrade_credit_max_ratio" type="number" min="0" max="100" class="form-control"
                                                       value="{$settings['tabp_upgrade_credit_max_ratio']}">
                                                <small class="form-hint">设置旧套餐剩余价值最多可折抵的比例上限。默认为 100（即不设限制，按实际剩余全额折抵）；若设为 80 则旧套餐折抵金额最高不超过其实付价的 80%</small>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="traffic_rollover">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">启用套餐流量结转</label>
                                            <div class="col">
                                                <select id="enable_traffic_rollover" class="col form-select"
                                                        value="{$settings['enable_traffic_rollover']}">
                                                    <option value="0" {if ! $settings['enable_traffic_rollover']}selected{/if}>关闭</option>
                                                    <option value="1" {if $settings['enable_traffic_rollover']}selected{/if}>开启</option>
                                                </select>
                                                <small class="form-hint">开启后，激活下一个 TABP 套餐时，会把上个套餐自身剩余流量按倍率结转至下个套餐（折抵升级订单不结转，结转流量优先消耗且仅在下个套餐内有效）</small>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">流量结转倍率</label>
                                            <div class="col">
                                                <input id="traffic_rollover_rate" type="number" step="0.01" min="0" class="form-control"
                                                       value="{$settings['traffic_rollover_rate']}">
                                                <small class="form-hint">例如：<code>0.5</code> 表示按 50% 结转，<code>1</code> 表示 100% 全额结转</small>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">单次结转上限（GB，0 不限制）</label>
                                            <div class="col">
                                                <input id="traffic_rollover_max_gb" type="number" min="0" class="form-control"
                                                       value="{$settings['traffic_rollover_max_gb']}">
                                                <small class="form-hint">限制每次激活新套餐时最多可结转的流量大小，填 0 表示不限制上限</small>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">过期后保留结转天数</label>
                                            <div class="col">
                                                <input id="traffic_rollover_grace_days" type="number" min="-1" class="form-control"
                                                       value="{$settings['traffic_rollover_grace_days']}">
                                                <small class="form-hint"><code>-1</code> = 不限制断档时间（过期多久再买都能结转）；<code>0</code> = 仅限到期前续费或排队无缝衔接；<code>&gt; 0</code> = 过期后保留 N 天</small>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="f2f">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">App ID</label>
                                            <div class="col">
                                                <input id="f2f_pay_app_id" type="text" class="form-control"
                                                       value="{$settings['f2f_pay_app_id']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">PID</label>
                                            <div class="col">
                                                <input id="f2f_pay_pid" type="text" class="form-control"
                                                       value="{$settings['f2f_pay_pid']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">支付宝公钥</label>
                                            <div class="col">
                                                <input id="f2f_pay_public_key" type="text" class="form-control"
                                                       value="{$settings['f2f_pay_public_key']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">应用私钥</label>
                                            <div class="col">
                                                <input id="f2f_pay_private_key" type="text" class="form-control"
                                                       value="{$settings['f2f_pay_private_key']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">自定义回调地址（可选）</label>
                                            <div class="col">
                                                <input id="f2f_pay_notify_url" type="text" class="form-control"
                                                       value="{$settings['f2f_pay_notify_url']}">
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="stripe">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">API Key</label>
                                            <div class="col">
                                                <input id="stripe_api_key" type="text" class="form-control"
                                                       value="{$settings['stripe_api_key']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">Endpoint Secret</label>
                                            <div class="col">
                                                <input id="stripe_endpoint_secret" type="text" class="form-control"
                                                       value="{$settings['stripe_endpoint_secret']}">
                                            </div>
                                            <div class="col-auto">
                                                <button class="btn btn-primary"
                                                        hx-post="/admin/setting/billing/set_stripe_webhook" hx-swap="none"
                                                        hx-vals='js:{
                                                            stripe_api_key: document.getElementById("stripe_api_key").value
                                                        }'>
                                                    Set Webhook
                                                </button>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">网关货币</label>
                                            <div class="col">
                                                <input id="stripe_currency" type="text" class="form-control"
                                                       value="{$settings['stripe_currency']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">银行卡支付</label>
                                            <div class="col">
                                                <select id="stripe_card" class="col form-select"
                                                        value="{$settings['stripe_card']}">
                                                    <option value="0">停用</option>
                                                    <option value="1" {if $settings['stripe_card']}selected{/if}>启用
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">支付宝支付</label>
                                            <div class="col">
                                                <select id="stripe_alipay" class="col form-select"
                                                        value="{$settings['stripe_alipay']}">
                                                    <option value="0">停用</option>
                                                    <option value="1" {if $settings['stripe_alipay']}selected{/if}>
                                                        启用
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">微信支付</label>
                                            <div class="col">
                                                <select id="stripe_wechat" class="col form-select"
                                                        value="{$settings['stripe_wechat']}">
                                                    <option value="0">停用</option>
                                                    <option value="1" {if $settings['stripe_wechat']}selected{/if}>
                                                        启用
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">最低充值限额（整数）</label>
                                            <div class="col">
                                                <input id="stripe_min_recharge" type="text" class="form-control"
                                                       value="{$settings['stripe_min_recharge']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">最高充值限额（整数）</label>
                                            <div class="col">
                                                <input id="stripe_max_recharge" type="text" class="form-control"
                                                       value="{$settings['stripe_max_recharge']}">
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="epay">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">网关地址</label>
                                            <div class="col">
                                                <input id="epay_url" type="text" class="form-control"
                                                       value="{$settings['epay_url']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">商户ID</label>
                                            <div class="col">
                                                <input id="epay_pid" type="text" class="form-control"
                                                       value="{$settings['epay_pid']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">商户Key</label>
                                            <div class="col">
                                                <input id="epay_key" type="text" class="form-control"
                                                       value="{$settings['epay_key']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">签名方式</label>
                                            <div class="col">
                                                <input id="epay_sign_type" type="text" class="form-control"
                                                       value="{$settings['epay_sign_type']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">回调前核对订单</label>
                                            <div class="col">
                                                <select id="epay_check_order" class="col form-select">
                                                    <option value="0" {if ! ($settings['epay_check_order']|default:false)}selected{/if}>关闭</option>
                                                    <option value="1" {if $settings['epay_check_order']|default:false}selected{/if}>开启（向网关 api.php?act=order 反查）</option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">支付宝</label>
                                            <div class="col">
                                                <select id="epay_alipay" class="col form-select"
                                                        value="{$settings['epay_alipay']}">
                                                    <option value="0">停用</option>
                                                    <option value="1" {if $settings['epay_alipay']}selected{/if}>启用
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">微信支付</label>
                                            <div class="col">
                                                <select id="epay_wechat" class="col form-select"
                                                        value="{$settings['epay_wechat']}">
                                                    <option value="0">停用</option>
                                                    <option value="1" {if $settings['epay_wechat']}selected{/if}>启用
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">QQ钱包</label>
                                            <div class="col">
                                                <select id="epay_qq" class="col form-select"
                                                        value="{$settings['epay_qq']}">
                                                    <option value="0">停用</option>
                                                    <option value="1" {if $settings['epay_qq']}selected{/if}>启用
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">USDT</label>
                                            <div class="col">
                                                <select id="epay_usdt" class="col form-select"
                                                        value="{$settings['epay_usdt']}">
                                                    <option value="0">停用</option>
                                                    <option value="1" {if $settings['epay_usdt']}selected{/if}>启用
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="paypal">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">Mode</label>
                                            <div class="col">
                                                <select id="paypal_mode" class="col form-select"
                                                        value="{$settings['paypal_mode']}">
                                                    <option value="sandbox">Sandbox</option>
                                                    <option value="live"
                                                            {if $settings['paypal_mode'] === 'live'}selected{/if}>Live
                                                    </option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">Client ID</label>
                                            <div class="col">
                                                <input id="paypal_client_id" type="text" class="form-control"
                                                       value="{$settings['paypal_client_id']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">Client Secret</label>
                                            <div class="col">
                                                <input id="paypal_client_secret" type="text" class="form-control"
                                                       value="{$settings['paypal_client_secret']}">
                                            </div>
                                            <div class="col-auto">
                                                <button class="btn btn-primary"
                                                        hx-post="/admin/setting/billing/set_paypal_webhook" hx-swap="none"
                                                        hx-vals='js:{
                                                            paypal_client_id: document.getElementById("paypal_client_id").value,
                                                            paypal_client_secret: document.getElementById("paypal_client_secret").value,
                                                        }'>
                                                    Set Webhook
                                                </button>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">Currency</label>
                                            <div class="col">
                                                <input id="paypal_currency" type="text" class="form-control"
                                                       value="{$settings['paypal_currency']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">Language</label>
                                            <div class="col">
                                                <input id="paypal_locale" type="text" class="form-control"
                                                       value="{$settings['paypal_locale']}">
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="smogate">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">App ID</label>
                                            <div class="col">
                                                <input id="smogate_app_id" type="text" class="form-control"
                                                       value="{$settings['smogate_app_id']}">
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">App Secret</label>
                                            <div class="col">
                                                <input id="smogate_app_secret" type="text" class="form-control"
                                                       value="{$settings['smogate_app_secret']}">
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="cryptomus">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">Api key</label>
                                            <div class="col">
                                                <input id="cryptomus_api_key" type="password" class="form-control"
                                                       value="{$settings['cryptomus_api_key']}">
                                                <span>You can find the API key in the settings of your personal account.</span>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">UUID</label>
                                            <div class="col">
                                                <input id="cryptomus_uuid" type="text" class="form-control"
                                                       value="{$settings['cryptomus_uuid']}">
                                                <span>You can find the UUID in the settings of your personal account.</span>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">Subtract</label>
                                            <div class="col">
                                                <input id="cryptomus_subtract" type="number" class="form-control"
                                                       value="{$settings['cryptomus_subtract']}">
                                                <span>How much commission does the client pay (0-100%)</span>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">Lifetime</label>
                                            <div class="col">
                                                <input id="cryptomus_lifetime" type="number" class="form-control"
                                                       value="{$settings['cryptomus_lifetime']}">
                                                <span>The lifespan of the issued invoice.(In seconds)</span>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">Currency</label>
                                            <div class="col">
                                                <input id="cryptomus_currency" type="text" class="form-control"
                                                       value="{$settings['cryptomus_currency']}">
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="tab-pane" id="bepusdt">
                                    <div class="card-body">
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">API 地址</label>
                                            <div class="col">
                                                <input id="bepusdt_api_url" type="text" class="form-control"
                                                       placeholder="https://your-bepusdt-host"
                                                       value="{$settings['bepusdt_api_url']}">
                                                <span class="form-hint">部署好的 BEpusdt 服务地址，不含末尾斜杠。</span>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">Auth Token</label>
                                            <div class="col">
                                                <input id="bepusdt_api_token" type="password" class="form-control"
                                                       value="{$settings['bepusdt_api_token']}">
                                                <span class="form-hint">BEpusdt 后台配置的 <code>AUTH_TOKEN</code>，用于请求签名验证。</span>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">交易类型</label>
                                            <div class="col">
                                                <select id="bepusdt_trade_type" class="col form-select">
                                                    <option value="" {if !$settings['bepusdt_trade_type']}selected{/if}>收银台自选（推荐，用户跳转后可在 BEpusdt 页面自选/切换网络与币种）</option>
                                                    <option value="usdt.polygon" {if $settings['bepusdt_trade_type'] === 'usdt.polygon'}selected{/if}>固定 USDT (Polygon)</option>
                                                    <option value="usdt.bep20" {if $settings['bepusdt_trade_type'] === 'usdt.bep20' || $settings['bepusdt_trade_type'] === 'usdt.bsc'}selected{/if}>固定 USDT (BSC/BEP20)</option>
                                                    <option value="usdt.trc20" {if $settings['bepusdt_trade_type'] === 'usdt.trc20'}selected{/if}>固定 USDT (TRC20)</option>
                                                    <option value="usdt.erc20" {if $settings['bepusdt_trade_type'] === 'usdt.erc20'}selected{/if}>固定 USDT (ERC20)</option>
                                                    <option value="trx" {if $settings['bepusdt_trade_type'] === 'trx' || $settings['bepusdt_trade_type'] === 'tron.trx'}selected{/if}>固定 TRX</option>
                                                </select>
                                                <span class="form-hint">设为“收银台自选”时，用户跳转后可在 BEpusdt 页面下拉自由切换网络和币种；如需强制锁定某条网络，可在此选择。</span>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">法币类型</label>
                                            <div class="col">
                                                <select id="bepusdt_fiat" class="col form-select">
                                                    <option value="CNY" {if $settings['bepusdt_fiat'] === 'CNY' || !$settings['bepusdt_fiat']}selected{/if}>CNY（人民币）</option>
                                                    <option value="USD" {if $settings['bepusdt_fiat'] === 'USD'}selected{/if}>USD（美元）</option>
                                                    <option value="EUR" {if $settings['bepusdt_fiat'] === 'EUR'}selected{/if}>EUR（欧元）</option>
                                                    <option value="GBP" {if $settings['bepusdt_fiat'] === 'GBP'}selected{/if}>GBP（英镑）</option>
                                                    <option value="JPY" {if $settings['bepusdt_fiat'] === 'JPY'}selected{/if}>JPY（日元）</option>
                                                </select>
                                                <span class="form-hint">账单金额所使用的法币类型，BEpusdt 将按此货币进行换算，默认 CNY。</span>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">订单有效期（分钟）</label>
                                            <div class="col">
                                                <input id="bepusdt_expire_time" type="number" class="form-control"
                                                       min="1" max="1440"
                                                       value="{$settings['bepusdt_expire_time']|default:10}">
                                                <span class="form-hint">支付二维码/地址的有效时长，单位：分钟，默认 10 分钟。</span>
                                            </div>
                                        </div>
                                        <div class="form-group mb-3 row">
                                            <label class="form-label col-3 col-form-label">回调地址</label>
                                            <div class="col">
                                                <input type="text" class="form-control" readonly
                                                       value="{$smarty.const._ENV['baseUrl']}/payment/notify/bepusdt"
                                                       onclick="this.select()">
                                                <span class="form-hint">将此地址填写到 BEpusdt 的 <code>NOTIFY_URL</code> 配置项（或在创建订单时动态传入）。</span>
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
                    url: '/admin/setting/billing',
                    type: 'POST',
                    dataType: "json",
                    data: {
                        {foreach $update_field as $key}
                            {$key}: $('#{$key}').val(),
                        {/foreach}
                        {foreach $payment_gateways as $key => $value}
                            {$value}: $("#{$value}_enable").is(":checked"),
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
