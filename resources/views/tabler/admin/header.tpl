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
    <link href="/assets/css/tabler-modern.css?v=10" rel="stylesheet"/>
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
    <aside class="navbar navbar-vertical navbar-expand-lg d-print-none next-sidebar">
        <div class="container-fluid">
            <div class="next-sidebar-brand-row">
                <div class="d-flex align-items-center gap-2 min-w-0">
                    <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#sidebar-menu"
                            aria-controls="sidebar-menu" aria-expanded="false" aria-label="切换导航">
                        <span class="navbar-toggler-icon"></span>
                    </button>
                    <a href="/admin" class="next-brand text-truncate">
                        <img src="{$config['logo']|default:'/images/uim-logo-round_48x48.png'|escape}" height="30" width="30" alt="{$config['appName']|escape}"
                             class="next-brand-img">
                        <span class="text-truncate">{$config['appName']|escape}</span>
                        <span class="badge bg-primary-lt next-brand-badge d-none d-sm-inline-flex">管理后台</span>
                    </a>
                </div>
                <button type="button" class="next-icon-btn next-sidebar-collapse-btn" id="next-sidebar-collapse-btn"
                        title="收起/展开侧边栏" aria-label="切换侧边栏" aria-expanded="true">
                    <i class="ti ti-chevron-left icon"></i>
                </button>
                <div class="d-flex align-items-center gap-1 next-sidebar-mobile-actions">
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
                    <div class="dropdown">
                        <a href="#" class="nav-link d-flex align-items-center p-1" data-bs-toggle="dropdown" aria-label="打开用户菜单">
                            <span class="avatar avatar-sm rounded-circle" style="background-image: url({$user->dice_bear})"></span>
                        </a>
                        <div class="dropdown-menu dropdown-menu-end dropdown-menu-arrow">
                            <a href="/user" class="dropdown-item">
                                <i class="ti ti-arrow-back-up icon"></i>
                                返回用户中心
                            </a>
                            <a href="/user/logout" class="dropdown-item">
                                <i class="ti ti-logout icon"></i>
                                登出
                            </a>
                        </div>
                    </div>
                </div>
            </div>
            <div class="collapse navbar-collapse" id="sidebar-menu">
                <div class="next-sidebar-scroll">
                    <ul class="navbar-nav next-sidebar-nav">
                        <li class="nav-item">
                            <a class="nav-link nav-link-root" href="/admin">
                                <span class="nav-link-icon"><i class="ti ti-home icon"></i></span>
                                <span class="nav-link-title">概况</span>
                            </a>
                        </li>

                        <li class="next-nav-group">
                            <a class="next-nav-group-toggle" data-bs-toggle="collapse" href="#admin-group-manage" role="button" aria-expanded="true" aria-controls="admin-group-manage">
                                <span>管理</span>
                                <i class="ti ti-chevron-down next-collapse-caret"></i>
                            </a>
                            <div class="collapse show" id="admin-group-manage">
                                <ul class="next-nav-group-list">
                                    <li class="nav-item">
                                        <a class="nav-link" data-bs-toggle="collapse" href="#admin-settings-collapse" role="button" aria-expanded="false" aria-controls="admin-settings-collapse">
                                            <span class="nav-link-icon"><i class="ti ti-settings icon"></i></span>
                                            <span class="nav-link-title">设置</span>
                                            <i class="ti ti-chevron-down next-collapse-caret"></i>
                                        </a>
                                        <div class="collapse" id="admin-settings-collapse">
                                            <ul class="next-nav-group-list next-sidebar-sub">
                                                <li class="nav-item">
                                                    <a href="/admin/setting/billing" class="nav-link">
                                                        <span class="nav-link-title">财务</span>
                                                    </a>
                                                </li>
                                                <li class="nav-item">
                                                    <a href="/admin/setting/email" class="nav-link">
                                                        <span class="nav-link-title">邮件</span>
                                                    </a>
                                                </li>
                                                <li class="nav-item">
                                                    <a href="/admin/setting/support" class="nav-link">
                                                        <span class="nav-link-title">客服</span>
                                                    </a>
                                                </li>
                                                <li class="nav-item">
                                                    <a href="/admin/setting/captcha" class="nav-link">
                                                        <span class="nav-link-title">验证</span>
                                                    </a>
                                                </li>
                                                <li class="nav-item">
                                                    <a href="/admin/setting/reg" class="nav-link">
                                                        <span class="nav-link-title">注册</span>
                                                    </a>
                                                </li>
                                                <li class="nav-item">
                                                    <a href="/admin/setting/ref" class="nav-link">
                                                        <span class="nav-link-title">邀请</span>
                                                    </a>
                                                </li>
                                                <li class="nav-item">
                                                    <a href="/admin/setting/im" class="nav-link">
                                                        <span class="nav-link-title">IM</span>
                                                    </a>
                                                </li>
                                                <li class="nav-item">
                                                    <a href="/admin/setting/sub" class="nav-link">
                                                        <span class="nav-link-title">订阅</span>
                                                    </a>
                                                </li>
                                                <li class="nav-item">
                                                    <a href="/admin/setting/cron" class="nav-link">
                                                        <span class="nav-link-title">定时任务</span>
                                                    </a>
                                                </li>
                                                <li class="nav-item">
                                                    <a href="/admin/setting/feature" class="nav-link">
                                                        <span class="nav-link-title">其他设置</span>
                                                    </a>
                                                </li>
                                                <li class="nav-item">
                                                    <a href="/admin/setting/system" class="nav-link">
                                                        <span class="nav-link-title">系统</span>
                                                    </a>
                                                </li>
                                            </ul>
                                        </div>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/user">
                                            <span class="nav-link-icon"><i class="ti ti-users icon"></i></span>
                                            <span class="nav-link-title">用户</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/node">
                                            <span class="nav-link-icon"><i class="ti ti-server-2 icon"></i></span>
                                            <span class="nav-link-title">节点</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/system">
                                            <span class="nav-link-icon"><i class="ti ti-tool icon"></i></span>
                                            <span class="nav-link-title">系统</span>
                                        </a>
                                    </li>
                                </ul>
                            </div>
                        </li>

                        <li class="next-nav-group">
                            <a class="next-nav-group-toggle" data-bs-toggle="collapse" href="#admin-group-ops" role="button" aria-expanded="true" aria-controls="admin-group-ops">
                                <span>运营</span>
                                <i class="ti ti-chevron-down next-collapse-caret"></i>
                            </a>
                            <div class="collapse show" id="admin-group-ops">
                                <ul class="next-nav-group-list">
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/analytics">
                                            <span class="nav-link-icon"><i class="ti ti-chart-bar icon"></i></span>
                                            <span class="nav-link-title">分析</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/announcement">
                                            <span class="nav-link-icon"><i class="ti ti-speakerphone icon"></i></span>
                                            <span class="nav-link-title">公告</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/mail">
                                            <span class="nav-link-icon"><i class="ti ti-mail icon"></i></span>
                                            <span class="nav-link-title">群发邮件</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/ticket">
                                            <span class="nav-link-icon"><i class="ti ti-messages icon"></i></span>
                                            <span class="nav-link-title">工单</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/docs">
                                            <span class="nav-link-icon"><i class="ti ti-notes icon"></i></span>
                                            <span class="nav-link-title">文档</span>
                                        </a>
                                    </li>
                                </ul>
                            </div>
                        </li>

                        <li class="next-nav-group">
                            <a class="next-nav-group-toggle" data-bs-toggle="collapse" href="#admin-group-logs" role="button" aria-expanded="true" aria-controls="admin-group-logs">
                                <span>日志</span>
                                <i class="ti ti-chevron-down next-collapse-caret"></i>
                            </a>
                            <div class="collapse show" id="admin-group-logs">
                                <ul class="next-nav-group-list">
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/login">
                                            <span class="nav-link-icon"><i class="ti ti-login icon"></i></span>
                                            <span class="nav-link-title">登录</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/subscribe">
                                            <span class="nav-link-icon"><i class="ti ti-rss icon"></i></span>
                                            <span class="nav-link-title">订阅</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/payback">
                                            <span class="nav-link-icon"><i class="ti ti-friends icon"></i></span>
                                            <span class="nav-link-title">返利</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/money">
                                            <span class="nav-link-icon"><i class="ti ti-coin icon"></i></span>
                                            <span class="nav-link-title">余额</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/gateway">
                                            <span class="nav-link-icon"><i class="ti ti-torii icon"></i></span>
                                            <span class="nav-link-title">支付网关</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/online">
                                            <span class="nav-link-icon"><i class="ti ti-router icon"></i></span>
                                            <span class="nav-link-title">在线IP</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/ipv6_allocations">
                                            <span class="nav-link-icon"><i class="ti ti-network icon"></i></span>
                                            <span class="nav-link-title">IPv6 分配</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/traffic_exchange">
                                            <span class="nav-link-icon"><i class="ti ti-arrows-exchange icon"></i></span>
                                            <span class="nav-link-title">流量兑换</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/traffic_rollover">
                                            <span class="nav-link-icon"><i class="ti ti-rotate-clockwise-2 icon"></i></span>
                                            <span class="nav-link-title">流量结转</span>
                                        </a>
                                    </li>
                                </ul>
                            </div>
                        </li>

                        <li class="next-nav-group">
                            <a class="next-nav-group-toggle" data-bs-toggle="collapse" href="#admin-group-detect" role="button" aria-expanded="true" aria-controls="admin-group-detect">
                                <span>审计</span>
                                <i class="ti ti-chevron-down next-collapse-caret"></i>
                            </a>
                            <div class="collapse show" id="admin-group-detect">
                                <ul class="next-nav-group-list">
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/detect">
                                            <span class="nav-link-icon"><i class="ti ti-barrier-block icon"></i></span>
                                            <span class="nav-link-title">规则</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/detect/log">
                                            <span class="nav-link-icon"><i class="ti ti-notes icon"></i></span>
                                            <span class="nav-link-title">碰撞记录</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/detect/ban">
                                            <span class="nav-link-icon"><i class="ti ti-notes icon"></i></span>
                                            <span class="nav-link-title">封禁记录</span>
                                        </a>
                                    </li>
                                </ul>
                            </div>
                        </li>

                        <li class="next-nav-group">
                            <a class="next-nav-group-toggle" data-bs-toggle="collapse" href="#admin-group-finance" role="button" aria-expanded="true" aria-controls="admin-group-finance">
                                <span>财务</span>
                                <i class="ti ti-chevron-down next-collapse-caret"></i>
                            </a>
                            <div class="collapse show" id="admin-group-finance">
                                <ul class="next-nav-group-list">
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/product">
                                            <span class="nav-link-icon"><i class="ti ti-list-details icon"></i></span>
                                            <span class="nav-link-title">商品</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/order">
                                            <span class="nav-link-icon"><i class="ti ti-receipt icon"></i></span>
                                            <span class="nav-link-title">订单</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/invoice">
                                            <span class="nav-link-icon"><i class="ti ti-file-dollar icon"></i></span>
                                            <span class="nav-link-title">账单</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/coupon">
                                            <span class="nav-link-icon"><i class="ti ti-ticket icon"></i></span>
                                            <span class="nav-link-title">优惠码</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/admin/giftcard">
                                            <span class="nav-link-icon"><i class="ti ti-gift icon"></i></span>
                                            <span class="nav-link-title">礼品卡</span>
                                        </a>
                                    </li>
                                </ul>
                            </div>
                        </li>

                        <li class="nav-item mt-1">
                            <a class="nav-link nav-link-root" href="/user">
                                <span class="nav-link-icon"><i class="ti ti-arrow-back-up icon"></i></span>
                                <span class="nav-link-title">返回用户中心</span>
                            </a>
                        </li>
                    </ul>
                </div>
            </div>
        </div>
    </aside>
    <header class="next-desktop-topbar d-print-none">
        <div class="next-topbar-heading" id="next-topbar-heading">
            {if ! empty($page_title)}
                {if ! empty($page_section) && $page_section !== $page_title}
                    <span class="next-topbar-section">{$page_section|escape}</span>
                    <span class="next-topbar-sep">/</span>
                {/if}
                <span class="next-topbar-title">{$page_title|escape}</span>
                {if ! empty($page_subtitle) && $page_subtitle !== $page_title}
                    <span class="next-topbar-subtitle d-none d-xl-inline">{$page_subtitle|escape}</span>
                {/if}
            {/if}
        </div>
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
        <a href="/user/logout" class="next-icon-btn" title="登出" aria-label="登出">
            <i class="ti ti-logout icon"></i>
        </a>
        <div class="dropdown ms-1">
            <a href="#" class="next-topbar-user-btn" data-bs-toggle="dropdown" aria-label="打开用户菜单">
                <span class="avatar avatar-sm rounded-circle flex-shrink-0"
                      style="background-image: url({$user->dice_bear})"></span>
                <div class="next-user-meta text-start d-none d-xl-block">
                    <div class="next-user-name">{$user->user_name|escape}</div>
                    <div class="next-user-sub">{$user->email|escape}</div>
                </div>
            </a>
            <div class="dropdown-menu dropdown-menu-end dropdown-menu-arrow">
                <a href="/user" class="dropdown-item">
                    <i class="ti ti-arrow-back-up icon"></i>
                    返回用户中心
                </a>
                <a href="/user/logout" class="dropdown-item">
                    <i class="ti ti-logout icon"></i>
                    登出
                </a>
            </div>
        </div>
    </header>
    {literal}
    <script>
        (function () {
            var stateKey = 'next_sidebar_admin_state';
            var path = window.location.pathname.replace(/\/+$/, '') || '/';
            var nav = document.querySelector('.next-sidebar');
            if (!nav) return;
            var scroller = nav.querySelector('.next-sidebar-scroll');
            var groups = nav.querySelectorAll('.next-sidebar-nav .collapse[id]');

            var loadState = function () {
                try {
                    return JSON.parse(window.sessionStorage.getItem(stateKey) || '{}') || {};
                } catch (e) {
                    return {};
                }
            };
            var saveState = function () {
                try {
                    var openMap = {};
                    groups.forEach(function (el) {
                        openMap[el.id] = el.classList.contains('show');
                    });
                    window.sessionStorage.setItem(stateKey, JSON.stringify({
                        scrollTop: scroller ? scroller.scrollTop : 0,
                        groups: openMap
                    }));
                } catch (e) {}
            };

            var saved = loadState();
            if (saved.groups) {
                groups.forEach(function (el) {
                    if (Object.prototype.hasOwnProperty.call(saved.groups, el.id)) {
                        var isOpen = Boolean(saved.groups[el.id]);
                        el.classList.toggle('show', isOpen);
                        var gt = nav.querySelector('[href="#' + el.id + '"]');
                        if (gt) gt.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
                    }
                });
            }
            var bestLink = null;
            var bestLen = -1;
            nav.querySelectorAll('.next-sidebar-nav a[href]').forEach(function (a) {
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
                var collapse = bestLink.closest('.next-sidebar-nav .collapse[id]');
                while (collapse && collapse.id !== 'sidebar-menu' && nav.contains(collapse)) {
                    collapse.classList.add('show');
                    var toggle = nav.querySelector('[href="#' + collapse.id + '"]');
                    if (toggle) toggle.setAttribute('aria-expanded', 'true');
                    collapse = collapse.parentElement ? collapse.parentElement.closest('.next-sidebar-nav .collapse[id]') : null;
                }
            }
            if (scroller && typeof saved.scrollTop === 'number') {
                scroller.scrollTop = saved.scrollTop;
            }
            if (scroller) {
                scroller.addEventListener('scroll', saveState, { passive: true });
            }
            groups.forEach(function (el) {
                el.addEventListener('shown.bs.collapse', saveState);
                el.addEventListener('hidden.bs.collapse', saveState);
            });
            nav.addEventListener('click', function (e) {
                if (e.target.closest('a[href]')) saveState();
            }, true);
            window.addEventListener('pagehide', saveState);
            var collapseBtn = document.getElementById('next-sidebar-collapse-btn');
            var storageKey = 'next-sidebar-collapsed';
            var applyCollapsed = function (collapsed) {
                document.body.classList.toggle('next-sidebar-collapsed', collapsed);
                if (collapseBtn) collapseBtn.setAttribute('aria-expanded', collapsed ? 'false' : 'true');
            };
            nav.querySelectorAll('.next-sidebar-nav a.nav-link').forEach(function (a) {
                if (!a.getAttribute('title')) {
                    var titleEl = a.querySelector('.nav-link-title');
                    if (titleEl && titleEl.textContent) {
                        a.setAttribute('title', titleEl.textContent.trim());
                    }
                }
            });
            try {
                if (window.localStorage.getItem(storageKey) === '1') {
                    applyCollapsed(true);
                }
            } catch (e) {}
            if (collapseBtn) {
                collapseBtn.addEventListener('click', function () {
                    var next = !document.body.classList.contains('next-sidebar-collapsed');
                    applyCollapsed(next);
                    try {
                        window.localStorage.setItem(storageKey, next ? '1' : '0');
                    } catch (e) {}
                    window.dispatchEvent(new Event('resize'));
                });
            }
        })();
    </script>
    {/literal}
