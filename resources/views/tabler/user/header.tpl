<!doctype html>
<html lang="{$current_locale|replace:'_':'-'}"{if isset($is_rtl) && $is_rtl} dir="rtl"{/if}{if $user->is_dark_mode} data-bs-theme="dark"{/if}>

<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover"/>
    <meta content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=0" name="viewport"/>
    <meta http-equiv="X-UA-Compatible" content="ie=edge"/>
    <meta name="referrer" content="never">
    <title>{$config['appName']}</title>
    <link href="{$config['icon']|default:'/favicon.ico'|escape}" rel="icon">
    <!-- CSS files -->
    {if isset($is_rtl) && $is_rtl}
    <link href="//{$config['jsdelivr_url']}/npm/@tabler/core@latest/dist/css/tabler.rtl.min.css" rel="stylesheet"/>
    {else}
    <link href="//{$config['jsdelivr_url']}/npm/@tabler/core@latest/dist/css/tabler.min.css" rel="stylesheet"/>
    {/if}
    <link href="//{$config['jsdelivr_url']}/npm/@tabler/icons-webfont@latest/tabler-icons.min.css" rel="stylesheet"/>
    <link href="//{$config['jsdelivr_url']}/npm/@tabler/core@latest/dist/css/tabler-flags.min.css" rel="stylesheet"/>
    <link href="/assets/css/tabler-modern.css?v=10" rel="stylesheet"/>
    <!-- JS files -->
    <script src="/assets/js/fuck.min.js"></script>
    <script src="//{$config['jsdelivr_url']}/npm/qrcode_js@latest/qrcode.min.js"></script>
    <script src="//{$config['jsdelivr_url']}/npm/clipboard@latest/dist/clipboard.min.js"></script>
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
                            aria-controls="sidebar-menu" aria-expanded="false" aria-label="Toggle navigation">
                        <span class="navbar-toggler-icon"></span>
                    </button>
                    <a href="/user" class="next-brand text-truncate">
                        <img src="{$config['logo']|default:'/images/uim-logo-round_48x48.png'|escape}" height="30" width="30" alt="{$config['appName']|escape}"
                             class="next-brand-img">
                        <span class="text-truncate">{$config['appName']|escape}</span>
                    </a>
                </div>
                <button type="button" class="next-icon-btn next-sidebar-collapse-btn" id="next-sidebar-collapse-btn"
                        title="Toggle sidebar" aria-label="Toggle sidebar" aria-expanded="true">
                    <i class="ti ti-chevron-left icon"></i>
                </button>
                <div class="d-flex align-items-center gap-1 next-sidebar-mobile-actions">
                    {if $user->is_dark_mode}
                        <button type="button" class="next-icon-btn" hx-post="/user/switch_theme_mode" hx-swap="none"
                                title="{trans key='common.light_mode'}" aria-label="{trans key='common.light_mode'}">
                            <i class="ti ti-sun icon"></i>
                        </button>
                    {else}
                        <button type="button" class="next-icon-btn" hx-post="/user/switch_theme_mode" hx-swap="none"
                                title="{trans key='common.dark_mode'}" aria-label="{trans key='common.dark_mode'}">
                            <i class="ti ti-moon icon"></i>
                        </button>
                    {/if}
                    <div class="dropdown">
                        <a href="#" class="next-icon-btn" data-bs-toggle="dropdown" aria-label="Language">
                            <i class="ti ti-language icon"></i>
                        </a>
                        <div class="dropdown-menu dropdown-menu-end shadow next-lang-menu">
                            <a class="dropdown-item {if $current_locale == 'zh_CN'}active{/if}" href="/locale/zh_CN">🇨🇳 简体中文</a>
                            <a class="dropdown-item {if $current_locale == 'zh_TW'}active{/if}" href="/locale/zh_TW">🇭🇰 繁體中文</a>
                            <a class="dropdown-item {if $current_locale == 'en_US'}active{/if}" href="/locale/en_US">🇺🇸 English</a>
                            <a class="dropdown-item {if $current_locale == 'ja_JP'}active{/if}" href="/locale/ja_JP">🇯🇵 日本語</a>
                            <a class="dropdown-item {if $current_locale == 'ko_KR'}active{/if}" href="/locale/ko_KR">🇰🇷 한국어</a>
                            <a class="dropdown-item {if $current_locale == 'ru_RU'}active{/if}" href="/locale/ru_RU">🇷🇺 Русский</a>
                            <a class="dropdown-item {if $current_locale == 'fr_FR'}active{/if}" href="/locale/fr_FR">🇫🇷 Français</a>
                            <a class="dropdown-item {if $current_locale == 'de_DE'}active{/if}" href="/locale/de_DE">🇩🇪 Deutsch</a>
                            <a class="dropdown-item {if $current_locale == 'es_ES'}active{/if}" href="/locale/es_ES">🇪🇸 Español</a>
                            <a class="dropdown-item {if $current_locale == 'pt_BR'}active{/if}" href="/locale/pt_BR">🇧🇷 Português</a>
                            <a class="dropdown-item {if $current_locale == 'vi_VN'}active{/if}" href="/locale/vi_VN">🇻🇳 Tiếng Việt</a>
                            <a class="dropdown-item {if $current_locale == 'id_ID'}active{/if}" href="/locale/id_ID">🇮🇩 Bahasa Indonesia</a>
                            <a class="dropdown-item {if $current_locale == 'tr_TR'}active{/if}" href="/locale/tr_TR">🇹🇷 Türkçe</a>
                            <a class="dropdown-item {if $current_locale == 'ar_SA'}active{/if}" href="/locale/ar_SA">🇸🇦 العربية</a>
                            <a class="dropdown-item {if $current_locale == 'fa_IR'}active{/if}" href="/locale/fa_IR">🇮🇷 فارسی</a>
                        </div>
                    </div>
                    <div class="dropdown">
                        <a href="#" class="nav-link d-flex align-items-center p-1" data-bs-toggle="dropdown" aria-label="Open user menu">
                            <span class="avatar avatar-sm rounded-circle" style="background-image: url({$user->dice_bear})"></span>
                        </a>
                        <div class="dropdown-menu dropdown-menu-end dropdown-menu-arrow py-1">
                            {if $is_impersonating}
                                <button type="button" class="dropdown-item py-1 text-warning fw-semibold"
                                        hx-post="/user/impersonate/leave" hx-swap="none">
                                    <i class="ti ti-arrow-back-up icon"></i>
                                    {trans key='common.leave_impersonation'}
                                </button>
                                <div class="dropdown-divider my-1"></div>
                            {/if}
                            <a class="dropdown-item py-1" href="/user/profile">
                                <i class="ti ti-info-square icon"></i>
                                {trans key='common.profile'}
                            </a>
                            <a class="dropdown-item py-1" href="/user/edit">
                                <i class="ti ti-settings icon"></i>
                                {trans key='common.edit_profile'}
                            </a>
                            <div class="dropdown-divider my-1"></div>
                            <a href="/user/logout" class="dropdown-item py-1">
                                <i class="ti ti-logout icon"></i>
                                {trans key='common.logout'}
                            </a>
                        </div>
                    </div>
                </div>
            </div>
            <div class="collapse navbar-collapse" id="sidebar-menu">
                <div class="next-sidebar-scroll">
                    <ul class="navbar-nav next-sidebar-nav">
                        <li class="next-nav-group">
                            <a class="next-nav-group-toggle" data-bs-toggle="collapse" href="#nav-group-me" role="button" aria-expanded="true" aria-controls="nav-group-me">
                                <span>{trans key='common.my_account'}</span>
                                <i class="ti ti-chevron-down next-collapse-caret"></i>
                            </a>
                            <div class="collapse show" id="nav-group-me">
                                <ul class="next-nav-group-list">
                                    <li class="nav-item">
                                        <a class="nav-link" href="/user">
                                            <span class="nav-link-icon"><i class="ti ti-wallet icon"></i></span>
                                            <span class="nav-link-title">{trans key='common.home'}</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/user/profile">
                                            <span class="nav-link-icon"><i class="ti ti-user-square icon"></i></span>
                                            <span class="nav-link-title">{trans key='common.profile'}</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/user/edit">
                                            <span class="nav-link-icon"><i class="ti ti-user-cog icon"></i></span>
                                            <span class="nav-link-title">{trans key='common.edit_profile'}</span>
                                        </a>
                                    </li>
                                    {if $public_setting['enable_ticket']}
                                        <li class="nav-item">
                                            <a class="nav-link" href="/user/ticket">
                                                <span class="nav-link-icon"><i class="ti ti-messages icon"></i></span>
                                                <span class="nav-link-title">{trans key='common.ticket'}</span>
                                            </a>
                                        </li>
                                    {/if}
                                    <li class="nav-item">
                                        <a class="nav-link" href="/user/invite">
                                            <span class="nav-link-icon"><i class="ti ti-tag icon"></i></span>
                                            <span class="nav-link-title">{trans key='common.invite'}</span>
                                        </a>
                                    </li>
                                </ul>
                            </div>
                        </li>

                        <li class="next-nav-group">
                            <a class="next-nav-group-toggle" data-bs-toggle="collapse" href="#nav-group-use" role="button" aria-expanded="true" aria-controls="nav-group-use">
                                <span>{trans key='common.usage'}</span>
                                <i class="ti ti-chevron-down next-collapse-caret"></i>
                            </a>
                            <div class="collapse show" id="nav-group-use">
                                <ul class="next-nav-group-list">
                                    <li class="nav-item">
                                        <a class="nav-link" href="/user/server">
                                            <span class="nav-link-icon"><i class="ti ti-plane icon"></i></span>
                                            <span class="nav-link-title">{trans key='common.servers'}</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/user/rate">
                                            <span class="nav-link-icon"><i class="ti ti-gauge icon"></i></span>
                                            <span class="nav-link-title">{trans key='common.traffic_rate'}</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/user/media">
                                            <span class="nav-link-icon"><i class="ti ti-key icon"></i></span>
                                            <span class="nav-link-title">{trans key='common.media_unlock'}</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/user/announcement">
                                            <span class="nav-link-icon"><i class="ti ti-speakerphone icon"></i></span>
                                            <span class="nav-link-title">{trans key='common.announcement'}</span>
                                        </a>
                                    </li>
                                    {if $public_setting['display_docs'] &&
                                    (! $public_setting['display_docs_only_for_paid_user'] || $user->class !== 0)}
                                        <li class="nav-item">
                                            <a class="nav-link" href="/user/docs">
                                                <span class="nav-link-icon"><i class="ti ti-notes icon"></i></span>
                                                <span class="nav-link-title">{trans key='common.docs'}</span>
                                            </a>
                                        </li>
                                    {/if}
                                </ul>
                            </div>
                        </li>

                        <li class="next-nav-group">
                            <a class="next-nav-group-toggle" data-bs-toggle="collapse" href="#nav-group-detect" role="button" aria-expanded="true" aria-controls="nav-group-detect">
                                <span>{trans key='common.audit'}</span>
                                <i class="ti ti-chevron-down next-collapse-caret"></i>
                            </a>
                            <div class="collapse show" id="nav-group-detect">
                                <ul class="next-nav-group-list">
                                    <li class="nav-item">
                                        <a class="nav-link" href="/user/detect">
                                            <span class="nav-link-icon"><i class="ti ti-shield-check icon"></i></span>
                                            <span class="nav-link-title">{trans key='common.rules'}</span>
                                        </a>
                                    </li>
                                    {if $public_setting['display_detect_log']}
                                        <li class="nav-item">
                                            <a class="nav-link" href="/user/detect/log">
                                                <span class="nav-link-icon"><i class="ti ti-clipboard-text icon"></i></span>
                                                <span class="nav-link-title">{trans key='common.logs'}</span>
                                            </a>
                                        </li>
                                    {/if}
                                </ul>
                            </div>
                        </li>

                        <li class="next-nav-group">
                            <a class="next-nav-group-toggle" data-bs-toggle="collapse" href="#nav-group-shop" role="button" aria-expanded="true" aria-controls="nav-group-shop">
                                <span>{trans key='common.shop'}</span>
                                <i class="ti ti-chevron-down next-collapse-caret"></i>
                            </a>
                            <div class="collapse show" id="nav-group-shop">
                                <ul class="next-nav-group-list">
                                    <li class="nav-item">
                                        <a class="nav-link" href="/user/money">
                                            <span class="nav-link-icon"><i class="ti ti-coin icon"></i></span>
                                            <span class="nav-link-title">{trans key='common.money'}</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/user/product">
                                            <span class="nav-link-icon"><i class="ti ti-building-store icon"></i></span>
                                            <span class="nav-link-title">{trans key='common.product'}</span>
                                        </a>
                                    </li>
                                    {if ! empty($public_setting['enable_traffic_exchange_class'])}
                                        <li class="nav-item">
                                            <a class="nav-link" href="/user/traffic_exchange">
                                                <span class="nav-link-icon"><i class="ti ti-arrows-exchange icon"></i></span>
                                                <span class="nav-link-title">{trans key='user.tab_traffic_exchange'}</span>
                                            </a>
                                        </li>
                                    {/if}
                                    <li class="nav-item">
                                        <a class="nav-link" href="/user/order">
                                            <span class="nav-link-icon"><i class="ti ti-shopping-cart icon"></i></span>
                                            <span class="nav-link-title">{trans key='common.order'}</span>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" href="/user/invoice">
                                            <span class="nav-link-icon"><i class="ti ti-receipt icon"></i></span>
                                            <span class="nav-link-title">{trans key='common.invoice'}</span>
                                        </a>
                                    </li>
                                </ul>
                            </div>
                        </li>

                        {if $user->is_admin}
                            <li class="nav-item mt-1">
                                <a class="nav-link nav-link-root" href="/admin">
                                    <span class="nav-link-icon"><i class="ti ti-settings icon"></i></span>
                                    <span class="nav-link-title">{trans key='common.site_admin'}</span>
                                </a>
                            </li>
                        {/if}
                        {if $is_impersonating}
                            <li class="nav-item mt-1">
                                <button type="button" class="nav-link nav-link-root text-warning fw-semibold border-0 bg-transparent"
                                        hx-post="/user/impersonate/leave" hx-swap="none">
                                    <span class="nav-link-icon"><i class="ti ti-arrow-back-up icon text-warning"></i></span>
                                    <span class="nav-link-title">{trans key='common.leave_impersonation'}</span>
                                </button>
                            </li>
                        {/if}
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
                    title="{trans key='common.light_mode'}" aria-label="{trans key='common.light_mode'}">
                <i class="ti ti-sun icon"></i>
            </button>
        {else}
            <button type="button" class="next-icon-btn" hx-post="/user/switch_theme_mode" hx-swap="none"
                    title="{trans key='common.dark_mode'}" aria-label="{trans key='common.dark_mode'}">
                <i class="ti ti-moon icon"></i>
            </button>
        {/if}
        <div class="dropdown">
            <a href="#" class="next-icon-btn" data-bs-toggle="dropdown" aria-label="Language">
                <i class="ti ti-language icon"></i>
            </a>
            <div class="dropdown-menu dropdown-menu-end shadow next-lang-menu">
                <a class="dropdown-item {if $current_locale == 'zh_CN'}active{/if}" href="/locale/zh_CN">🇨🇳 简体中文</a>
                <a class="dropdown-item {if $current_locale == 'zh_TW'}active{/if}" href="/locale/zh_TW">🇭🇰 繁體中文</a>
                <a class="dropdown-item {if $current_locale == 'en_US'}active{/if}" href="/locale/en_US">🇺🇸 English</a>
                <a class="dropdown-item {if $current_locale == 'ja_JP'}active{/if}" href="/locale/ja_JP">🇯🇵 日本語</a>
                <a class="dropdown-item {if $current_locale == 'ko_KR'}active{/if}" href="/locale/ko_KR">🇰🇷 한국어</a>
                <a class="dropdown-item {if $current_locale == 'ru_RU'}active{/if}" href="/locale/ru_RU">🇷🇺 Русский</a>
                <a class="dropdown-item {if $current_locale == 'fr_FR'}active{/if}" href="/locale/fr_FR">🇫🇷 Français</a>
                <a class="dropdown-item {if $current_locale == 'de_DE'}active{/if}" href="/locale/de_DE">🇩🇪 Deutsch</a>
                <a class="dropdown-item {if $current_locale == 'es_ES'}active{/if}" href="/locale/es_ES">🇪🇸 Español</a>
                <a class="dropdown-item {if $current_locale == 'pt_BR'}active{/if}" href="/locale/pt_BR">🇧🇷 Português</a>
                <a class="dropdown-item {if $current_locale == 'vi_VN'}active{/if}" href="/locale/vi_VN">🇻🇳 Tiếng Việt</a>
                <a class="dropdown-item {if $current_locale == 'id_ID'}active{/if}" href="/locale/id_ID">🇮🇩 Bahasa Indonesia</a>
                <a class="dropdown-item {if $current_locale == 'tr_TR'}active{/if}" href="/locale/tr_TR">🇹🇷 Türkçe</a>
                <a class="dropdown-item {if $current_locale == 'ar_SA'}active{/if}" href="/locale/ar_SA">🇸🇦 العربية</a>
                <a class="dropdown-item {if $current_locale == 'fa_IR'}active{/if}" href="/locale/fa_IR">🇮🇷 فارسی</a>
            </div>
        </div>
        <a href="/user/logout" class="next-icon-btn" title="{trans key='common.logout'}" aria-label="{trans key='common.logout'}">
            <i class="ti ti-logout icon"></i>
        </a>
        <div class="dropdown ms-1">
            <a href="#" class="next-topbar-user-btn" data-bs-toggle="dropdown" aria-label="Open user menu">
                <span class="avatar avatar-sm rounded-circle flex-shrink-0"
                      style="background-image: url({$user->dice_bear})"></span>
                <div class="next-user-meta text-start d-none d-xl-block">
                    <div class="next-user-name">{$user->user_name|escape}</div>
                    <div class="next-user-sub">{$user->email|escape}</div>
                </div>
            </a>
            <div class="dropdown-menu dropdown-menu-end dropdown-menu-arrow py-1">
                {if $is_impersonating}
                    <button type="button" class="dropdown-item py-1 text-warning fw-semibold"
                            hx-post="/user/impersonate/leave" hx-swap="none">
                        <i class="ti ti-arrow-back-up icon"></i>
                        {trans key='common.leave_impersonation'}
                    </button>
                    <div class="dropdown-divider my-1"></div>
                {/if}
                <a class="dropdown-item py-1" href="/user/profile">
                    <i class="ti ti-info-square icon"></i>
                    {trans key='common.profile'}
                </a>
                <a class="dropdown-item py-1" href="/user/invite">
                    <i class="ti ti-friends icon"></i>
                    {trans key='common.invite'}
                </a>
                <a class="dropdown-item py-1" href="/user/edit">
                    <i class="ti ti-settings icon"></i>
                    {trans key='common.edit_profile'}
                </a>
                <div class="dropdown-divider my-1"></div>
                <a href="/user/logout" class="dropdown-item py-1">
                    <i class="ti ti-logout icon"></i>
                    {trans key='common.logout'}
                </a>
            </div>
        </div>
    </header>
    {literal}
    <script>
        (function () {
            var stateKey = 'next_sidebar_user_state';
            var path = window.location.pathname.replace(/\/+$/, '') || '/';
            var nav = document.querySelector('.next-sidebar');
            if (!nav) return;
            var scroller = nav.querySelector('.next-sidebar-scroll');
            var groups = nav.querySelectorAll('.next-nav-group > .collapse[id]');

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
                if (!href || href.charAt(0) !== '/' || href === '/admin') return;
                var norm = href.replace(/\/+$/, '') || '/';
                if (norm === '/user') {
                    if (path === '/user' && norm.length > bestLen) {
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
                var item = bestLink.closest('.nav-item');
                if (item) item.classList.add('active');
                var parentCollapse = bestLink.closest('.next-nav-group > .collapse[id]');
                if (parentCollapse) {
                    parentCollapse.classList.add('show');
                    var parentToggle = nav.querySelector('[href="#' + parentCollapse.id + '"]');
                    if (parentToggle) parentToggle.setAttribute('aria-expanded', 'true');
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
