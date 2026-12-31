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
    <link href="/assets/css/tabler-modern.css?v=3" rel="stylesheet"/>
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
    <header class="navbar navbar-expand-md d-print-none next-topbar">
        <div class="container-xl">
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbar-menu"
                    aria-controls="navbar-menu" aria-expanded="false" aria-label="Toggle navigation">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="navbar-brand pe-0 pe-md-3">
                <a href="/user" class="next-brand">
                    <img src="{$config['logo']|default:'/images/uim-logo-round_48x48.png'|escape}" height="30" width="30" alt="{$config['appName']|escape}"
                         class="next-brand-img">
                    <span class="d-none d-sm-inline">{$config['appName']|escape}</span>
                </a>
            </div>
            <div class="navbar-nav flex-row order-md-last align-items-center gap-1">
                <div class="nav-item">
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
                </div>
                <div class="nav-item dropdown">
                    <a href="#" class="next-icon-btn" data-bs-toggle="dropdown" aria-label="Language">
                        <i class="ti ti-language icon"></i>
                    </a>
                    <div class="dropdown-menu dropdown-menu-end shadow">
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
                <div class="nav-item dropdown ms-1">
                    <a href="#" class="nav-link d-flex align-items-center lh-1 text-reset next-user-trigger"
                       data-bs-toggle="dropdown" aria-label="Open user menu">
                        <span class="avatar avatar-sm rounded-circle"
                              style="background-image: url({$user->dice_bear})"></span>
                        <div class="d-none d-xl-block ps-2 next-user-meta">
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
                        <div class="dropdown-divider my-1"></div>
                        <span class="dropdown-header py-1">{trans key='common.edit_profile'}</span>
                        <a class="dropdown-item py-1" href="/user/edit#personal_information">
                            <i class="ti ti-chart-candle icon"></i>
                            {trans key='user.tab_profile'}
                        </a>
                        <a class="dropdown-item py-1" href="/user/edit#login_security">
                            <i class="ti ti-shield-lock icon"></i>
                            {trans key='user.tab_security'}
                        </a>
                        <a class="dropdown-item py-1" href="/user/edit#use_safety">
                            <i class="ti ti-brand-telegram icon"></i>
                            {trans key='user.tab_connectivity'}
                        </a>
                        <a class="dropdown-item py-1" href="/user/edit#other_settings">
                            <i class="ti ti-settings icon"></i>
                            {trans key='user.tab_preferences'}
                        </a>
                        <div class="dropdown-divider my-1"></div>
                        {if $user->is_dark_mode}
                            <a class="dropdown-item py-1" hx-post="/user/switch_theme_mode" hx-swap="none">
                                <i class="ti ti-sun icon"></i>
                                {trans key='common.light_mode'}
                            </a>
                        {else}
                            <a class="dropdown-item py-1" hx-post="/user/switch_theme_mode" hx-swap="none">
                                <i class="ti ti-moon icon"></i>
                                {trans key='common.dark_mode'}
                            </a>
                        {/if}
                        <a href="/user/logout" class="dropdown-item py-1">
                            <i class="ti ti-logout icon"></i>
                            {trans key='common.logout'}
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
                            <a class="nav-link" href="/user">
                                    <span class="nav-link-icon d-md-none d-lg-inline-block">
                                        <i class="ti ti-home icon"></i>
                                    </span>
                                <span class="nav-link-title">
                                        {trans key='common.home'}
                                    </span>
                            </a>
                        </li>
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#navbar-base" data-bs-toggle="dropdown"
                               data-bs-auto-close="outside" role="button" aria-expanded="false">
                                    <span class="nav-link-icon d-md-none d-lg-inline-block">
                                        <i class="ti ti-user icon"></i>
                                    </span>
                                <span class="nav-link-title">
                                        {trans key='common.my_account'}
                                    </span>
                            </a>
                            <div class="dropdown-menu py-1">
                                <div class="dropdown-menu-columns">
                                    <div class="dropdown-menu-column">
                                        <a class="dropdown-item py-1" href="/user/profile">
                                            <i class="ti ti-info-square icon me-2"></i>
                                            {trans key='common.profile'}
                                        </a>
                                        <a class="dropdown-item py-1" href="/user/invite">
                                            <i class="ti ti-friends icon me-2"></i>
                                            {trans key='common.invite'}
                                        </a>
                                        <div class="dropdown-divider my-1"></div>
                                        <span class="dropdown-header py-1">{trans key='common.edit_profile'}</span>
                                        <a class="dropdown-item py-1" href="/user/edit#personal_information">
                                            <i class="ti ti-chart-candle icon me-2"></i>
                                            {trans key='user.tab_profile'}
                                        </a>
                                        <a class="dropdown-item py-1" href="/user/edit#login_security">
                                            <i class="ti ti-shield-lock icon me-2"></i>
                                            {trans key='user.tab_security'}
                                        </a>
                                        <a class="dropdown-item py-1" href="/user/edit#use_safety">
                                            <i class="ti ti-brand-telegram icon me-2"></i>
                                            {trans key='user.tab_connectivity'}
                                        </a>
                                        <a class="dropdown-item py-1" href="/user/edit#other_settings">
                                            <i class="ti ti-settings icon me-2"></i>
                                            {trans key='user.tab_preferences'}
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </li>
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#navbar-extra" data-bs-toggle="dropdown"
                               data-bs-auto-close="outside" role="button" aria-expanded="false">
                                    <span class="nav-link-icon d-md-none d-lg-inline-block">
                                        <i class="ti ti-brand-telegram icon"></i>
                                    </span>
                                <span class="nav-link-title">
                                        {trans key='common.usage'}
                                    </span>
                            </a>
                            <div class="dropdown-menu">
                                <a class="dropdown-item" href="/user/server">
                                    <i class="ti ti-server"></i>
                                    {trans key='common.servers'}
                                </a>
                                <a class="dropdown-item" href="/user/rate">
                                    <i class="ti ti-chart-bar"></i>
                                    {trans key='common.traffic_rate'}
                                </a>
                                <a class="dropdown-item" href="/user/media">
                                    <i class="ti ti-key"></i>
                                    {trans key='common.media_unlock'}
                                </a>
                            </div>
                        </li>
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#navbar-extra" data-bs-toggle="dropdown"
                               data-bs-auto-close="outside" role="button" aria-expanded="false">
                                    <span class="nav-link-icon d-md-none d-lg-inline-block">
                                        <i class="ti ti-dots-circle-horizontal icon"></i>
                                    </span>
                                <span class="nav-link-title">
                                        {trans key='common.support'}
                                    </span>
                            </a>
                            <div class="dropdown-menu">
                                <a class="dropdown-item" href="/user/announcement">
                                    <i class="ti ti-speakerphone"></i>
                                    {trans key='common.announcement'}
                                </a>
                                {if $public_setting['enable_ticket']}
                                    <a class="dropdown-item" href="/user/ticket">
                                        <i class="ti ti-ticket"></i>
                                        {trans key='common.ticket'}
                                    </a>
                                {/if}
                                {if $public_setting['display_docs'] &&
                                (! $public_setting['display_docs_only_for_paid_user'] || $user->class !== 0)}
                                    <a class="dropdown-item" href="/user/docs">
                                        <i class="ti ti-notes"></i>
                                        {trans key='common.docs'}
                                    </a>
                                {/if}
                            </div>
                        </li>
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#navbar-extra" data-bs-toggle="dropdown"
                               data-bs-auto-close="outside" role="button" aria-expanded="false">
                                    <span class="nav-link-icon d-md-none d-lg-inline-block">
                                        <i class="ti ti-shield-check icon"></i>
                                    </span>
                                <span class="nav-link-title">
                                        {trans key='common.audit'}
                                    </span>
                            </a>
                            <div class="dropdown-menu">
                                <a class="dropdown-item" href="/user/detect">
                                    <i class="ti ti-barrier-block"></i>
                                    {trans key='common.rules'}
                                </a>
                                {if $public_setting['display_detect_log']}
                                    <a class="dropdown-item" href="/user/detect/log">
                                        <i class="ti ti-notes"></i>
                                        {trans key='common.logs'}
                                    </a>
                                {/if}
                            </div>
                        </li>
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#navbar-layout" data-bs-toggle="dropdown"
                               data-bs-auto-close="outside" role="button" aria-expanded="false">
                                    <span class="nav-link-icon d-md-none d-lg-inline-block">
                                        <i class="ti ti-building-store icon"></i>
                                    </span>
                                <span class="nav-link-title">
                                        {trans key='common.shop'}
                                    </span>
                            </a>
                            <div class="dropdown-menu">
                                <div class="dropdown-menu-columns">
                                    <div class="dropdown-menu-column">
                                        <a class="dropdown-item" href="/user/product">
                                            <i class="ti ti-list"></i>
                                            {trans key='common.product'}
                                        </a>
                                        {if ! empty($public_setting['enable_traffic_exchange_class'])}
                                            <a class="dropdown-item" href="/user/traffic_exchange">
                                                <i class="ti ti-arrows-exchange"></i>
                                                {trans key='user.tab_traffic_exchange'}
                                            </a>
                                        {/if}
                                        <a class="dropdown-item" href="/user/order">
                                            <i class="ti ti-file-invoice"></i>
                                            {trans key='common.order'}
                                        </a>
                                        <a class="dropdown-item" href="/user/invoice">
                                            <i class="ti ti-file-dollar"></i>
                                            {trans key='common.invoice'}
                                        </a>
                                        <a class="dropdown-item" href="/user/money">
                                            <i class="ti ti-home-dollar"></i>
                                            {trans key='common.money'}
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </li>
                        {if $user->is_admin}
                            <li class="nav-item d-md-none">
                                <a class="nav-link" href="/admin">
                                    <span class="nav-link-icon">
                                        <i class="ti ti-settings icon"></i>
                                    </span>
                                    <span class="nav-link-title">
                                        {trans key='common.site_admin'}
                                    </span>
                                </a>
                            </li>
                        {/if}
                        {if $is_impersonating}
                            <li class="nav-item">
                                <button type="button" class="nav-link text-warning fw-semibold border-0 bg-transparent"
                                        hx-post="/user/impersonate/leave" hx-swap="none">
                                    <span class="nav-link-icon d-md-none d-lg-inline-block">
                                        <i class="ti ti-arrow-back-up icon text-warning"></i>
                                    </span>
                                    <span class="nav-link-title">
                                        {trans key='common.leave_impersonation'}
                                    </span>
                                </button>
                            </li>
                        {/if}
                    </ul>
                        </div>
                        {if $user->is_admin}
                        <div class="col-auto ms-md-auto py-2 py-md-0 d-none d-md-block">
                            <a href="/admin" class="btn btn-sm">
                                <i class="ti ti-settings icon me-1"></i>
                                {trans key='common.site_admin'}
                            </a>
                        </div>
                        {/if}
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
