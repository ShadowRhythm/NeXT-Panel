<!doctype html>
<html lang="zh"{if $user->is_dark_mode} data-bs-theme="dark"{/if}>

<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover"/>
    <meta content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=0" name="viewport"/>
    <meta name="format-detection" content="telephone=no"/>
    <title>{$config['appName']} - 管理后台</title>
    <link href="{$config['icon']|default:'/favicon.ico'|escape}" rel="icon">
    <!-- CSS files -->
    <link href="//{$config['jsdelivr_url']}/npm/@tabler/core@latest/dist/css/tabler.min.css" rel="stylesheet"/>
    <link href="//{$config['jsdelivr_url']}/npm/@tabler/icons-webfont@latest/tabler-icons.min.css" rel="stylesheet"/>
    <link href="/assets/css/tabler-modern.css?v=3" rel="stylesheet"/>
    <!-- JS files -->
    <script src="//{$config['jsdelivr_url']}/npm/qrcode_js@latest/qrcode.min.js"></script>
    <script src="//{$config['jsdelivr_url']}/npm/clipboard@latest/dist/clipboard.min.js"></script>
    <script src="//{$config['jsdelivr_url']}/npm/jquery/dist/jquery.min.js"></script>
    <script src="//{$config['jsdelivr_url']}/npm/htmx.org@latest/dist/htmx.min.js"></script>
    <script src="/assets/js/csrf.js?v=2"></script>
</head>

{if $user->is_dark_mode}
<body data-bs-theme="dark">
{else}
<body>
{/if}
<div class="page">
    <header class="navbar navbar-expand-md d-print-none next-topbar">
        <div class="container-xl">
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbar-menu"
                    aria-controls="navbar-menu" aria-expanded="false" aria-label="切换导航">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="navbar-brand pe-0 pe-md-3">
                <a href="/admin" class="next-brand">
                    <img src="{$config['logo']|default:'/images/uim-logo-round_48x48.png'|escape}" height="30" width="30" alt="{$config['appName']|escape}"
                         class="next-brand-img">
                    <span class="d-none d-sm-inline">{$config['appName']|escape}</span>
                    <span class="badge bg-primary-lt next-brand-badge d-none d-md-inline-flex">管理后台</span>
                </a>
            </div>
            <div class="navbar-nav flex-row order-md-last align-items-center gap-1">
                <div class="nav-item">
                    {if $user->is_dark_mode}
                        <button type="button" class="next-icon-btn" hx-post="/user/switch_theme_mode" hx-swap="none"
                                title="浅色模式" aria-label="浅色模式">
                            <i class="ti ti-sun icon"></i>
                        </button>
                    {else}
                        <button type="button" class="next-icon-btn" hx-post="/user/switch_theme_mode" hx-swap="none"
                                title="深色模式" aria-label="深色模式">
                            <i class="ti ti-moon icon"></i>
                        </button>
                    {/if}
                </div>
                <div class="nav-item dropdown ms-1">
                    <a href="#" class="nav-link d-flex align-items-center lh-1 text-reset next-user-trigger"
                       data-bs-toggle="dropdown" aria-label="打开用户菜单">
                        <span class="avatar avatar-sm rounded-circle"
                              style="background-image: url({$user->dice_bear})"></span>
                        <div class="d-none d-xl-block ps-2 next-user-meta">
                            <div class="next-user-name">{$user->user_name|escape}</div>
                            <div class="next-user-sub">{$user->email|escape}</div>
                        </div>
                    </a>
                    <div class="dropdown-menu dropdown-menu-end dropdown-menu-arrow">
                        {if $user->is_dark_mode}
                            <a class="dropdown-item" hx-post="/user/switch_theme_mode" hx-swap="none">
                                <i class="ti ti-sun icon"></i>
                                浅色模式
                            </a>
                        {else}
                            <a class="dropdown-item" hx-post="/user/switch_theme_mode" hx-swap="none">
                                <i class="ti ti-moon icon"></i>
                                深色模式
                            </a>
                        {/if}
                        <a href="/user/logout" class="dropdown-item">
                            <i class="ti ti-logout icon"></i>
                            登出
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </header>
    <div class="navbar-expand-md next-navbar-wrap d-print-none">
        <div class="collapse navbar-collapse" id="navbar-menu">
            <div class="navbar next-navbar">
                <div class="container-xl">
                    <div class="row flex-column flex-md-row flex-fill align-items-stretch align-items-md-center">
                        <div class="col">
                            <ul class="navbar-nav">
                        <li class="nav-item">
                            <a class="nav-link" href="/admin">
                                    <span class="nav-link-icon d-md-none d-lg-inline-block">
                                        <i class="ti ti-home icon"></i>
                                    </span>
                                <span class="nav-link-title">
                                        概况
                                    </span>
                            </a>
                        </li>
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#navbar-base" data-bs-toggle="dropdown"
                               data-bs-auto-close="outside" role="button" aria-expanded="false">
                                    <span class="nav-link-icon d-md-none d-lg-inline-block">
                                        <i class="ti ti-settings icon"></i>
                                    </span>
                                <span class="nav-link-title">
                                        管理
                                    </span>
                            </a>
                            <div class="dropdown-menu">
                                <div class="dropdown-menu-columns">
                                    <div class="dropdown-menu-column">
                                        <div class="dropend">
                                            <a class="dropdown-item dropdown-toggle" href="#" data-bs-toggle="dropdown"
                                               data-bs-auto-close="outside" role="button" aria-expanded="false">
                                                <i class="ti ti-settings"></i>
                                                设置
                                            </a>
                                            <div class="dropdown-menu">
                                                <a href="/admin/setting/billing" class="dropdown-item">
                                                    财务
                                                </a>
                                                <a href="/admin/setting/email" class="dropdown-item">
                                                    邮件
                                                </a>
                                                <a href="/admin/setting/support" class="dropdown-item">
                                                    客服
                                                </a>
                                                <a href="/admin/setting/captcha" class="dropdown-item">
                                                    验证
                                                </a>
                                                <a href="/admin/setting/reg" class="dropdown-item">
                                                    注册
                                                </a>
                                                <a href="/admin/setting/ref" class="dropdown-item">
                                                    邀请
                                                </a>
                                                <a href="/admin/setting/im" class="dropdown-item">
                                                    IM
                                                </a>
                                                <a href="/admin/setting/sub" class="dropdown-item">
                                                    订阅
                                                </a>
                                                <a href="/admin/setting/cron" class="dropdown-item">
                                                    定时任务
                                                </a>
                                                <a href="/admin/setting/feature" class="dropdown-item">
                                                    其他设置
                                                </a>
                                                <a href="/admin/setting/system" class="dropdown-item">
                                                    系统
                                                </a>
                                            </div>
                                        </div>
                                        <a class="dropdown-item" href="/admin/user">
                                            <i class="ti ti-users"></i>
                                            用户
                                        </a>
                                        <a class="dropdown-item" href="/admin/node">
                                            <i class="ti ti-server-2"></i>
                                            节点
                                        </a>
                                        <a class="dropdown-item" href="/admin/system">
                                            <i class="ti ti-tool"></i>
                                            系统
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </li>
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#navbar-extra" data-bs-toggle="dropdown"
                               data-bs-auto-close="outside" role="button" aria-expanded="false">
                                    <span class="nav-link-icon d-md-none d-lg-inline-block">
                                        <i class="ti ti-brand-hipchat icon"></i>
                                    </span>
                                <span class="nav-link-title">
                                        运营
                                    </span>
                            </a>
                            <div class="dropdown-menu">
                                <a class="dropdown-item" href="/admin/analytics">
                                    <i class="ti ti-chart-bar"></i>
                                    分析
                                </a>
                                <a class="dropdown-item" href="/admin/announcement">
                                    <i class="ti ti-speakerphone"></i>
                                    公告
                                </a>
                                <a class="dropdown-item" href="/admin/mail">
                                    <i class="ti ti-mail"></i>
                                    群发邮件
                                </a>
                                <a class="dropdown-item" href="/admin/ticket">
                                    <i class="ti ti-messages"></i>
                                    工单
                                </a>
                                <a class="dropdown-item" href="/admin/docs">
                                    <i class="ti ti-notes"></i>
                                    文档
                                </a>
                            </div>
                        </li>
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#navbar-extra" data-bs-toggle="dropdown"
                               data-bs-auto-close="outside" role="button" aria-expanded="false">
                                    <span class="nav-link-icon d-md-none d-lg-inline-block">
                                        <i class="ti ti-address-book icon"></i>
                                    </span>
                                <span class="nav-link-title">
                                        日志
                                    </span>
                            </a>
                            <div class="dropdown-menu">
                                <a class="dropdown-item" href="/admin/login">
                                    <i class="ti ti-login"></i>
                                    登录
                                </a>
                                <a class="dropdown-item" href="/admin/subscribe">
                                    <i class="ti ti-rss"></i>
                                    订阅
                                </a>
                                <a class="dropdown-item" href="/admin/payback">
                                    <i class="ti ti-friends"></i>
                                    返利
                                </a>
                                <a class="dropdown-item" href="/admin/money">
                                    <i class="ti ti-coin"></i>
                                    余额
                                </a>
                                <a class="dropdown-item" href="/admin/gateway">
                                    <i class="ti ti-torii"></i>
                                    支付网关
                                </a>
                                <a class="dropdown-item" href="/admin/online">
                                    <i class="ti ti-router"></i>
                                    在线IP
                                </a>
                                <a class="dropdown-item" href="/admin/ipv6_allocations">
                                    <i class="ti ti-network"></i>
                                    IPv6 分配
                                </a>
                                <a class="dropdown-item" href="/admin/traffic_exchange">
                                    <i class="ti ti-arrows-exchange"></i>
                                    流量兑换
                                </a>
                                <a class="dropdown-item" href="/admin/traffic_rollover">
                                    <i class="ti ti-rotate-clockwise-2"></i>
                                    流量结转
                                </a>
                            </div>
                        </li>
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#navbar-extra" data-bs-toggle="dropdown"
                               data-bs-auto-close="outside" role="button" aria-expanded="false">
                                    <span class="nav-link-icon d-md-none d-lg-inline-block">
                                        <i class="ti ti-shield-check icon"></i>
                                    </span>
                                <span class="nav-link-title">
                                        审计
                                    </span>
                            </a>
                            <div class="dropdown-menu">
                                <a class="dropdown-item" href="/admin/detect">
                                    <i class="ti ti-barrier-block"></i>
                                    规则
                                </a>
                                <a class="dropdown-item" href="/admin/detect/log">
                                    <i class="ti ti-notes"></i>
                                    碰撞记录
                                </a>
                                <a class="dropdown-item" href="/admin/detect/ban">
                                    <i class="ti ti-notes"></i>
                                    封禁记录
                                </a>
                            </div>
                        </li>
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#navbar-layout" data-bs-toggle="dropdown"
                               data-bs-auto-close="outside" role="button" aria-expanded="false">
                                    <span class="nav-link-icon d-md-none d-lg-inline-block">
                                        <i class="ti ti-coin icon"></i>
                                    </span>
                                <span class="nav-link-title">
                                        财务
                                    </span>
                            </a>
                            <div class="dropdown-menu">
                                <div class="dropdown-menu-columns">
                                    <div class="dropdown-menu-column">
                                        <a class="dropdown-item" href="/admin/product">
                                            <i class="ti ti-list-details"></i>
                                            商品
                                        </a>
                                        <a class="dropdown-item" href="/admin/order">
                                            <i class="ti ti-receipt"></i>
                                            订单
                                        </a>
                                        <a class="dropdown-item" href="/admin/invoice">
                                            <i class="ti ti-file-dollar"></i>
                                            账单
                                        </a>
                                        <a class="dropdown-item" href="/admin/coupon">
                                            <i class="ti ti-ticket"></i>
                                            优惠码
                                        </a>
                                        <a class="dropdown-item" href="/admin/giftcard">
                                            <i class="ti ti-gift"></i>
                                            礼品卡
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </li>
                        <li class="nav-item d-md-none">
                            <a class="nav-link" href="/user">
                                <span class="nav-link-icon">
                                    <i class="ti ti-arrow-back-up icon"></i>
                                </span>
                                <span class="nav-link-title">返回用户中心</span>
                            </a>
                        </li>
                    </ul>
                        </div>
                        <div class="col-auto ms-md-auto py-2 py-md-0 d-none d-md-block">
                            <a href="/user" class="btn btn-sm">
                                <i class="ti ti-arrow-back-up icon me-1"></i>
                                返回用户中心
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    {literal}
    <script>
        (function () {
            var path = window.location.pathname.replace(/\/+$/, '') || '/';
            var nav = document.querySelector('.next-navbar');
            if (!nav) return;
            var bestLink = null;
            var bestLen = -1;
            nav.querySelectorAll('a[href]').forEach(function (a) {
                var href = a.getAttribute('href');
                if (!href || href.charAt(0) !== '/' || href === '/user') return;
                var norm = href.replace(/\/+$/, '') || '/';
                if (norm === '/admin') {
                    if (path === '/admin' && norm.length > bestLen) {
                        bestLink = a;
                        bestLen = norm.length;
                    }
                } else if (path === norm || path.indexOf(norm + '/') === 0) {
                    if (norm.length > bestLen) {
                        bestLink = a;
                        bestLen = norm.length;
                    }
                }
            });
            if (bestLink) {
                bestLink.classList.add('active');
                var parentDropend = bestLink.closest('.dropend');
                if (parentDropend) {
                    var parentToggle = parentDropend.querySelector(':scope > .dropdown-toggle');
                    if (parentToggle) parentToggle.classList.add('active');
                }
                var item = bestLink.closest('.nav-item');
                if (item) item.classList.add('active');
            }
        })();
    </script>
    {/literal}
