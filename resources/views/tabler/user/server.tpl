{include file="user/header.tpl" page_title='user.server_title'|trans page_section='common.usage'|trans page_subtitle='user.server_subtitle'|trans}

<style>
    .server-globe-wrap {
        width: 100%;
        height: 360px;
        position: relative;
        display: flex;
        align-items: center;
        justify-content: center;
        overflow: hidden;
    }

    @media (min-width: 768px) {
        #server-globe-col {
            border-right: 1px solid var(--tblr-border-color);
        }
    }

    @media (max-width: 767.98px) {
        .server-globe-wrap {
            height: 260px;
        }

        #server-globe-col {
            border-bottom: 1px solid var(--tblr-border-color);
        }
    }

    .server-country-chip.btn-outline-secondary:not(.active):hover,
    .server-country-chip.btn-outline-secondary:not(.active):focus-visible {
        background-color: rgba(var(--tblr-primary-rgb), 0.08);
        border-color: rgba(var(--tblr-primary-rgb), 0.55);
        color: var(--tblr-body-color);
    }

    .server-country-chip.btn-outline-secondary:not(.active):hover .badge,
    .server-country-chip.btn-outline-secondary:not(.active):focus-visible .badge {
        background-color: rgba(var(--tblr-primary-rgb), 0.16) !important;
        color: var(--tblr-primary) !important;
    }

    [data-bs-theme="dark"] .server-country-chip.btn-outline-secondary:not(.active):hover,
    [data-bs-theme="dark"] .server-country-chip.btn-outline-secondary:not(.active):focus-visible {
        background-color: rgba(var(--tblr-primary-rgb), 0.16);
        border-color: rgba(var(--tblr-primary-rgb), 0.6);
        color: #f1f5f9;
    }

    [data-bs-theme="dark"] .server-country-chip.btn-outline-secondary:not(.active):hover .badge,
    [data-bs-theme="dark"] .server-country-chip.btn-outline-secondary:not(.active):focus-visible .badge {
        background-color: rgba(var(--tblr-primary-rgb), 0.3) !important;
        color: #ffffff !important;
    }

    .server-country-chip.active .badge {
        background-color: rgba(255, 255, 255, 0.22) !important;
        color: #ffffff !important;
    }

    .server-country-flag {
        border-radius: 2px;
        box-shadow: 0 0 0 1px rgba(128, 128, 128, 0.22);
        flex-shrink: 0;
    }

    #server-world-globe {
        width: 100%;
        height: 100%;
        display: block;
        cursor: grab;
        touch-action: none;
        user-select: none;
        -webkit-user-select: none;
    }

    #server-world-globe:active {
        cursor: grabbing;
    }

    #server-world-globe text {
        pointer-events: none;
    }

    .server-globe-tooltip {
        position: absolute;
        z-index: 20;
        pointer-events: none;
        background: #1e293b;
        color: #f8fafc;
        font-size: 12px;
        line-height: 1.3;
        padding: 4px 8px;
        border-radius: 5px;
        border: 1px solid rgba(255, 255, 255, 0.12);
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.25);
        white-space: nowrap;
        transform: translate(-50%, -120%);
    }

    .server-group-toggle {
        cursor: pointer;
        user-select: none;
    }

    .server-group-chevron {
        transition: transform 0.2s ease;
    }

    .server-group-toggle[aria-expanded="false"] .server-group-chevron {
        transform: rotate(-90deg);
    }

    .server-groups-grid,
    .server-nodes-grid {
        --tblr-gutter-x: 0.5rem;
        --tblr-gutter-y: 0.5rem;
        --bs-gutter-x: 0.5rem;
        --bs-gutter-y: 0.5rem;
    }

    .server-node-card .card-body {
        padding: 0.75rem;
    }

    .btn-rotate-ipv6 {
        --tblr-btn-padding-y: 0.25em;
        --tblr-btn-padding-x: 0.5em;
        --tblr-btn-font-size: 0.75em;
        --tblr-btn-line-height: 1;
        --tblr-btn-border-radius: 4px;
        padding: 0.25em 0.5em;
        font-size: 0.75em;
        line-height: 1;
        font-weight: 600;
        border-radius: 4px;
    }

    .server-user-ipv6-badge {
        display: inline-flex;
        align-items: center;
        max-width: 100%;
        min-width: 0;
        overflow: hidden;
    }

    .server-user-ipv6-head {
        overflow: hidden;
        text-overflow: ellipsis;
        white-space: nowrap;
        flex: 0 1 auto;
        min-width: 4ch;
    }

    .server-user-ipv6-tail {
        white-space: nowrap;
        flex: 0 0 auto;
    }
</style>

<div class="page-wrapper">
    <div class="container-xl next-page-header-moved">
        <div class="page-header d-print-none next-page-header-moved">
            <div class="row align-items-center">
                <div class="col">
                    <h2 class="page-title">
                        <span class="home-title">{trans key='user.server_title'}</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">{trans key='user.server_subtitle'}</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            {if $total_server_count > 0}
                <div class="card overflow-hidden mb-2" id="server-map-card">
                    <div class="card-header py-2 px-3">
                        <h3 class="card-title d-flex align-items-center flex-wrap gap-2 fs-4 mb-0">
                            <i class="ti ti-world text-primary"></i>
                            <span>{trans key='common.servers'}</span>
                            <span id="server-map-active-badge" class="badge bg-blue-lt d-none"></span>
                        </h3>
                        <div class="card-actions d-flex align-items-center gap-1">
                            <button type="button" id="btn-map-reset-country" class="btn btn-sm btn-outline-secondary d-none">
                                <i class="ti ti-x me-1"></i>{trans key='common.reset'}
                            </button>
                            <div class="btn-group btn-group-sm" id="server-globe-controls" role="group">
                                <button type="button" id="btn-globe-zoom-in" class="btn btn-outline-secondary px-2" title="+">
                                    <i class="ti ti-plus"></i>
                                </button>
                                <button type="button" id="btn-globe-zoom-out" class="btn btn-outline-secondary px-2" title="-">
                                    <i class="ti ti-minus"></i>
                                </button>
                                <button type="button" id="btn-globe-home" class="btn btn-outline-secondary px-2" title="{trans key='common.reset'}">
                                    <i class="ti ti-rotate-clockwise"></i>
                                </button>
                            </div>
                        </div>
                    </div>
                    <div class="card-body p-0">
                        <div class="row g-0 align-items-center">
                            <div class="col-12 col-md-6 p-0" id="server-globe-col">
                                <div class="server-globe-wrap" id="server-world-globe-wrap" dir="ltr">
                                    <svg id="server-world-globe"></svg>
                                    <div id="server-globe-tooltip" class="server-globe-tooltip d-none"></div>
                                </div>
                            </div>
                            <div class="col-12 col-md-6 p-2 p-md-3">
                                <div class="d-flex flex-wrap gap-1 align-items-center" id="server-country-chips">
                                    <button type="button" class="btn btn-sm btn-primary active server-country-chip" data-country-key="">
                                        <i class="ti ti-world me-1"></i>{$total_server_count}
                                    </button>
                                    {foreach $map_countries as $country}
                                        <button type="button" class="btn btn-sm btn-outline-secondary server-country-chip" data-country-key="{$country['key']|escape}">
                                            {if $country['code'] !== ''}
                                                <span class="flag flag-country-{$country['code']|lower|escape} flag-xs server-country-flag me-1" aria-hidden="true"></span>
                                            {/if}
                                            <span>{$country['label']|escape}</span>
                                            <span class="badge bg-blue-lt ms-1">{$country['count']}</span>
                                        </button>
                                    {/foreach}
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            {/if}

            <div class="row row-cards g-2 server-groups-grid">
                {foreach $server_groups as $group}
                    <div class="col-12 server-group-col" data-default-collapsed="{if $group['collapsed']}1{else}0{/if}">
                        <div class="card">
                            <div class="card-header py-2 px-3 server-group-toggle"
                                 data-bs-toggle="collapse"
                                 data-bs-target="#server-group-{$group['class']}"
                                 aria-expanded="{if $group['collapsed']}false{else}true{/if}"
                                 aria-controls="server-group-{$group['class']}">
                                <h3 class="card-title d-flex align-items-center flex-wrap gap-2 fs-4 mb-0">
                                    {if $group['class'] === 0}
                                        <span class="badge bg-blue-lt">{trans key='user.server_free'}</span>
                                    {else}
                                        <span class="badge bg-blue-lt">LV. {$group['class']}</span>
                                    {/if}
                                    {if $user->class < $group['class']}
                                        <span class="badge bg-pink-lt">{trans key='user.server_class_too_low'}</span>
                                        <span class="badge bg-green-lt">{trans key='user.go_to'} <a href="/user/product" onclick="event.stopPropagation();">{trans key='user.server_product_page'}</a> {trans key='user.to_buy_package'}</span>
                                    {/if}
                                </h3>
                                <div class="card-actions d-flex align-items-center gap-2">
                                    <span class="badge bg-secondary-lt">
                                        <i class="ti ti-server me-1"></i><span class="server-group-count-num">{$group['count']}</span>
                                    </span>
                                    <i class="ti ti-chevron-down text-secondary server-group-chevron"></i>
                                </div>
                            </div>
                            <div id="server-group-{$group['class']}" class="collapse{if !$group['collapsed']} show{/if}">
                                <div class="card-body p-2">
                                    <div class="row row-deck row-cards g-2 server-nodes-grid">
                                        {foreach $group['nodes'] as $server}
                                            <div class="col-lg-4 col-md-6 col-sm-12 server-node-col" data-country="{$server['country_key']|escape}">
                                                <div class="card server-node-card{if $user->class < $server['class']} opacity-75{/if}">
                                                    <div class="card-body">
                                                        <h2 class="mb-1 d-flex align-items-center flex-wrap gap-1" style="font-size: 14px;">
                                                            <span class="status-dot{if $server['online'] === 1} status-dot-animated{/if} bg-{$server['color']|escape} me-1 flex-shrink-0"></span>
                                                            <span>{$server['name']|escape}</span>
                                                            {if $user->class < $server['class']}
                                                                <i class="ti ti-lock text-pink"></i>
                                                            {/if}
                                                        </h2>
                                                        <div class="text-secondary badge-list d-flex flex-wrap gap-1">
                                                            <span class="badge bg-blue-lt">
                                                                <i class="ti ti-users me-1"></i>{$server['online_user']}
                                                            </span>
                                                            <span class="badge bg-blue-lt">
                                                                <i class="ti ti-arrows-up-down me-1"></i>{$server['node_bandwidth']} / {$server['node_bandwidth_limit']}
                                                            </span>
                                                            <span class="badge bg-blue-lt">
                                                                {if $server['is_dynamic_rate']}
                                                                    {trans key='user.server_dynamic_rate'}
                                                                {else}
                                                                    {trans key='user.server_rate_multiplier' rate=$server['traffic_rate']}
                                                                {/if}
                                                            </span>
                                                            <span class="badge bg-blue-lt">{$server['sort']|escape}</span>
                                                            {if $server['connection_type'] !== 0}
                                                                <span class="badge bg-blue-lt">IPv6</span>
                                                            {/if}
                                                        </div>
                                                        {if $server['user_ipv6'] !== ''}
                                                            <div class="mt-2 pt-2 border-top d-flex align-items-center justify-content-between gap-2">
                                                                <div class="d-flex align-items-center gap-1 min-w-0 flex-grow-1">
                                                                    <span class="badge bg-indigo-lt flex-shrink-0">{trans key='user.server_user_ipv6'}</span>
                                                                    <span class="badge {if $server['user_ipv6_status'] === -1}bg-danger text-danger-fg{else}bg-blue-lt{/if} server-user-ipv6-badge"
                                                                          dir="ltr"
                                                                          id="user-ipv6-text-{$server['id']}"
                                                                          data-prefix-bits="{$server['user_ipv6_prefix_bits']|escape}"
                                                                          data-fallback="{if $server['user_ipv6_status'] === -1}1{else}0{/if}"
                                                                          title="{$server['user_ipv6']|escape}{if $server['user_ipv6_prefix_bits'] !== ''}/{$server['user_ipv6_prefix_bits']|escape}{/if}{if $server['user_ipv6_status'] === -1} - {trans key='user.server_user_ipv6_fallback'}{/if}">{if $server['user_ipv6_status'] === -1}<i class="ti ti-alert-triangle me-1 flex-shrink-0"></i>{/if}<span class="server-user-ipv6-head" id="user-ipv6-head-{$server['id']}">{$server['user_ipv6_head']|escape}</span><span class="server-user-ipv6-tail" id="user-ipv6-tail-{$server['id']}">{$server['user_ipv6_tail']|escape}</span></span>
                                                                </div>
                                                                <button type="button"
                                                                        class="btn btn-primary btn-rotate-ipv6 flex-shrink-0"
                                                                        data-node-id="{$server['id']}"
                                                                        data-node-name="{$server['name']|escape}"
                                                                        data-today-used="{$server['user_ipv6_today_used']}">
                                                                    <i class="ti ti-refresh me-1"></i><span>{trans key='user.server_rotate_ipv6'}</span>
                                                                </button>
                                                            </div>
                                                        {/if}
                                                    </div>
                                                </div>
                                            </div>
                                        {/foreach}
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                {foreachelse}
                    <div class="col-12">
                        <div class="card">
                            <div class="card-body text-center text-secondary py-4">
                                {trans key='common.dt_empty_table'}
                            </div>
                        </div>
                    </div>
                {/foreach}
            </div>
        </div>
    </div>

    {if $total_server_count > 0}
    <script src="//{$config['jsdelivr_url']}/npm/d3-array@3/dist/d3-array.min.js"></script>
    <script src="//{$config['jsdelivr_url']}/npm/d3-geo@3/dist/d3-geo.min.js"></script>
    <script src="//{$config['jsdelivr_url']}/npm/topojson-client@3/dist/topojson-client.min.js"></script>
    <script>
        const serverMapCountries = {$map_countries_json|default:'[]'};
        const serverAtlasUrl = "//{$config['jsdelivr_url']}/npm/world-atlas@2/countries-110m.json";
        {literal}
        (function () {
            const SVG_NS = 'http://www.w3.org/2000/svg';
            const NUMERIC_TO_ALPHA2 = {
                '840': 'US', '124': 'CA', '484': 'MX', '076': 'BR', '032': 'AR', '152': 'CL', '170': 'CO',
                '826': 'GB', '372': 'IE', '250': 'FR', '276': 'DE', '528': 'NL', '056': 'BE', '442': 'LU',
                '756': 'CH', '040': 'AT', '380': 'IT', '724': 'ES', '620': 'PT', '752': 'SE', '578': 'NO',
                '246': 'FI', '208': 'DK', '352': 'IS', '616': 'PL', '440': 'LT', '203': 'CZ', '703': 'SK',
                '348': 'HU', '642': 'RO', '100': 'BG', '498': 'MD', '804': 'UA', '300': 'GR', '792': 'TR',
                '643': 'RU', '398': 'KZ', '784': 'AE', '376': 'IL', '682': 'SA', '818': 'EG', '710': 'ZA',
                '566': 'NG', '356': 'IN', '586': 'PK', '050': 'BD', '156': 'CN', '158': 'TW', '392': 'JP',
                '410': 'KR', '458': 'MY', '764': 'TH', '704': 'VN', '608': 'PH', '360': 'ID', '116': 'KH',
                '104': 'MM', '418': 'LA', '036': 'AU', '554': 'NZ'
            };

            const countryList = Array.isArray(serverMapCountries) ? serverMapCountries : [];
            const countryByKey = {};
            const countryByCode = {};
            const markerCountries = [];

            countryList.forEach(function (item) {
                if (!item || !item.key) return;
                countryByKey[item.key] = item;
                if (item.code) {
                    countryByCode[item.code] = item;
                }
                if (Array.isArray(item.coords) && item.coords.length === 2) {
                    item.lonLat = [Number(item.coords[1]), Number(item.coords[0])];
                    item.displayLabel = item.code ? (item.code + ' ' + item.count) : (item.label + ' ' + item.count);
                    item.dotRadius = item.count >= 15 ? 4.5 : (item.count >= 5 ? 3.5 : 2.8);
                    item.markerIndex = markerCountries.length;
                    markerCountries.push(item);
                } else {
                    item.markerIndex = -1;
                }
            });

            const DEFAULT_ROTATION = [-65, -28, 0];
            let selectedCountryKey = '';
            let currentRotation = DEFAULT_ROTATION.slice();
            let zoomFactor = 1;
            let spinAnimId = null;

            let globeReady = false;
            let worldFeatures = [];
            let projection = null;
            let geoPath = null;
            let graticuleFeature = null;

            let svgEl = null;
            let sphereBgEl = null;
            let sphereBorderEl = null;
            let clipCircleEl = null;
            let graticulePathEl = null;
            let countryPaths = [];
            let markerNodes = [];
            let labelNodes = [];
            let globeWidth = 220;
            let globeHeight = 220;
            let baseRadius = 96;

            function escapeHtml(str) {
                return String(str ?? '')
                    .replace(/&/g, '&amp;')
                    .replace(/</g, '&lt;')
                    .replace(/>/g, '&gt;')
                    .replace(/"/g, '&quot;');
            }

            function isDarkTheme() {
                return document.documentElement.getAttribute('data-bs-theme') === 'dark' ||
                    (document.body && document.body.getAttribute('data-bs-theme') === 'dark');
            }

            function getGlobeColors() {
                const dark = isDarkTheme();
                return {
                    oceanStart: dark ? '#1b2838' : '#f0f7ff',
                    oceanEnd: dark ? '#0f172a' : '#dbeafe',
                    sphereStroke: dark ? 'rgba(148, 163, 184, 0.25)' : 'rgba(59, 130, 246, 0.25)',
                    graticule: dark ? 'rgba(148, 163, 184, 0.12)' : 'rgba(100, 116, 139, 0.14)',
                    land: dark ? '#273549' : '#e2e8f0',
                    landStroke: dark ? '#111927' : '#ffffff',
                    hasNodes: dark ? '#1d4ed8' : '#93c5fd',
                    selectedRegion: dark ? '#3b82f6' : '#206bc4',
                    dot: '#206bc4',
                    selectedDot: '#f76707',
                    label: dark ? '#f8fafc' : '#1e293b',
                    labelHalo: dark ? '#0f172a' : '#ffffff'
                };
            }

            function showTooltip(item, clientX, clientY) {
                const wrap = document.getElementById('server-world-globe-wrap');
                const tip = document.getElementById('server-globe-tooltip');
                if (!wrap || !tip || !item) return;
                const rect = wrap.getBoundingClientRect();
                tip.innerHTML = '<strong>' + escapeHtml(item.label) + '</strong> · ' + item.count;
                tip.style.left = (clientX - rect.left) + 'px';
                tip.style.top = (clientY - rect.top) + 'px';
                tip.classList.remove('d-none');
            }

            function hideTooltip() {
                const tip = document.getElementById('server-globe-tooltip');
                if (tip) tip.classList.add('d-none');
            }

            function rectsOverlap(a, b, pad) {
                return !(
                    a.x + a.w + pad <= b.x ||
                    b.x + b.w + pad <= a.x ||
                    a.y + a.h + pad <= b.y ||
                    b.y + b.h + pad <= a.y
                );
            }

            function updateGlobeColors() {
                if (!globeReady) return;
                const colors = getGlobeColors();
                const stop1 = svgEl.querySelector('#globe-ocean-stop1');
                const stop2 = svgEl.querySelector('#globe-ocean-stop2');
                if (stop1) stop1.setAttribute('stop-color', colors.oceanStart);
                if (stop2) stop2.setAttribute('stop-color', colors.oceanEnd);
                if (sphereBorderEl) sphereBorderEl.setAttribute('stroke', colors.sphereStroke);
                if (graticulePathEl) graticulePathEl.setAttribute('stroke', colors.graticule);

                countryPaths.forEach(function (entry) {
                    const item = entry.country;
                    const isSelected = item && item.key === selectedCountryKey;
                    const fill = isSelected ? colors.selectedRegion : (item ? colors.hasNodes : colors.land);
                    entry.el.setAttribute('fill', fill);
                    entry.el.setAttribute('stroke', colors.landStroke);
                });

                markerNodes.forEach(function (entry) {
                    const isSelected = entry.item.key === selectedCountryKey;
                    const r = entry.item.dotRadius + (isSelected ? 1.5 : 0);
                    entry.el.setAttribute('fill', isSelected ? colors.selectedDot : colors.dot);
                    entry.el.setAttribute('r', String(r));
                });

                labelNodes.forEach(function (entry) {
                    const isSelected = entry.item.key === selectedCountryKey;
                    entry.el.setAttribute('fill', isSelected ? colors.selectedDot : colors.label);
                    entry.el.setAttribute('stroke', colors.labelHalo);
                });
            }

            function layoutGlobeLabels() {
                if (!globeReady) return;
                const cxCenter = globeWidth / 2;
                const cyCenter = globeHeight / 2;
                const radius = baseRadius * zoomFactor;

                const dotObstacles = [];
                const visiblePositions = {};

                markerNodes.forEach(function (entry, idx) {
                    if (entry.el.style.display === 'none') return;
                    const cx = parseFloat(entry.el.getAttribute('cx'));
                    const cy = parseFloat(entry.el.getAttribute('cy'));
                    const r = parseFloat(entry.el.getAttribute('r')) || 3.2;
                    if (!Number.isNaN(cx) && !Number.isNaN(cy)) {
                        visiblePositions[idx] = { cx: cx, cy: cy, r: r };
                        dotObstacles.push({ idx: idx, x: cx - r - 1.5, y: cy - r - 1.5, w: (r + 1.5) * 2, h: (r + 1.5) * 2 });
                    }
                });

                const ordered = markerNodes.map(function (_, idx) { return idx; }).sort(function (a, b) {
                    const aSel = markerNodes[a].item.key === selectedCountryKey ? 1 : 0;
                    const bSel = markerNodes[b].item.key === selectedCountryKey ? 1 : 0;
                    if (aSel !== bSel) return bSel - aSel;
                    return (markerNodes[b].item.count || 0) - (markerNodes[a].item.count || 0);
                });

                const placedLabels = [];

                ordered.forEach(function (idx) {
                    const labelEl = labelNodes[idx].el;
                    const pos = visiblePositions[idx];
                    if (!pos) {
                        labelEl.style.display = 'none';
                        return;
                    }

                    labelEl.style.display = '';
                    const box = labelEl.getBBox();
                    const tw = box.width || 24;
                    const th = box.height || 10;
                    const { cx, cy, r } = pos;

                    const candidates = [
                        { anchor: 'start',  x: cx + r + 3, y: cy,         rect: { x: cx + r + 3,      y: cy - th / 2,      w: tw, h: th } },
                        { anchor: 'end',    x: cx - r - 3, y: cy,         rect: { x: cx - r - 3 - tw, y: cy - th / 2,      w: tw, h: th } },
                        { anchor: 'middle', x: cx,         y: cy - r - 5, rect: { x: cx - tw / 2,     y: cy - r - 5 - th / 2, w: tw, h: th } },
                        { anchor: 'middle', x: cx,         y: cy + r + 8, rect: { x: cx - tw / 2,     y: cy + r + 8 - th / 2, w: tw, h: th } },
                        { anchor: 'start',  x: cx + r + 2, y: cy - r - 4, rect: { x: cx + r + 2,      y: cy - r - 4 - th / 2, w: tw, h: th } },
                        { anchor: 'start',  x: cx + r + 2, y: cy + r + 7, rect: { x: cx + r + 2,      y: cy + r + 7 - th / 2, w: tw, h: th } },
                        { anchor: 'end',    x: cx - r - 2, y: cy - r - 4, rect: { x: cx - r - 2 - tw, y: cy - r - 4 - th / 2, w: tw, h: th } },
                        { anchor: 'end',    x: cx - r - 2, y: cy + r + 7, rect: { x: cx - r - 2 - tw, y: cy + r + 7 - th / 2, w: tw, h: th } }
                    ];

                    const clipR = radius;
                    let chosen = null;
                    for (let i = 0; i < candidates.length; i++) {
                        const cand = candidates[i];
                        const rect = cand.rect;
                        if (rect.x < 2 || rect.y < 2 || rect.x + rect.w > globeWidth - 2 || rect.y + rect.h > globeHeight - 2) {
                            continue;
                        }
                        const lxCenter = rect.x + rect.w / 2 - cxCenter;
                        const lyCenter = rect.y + rect.h / 2 - cyCenter;
                        if (lxCenter * lxCenter + lyCenter * lyCenter > (clipR + 4) * (clipR + 4)) {
                            continue;
                        }
                        const hitsDot = dotObstacles.some(function (obs) {
                            return obs.idx !== idx && rectsOverlap(rect, obs, 1);
                        });
                        if (hitsDot) continue;

                        const hitsLabel = placedLabels.some(function (placed) {
                            return rectsOverlap(rect, placed, 2);
                        });
                        if (!hitsLabel) {
                            chosen = cand;
                            break;
                        }
                    }

                    if (chosen) {
                        labelEl.setAttribute('text-anchor', chosen.anchor);
                        labelEl.setAttribute('x', String(chosen.x));
                        labelEl.setAttribute('y', String(chosen.y));
                        placedLabels.push(chosen.rect);
                    } else {
                        labelEl.style.display = 'none';
                    }
                });
            }

            function renderGlobe() {
                if (!globeReady) return;
                const radius = baseRadius * zoomFactor;
                projection
                    .translate([globeWidth / 2, globeHeight / 2])
                    .scale(radius)
                    .rotate(currentRotation);

                const clipR = radius;
                const centerX = globeWidth / 2;
                const centerY = globeHeight / 2;

                if (sphereBgEl) {
                    sphereBgEl.setAttribute('cx', String(centerX));
                    sphereBgEl.setAttribute('cy', String(centerY));
                    sphereBgEl.setAttribute('r', String(clipR));
                }
                if (sphereBorderEl) {
                    sphereBorderEl.setAttribute('cx', String(centerX));
                    sphereBorderEl.setAttribute('cy', String(centerY));
                    sphereBorderEl.setAttribute('r', String(clipR));
                }
                if (clipCircleEl) {
                    clipCircleEl.setAttribute('cx', String(centerX));
                    clipCircleEl.setAttribute('cy', String(centerY));
                    clipCircleEl.setAttribute('r', String(clipR));
                }

                if (graticulePathEl && graticuleFeature) {
                    graticulePathEl.setAttribute('d', geoPath(graticuleFeature) || '');
                }

                countryPaths.forEach(function (entry) {
                    entry.el.setAttribute('d', geoPath(entry.feature) || '');
                });

                const centerLonLat = [-currentRotation[0], -currentRotation[1]];
                const maxAngle = Math.PI / 2 - 0.04;

                markerNodes.forEach(function (entry) {
                    const dist = d3.geoDistance(entry.item.lonLat, centerLonLat);
                    if (dist > maxAngle) {
                        entry.el.style.display = 'none';
                        return;
                    }
                    const pt = projection(entry.item.lonLat);
                    if (!pt || Number.isNaN(pt[0]) || Number.isNaN(pt[1])) {
                        entry.el.style.display = 'none';
                        return;
                    }
                    const dx = pt[0] - centerX;
                    const dy = pt[1] - centerY;
                    if (dx * dx + dy * dy > clipR * clipR) {
                        entry.el.style.display = 'none';
                        return;
                    }
                    if (pt[0] < -6 || pt[0] > globeWidth + 6 || pt[1] < -6 || pt[1] > globeHeight + 6) {
                        entry.el.style.display = 'none';
                        return;
                    }
                    entry.el.style.display = '';
                    entry.el.setAttribute('cx', String(pt[0]));
                    entry.el.setAttribute('cy', String(pt[1]));
                });

                updateGlobeColors();
                layoutGlobeLabels();
            }

            function spinGlobeTo(targetRotation) {
                if (!globeReady) return;
                if (spinAnimId) {
                    cancelAnimationFrame(spinAnimId);
                    spinAnimId = null;
                }
                const startLon = currentRotation[0];
                const startLat = currentRotation[1];
                let dLon = ((targetRotation[0] - startLon + 540) % 360) - 180;
                const dLat = targetRotation[1] - startLat;
                if (Math.abs(dLon) < 0.2 && Math.abs(dLat) < 0.2) {
                    currentRotation = [targetRotation[0], targetRotation[1], 0];
                    renderGlobe();
                    return;
                }

                const duration = 380;
                const startTime = performance.now();

                function step(now) {
                    const t = Math.min(1, (now - startTime) / duration);
                    const ease = 1 - Math.pow(1 - t, 3);
                    currentRotation = [startLon + dLon * ease, startLat + dLat * ease, 0];
                    renderGlobe();
                    if (t < 1) {
                        spinAnimId = requestAnimationFrame(step);
                    } else {
                        spinAnimId = null;
                    }
                }
                spinAnimId = requestAnimationFrame(step);
            }

            function applyCountrySelection() {
                const isFiltered = selectedCountryKey !== '';
                const selectedItem = isFiltered ? countryByKey[selectedCountryKey] : null;

                const resetBtn = document.getElementById('btn-map-reset-country');
                const activeBadge = document.getElementById('server-map-active-badge');
                if (resetBtn) resetBtn.classList.toggle('d-none', !isFiltered);
                if (activeBadge) {
                    if (selectedItem) {
                        activeBadge.textContent = '';
                        if (selectedItem.code && /^[a-zA-Z]{2}$/.test(selectedItem.code)) {
                            const flagEl = document.createElement('span');
                            flagEl.className = 'flag flag-country-' + selectedItem.code.toLowerCase() + ' flag-xs server-country-flag me-1';
                            flagEl.setAttribute('aria-hidden', 'true');
                            activeBadge.appendChild(flagEl);
                        }
                        activeBadge.appendChild(document.createTextNode(selectedItem.label + ' (' + selectedItem.count + ')'));
                        activeBadge.classList.remove('d-none');
                    } else {
                        activeBadge.classList.add('d-none');
                    }
                }

                document.querySelectorAll('.server-country-chip').forEach(function (chip) {
                    const active = chip.dataset.countryKey === selectedCountryKey;
                    chip.classList.toggle('btn-primary', active);
                    chip.classList.toggle('active', active);
                    chip.classList.toggle('btn-outline-secondary', !active);
                });

                document.querySelectorAll('.server-node-col').forEach(function (col) {
                    const match = !isFiltered || col.dataset.country === selectedCountryKey;
                    col.classList.toggle('d-none', !match);
                });

                document.querySelectorAll('.server-group-col').forEach(function (groupCol) {
                    const visibleNodes = groupCol.querySelectorAll('.server-node-col:not(.d-none)').length;
                    const countEl = groupCol.querySelector('.server-group-count-num');
                    if (countEl) {
                        countEl.textContent = String(visibleNodes);
                    }

                    groupCol.classList.toggle('d-none', visibleNodes === 0);

                    const toggleEl = groupCol.querySelector('.server-group-toggle');
                    const collapseEl = groupCol.querySelector('.collapse');
                    if (collapseEl) {
                        const shouldExpand = isFiltered
                            ? visibleNodes > 0
                            : groupCol.dataset.defaultCollapsed !== '1';
                        collapseEl.classList.toggle('show', shouldExpand);
                        if (toggleEl) {
                            toggleEl.setAttribute('aria-expanded', shouldExpand ? 'true' : 'false');
                        }
                    }
                });

                if (globeReady) {
                    updateGlobeColors();
                    layoutGlobeLabels();
                }
            }

            function selectCountry(key, animateGlobe) {
                if (key !== '' && selectedCountryKey === key) {
                    selectedCountryKey = '';
                } else {
                    selectedCountryKey = key;
                }
                applyCountrySelection();
                if (animateGlobe && selectedCountryKey !== '') {
                    const item = countryByKey[selectedCountryKey];
                    if (item && item.lonLat) {
                        const targetLat = Math.max(-55, Math.min(55, -item.lonLat[1]));
                        spinGlobeTo([-item.lonLat[0], targetLat, 0]);
                    }
                }
            }

            function updateGlobeDimensions() {
                const wrap = document.getElementById('server-world-globe-wrap');
                if (!wrap || !svgEl) return;
                const rect = wrap.getBoundingClientRect();
                const baseHeight = window.innerWidth < 768 ? 260 : 360;
                globeWidth = Math.max(200, Math.round(rect.width) || baseHeight);
                globeHeight = Math.max(baseHeight, Math.round(rect.height) || baseHeight);
                baseRadius = Math.max(96, Math.min(globeWidth, globeHeight) / 2 - 6);
                svgEl.setAttribute('viewBox', '0 0 ' + globeWidth + ' ' + globeHeight);
            }

            function buildGlobeDom() {
                svgEl = document.getElementById('server-world-globe');
                if (!svgEl) return;
                svgEl.innerHTML = '';
                updateGlobeDimensions();

                const defs = document.createElementNS(SVG_NS, 'defs');
                const grad = document.createElementNS(SVG_NS, 'radialGradient');
                grad.setAttribute('id', 'globe-ocean-grad');
                grad.setAttribute('cx', '35%');
                grad.setAttribute('cy', '30%');
                grad.setAttribute('r', '70%');

                const stop1 = document.createElementNS(SVG_NS, 'stop');
                stop1.setAttribute('id', 'globe-ocean-stop1');
                stop1.setAttribute('offset', '0%');
                const stop2 = document.createElementNS(SVG_NS, 'stop');
                stop2.setAttribute('id', 'globe-ocean-stop2');
                stop2.setAttribute('offset', '100%');
                grad.appendChild(stop1);
                grad.appendChild(stop2);
                defs.appendChild(grad);

                const clip = document.createElementNS(SVG_NS, 'clipPath');
                clip.setAttribute('id', 'globe-sphere-clip');
                clipCircleEl = document.createElementNS(SVG_NS, 'circle');
                clip.appendChild(clipCircleEl);
                defs.appendChild(clip);
                svgEl.appendChild(defs);

                sphereBgEl = document.createElementNS(SVG_NS, 'circle');
                sphereBgEl.setAttribute('fill', 'url(#globe-ocean-grad)');
                svgEl.appendChild(sphereBgEl);

                const clippedGroup = document.createElementNS(SVG_NS, 'g');
                clippedGroup.setAttribute('clip-path', 'url(#globe-sphere-clip)');
                svgEl.appendChild(clippedGroup);

                graticulePathEl = document.createElementNS(SVG_NS, 'path');
                graticulePathEl.setAttribute('fill', 'none');
                graticulePathEl.setAttribute('stroke-width', '0.6');
                clippedGroup.appendChild(graticulePathEl);

                const countriesGroup = document.createElementNS(SVG_NS, 'g');
                clippedGroup.appendChild(countriesGroup);

                let draggedRecently = false;
                countryPaths = [];
                worldFeatures.forEach(function (feature) {
                    const numId = String(feature.id ?? '').padStart(3, '0');
                    const alpha2 = NUMERIC_TO_ALPHA2[numId] || '';
                    const item = alpha2 ? (countryByCode[alpha2] || null) : null;
                    const pathEl = document.createElementNS(SVG_NS, 'path');
                    pathEl.setAttribute('stroke-width', '0.5');
                    if (item) {
                        pathEl.style.cursor = 'pointer';
                        pathEl.addEventListener('pointerenter', function (e) { showTooltip(item, e.clientX, e.clientY); });
                        pathEl.addEventListener('pointermove', function (e) { showTooltip(item, e.clientX, e.clientY); });
                        pathEl.addEventListener('pointerleave', hideTooltip);
                        pathEl.addEventListener('click', function () {
                            if (draggedRecently) return;
                            selectCountry(item.key, false);
                        });
                    }
                    countriesGroup.appendChild(pathEl);
                    countryPaths.push({ feature: feature, country: item, el: pathEl });
                });

                sphereBorderEl = document.createElementNS(SVG_NS, 'circle');
                sphereBorderEl.setAttribute('fill', 'none');
                sphereBorderEl.setAttribute('stroke-width', '1');
                svgEl.appendChild(sphereBorderEl);

                const markersGroup = document.createElementNS(SVG_NS, 'g');
                svgEl.appendChild(markersGroup);
                const labelsGroup = document.createElementNS(SVG_NS, 'g');
                svgEl.appendChild(labelsGroup);

                markerNodes = [];
                labelNodes = [];
                markerCountries.forEach(function (item) {
                    const circleEl = document.createElementNS(SVG_NS, 'circle');
                    circleEl.setAttribute('stroke', '#ffffff');
                    circleEl.setAttribute('stroke-width', '1.3');
                    circleEl.style.cursor = 'pointer';
                    circleEl.addEventListener('pointerenter', function (e) { showTooltip(item, e.clientX, e.clientY); });
                    circleEl.addEventListener('pointermove', function (e) { showTooltip(item, e.clientX, e.clientY); });
                    circleEl.addEventListener('pointerleave', hideTooltip);
                    circleEl.addEventListener('click', function (e) {
                        e.stopPropagation();
                        if (draggedRecently) return;
                        selectCountry(item.key, false);
                    });
                    markersGroup.appendChild(circleEl);
                    markerNodes.push({ item: item, el: circleEl });

                    const textEl = document.createElementNS(SVG_NS, 'text');
                    textEl.setAttribute('font-size', '9.5');
                    textEl.setAttribute('font-weight', '600');
                    textEl.setAttribute('dominant-baseline', 'central');
                    textEl.setAttribute('stroke-width', '2.2');
                    textEl.setAttribute('paint-order', 'stroke');
                    textEl.textContent = item.displayLabel;
                    labelsGroup.appendChild(textEl);
                    labelNodes.push({ item: item, el: textEl });
                });

                const drag = { active: false, pointerId: null, lastX: 0, lastY: 0, movedDist: 0 };
                svgEl.addEventListener('pointerdown', function (e) {
                    if (e.pointerType === 'mouse' && e.button !== 0) return;
                    if (spinAnimId) {
                        cancelAnimationFrame(spinAnimId);
                        spinAnimId = null;
                    }
                    drag.active = true;
                    drag.pointerId = e.pointerId;
                    drag.lastX = e.clientX;
                    drag.lastY = e.clientY;
                    drag.movedDist = 0;
                    draggedRecently = false;
                });

                svgEl.addEventListener('pointermove', function (e) {
                    if (!drag.active || e.pointerId !== drag.pointerId) return;
                    const dx = e.clientX - drag.lastX;
                    const dy = e.clientY - drag.lastY;
                    drag.lastX = e.clientX;
                    drag.lastY = e.clientY;
                    drag.movedDist += Math.hypot(dx, dy);

                    if (drag.movedDist >= 4) {
                        draggedRecently = true;
                        hideTooltip();
                        if (typeof svgEl.setPointerCapture === 'function') {
                            try {
                                if (!svgEl.hasPointerCapture(e.pointerId)) svgEl.setPointerCapture(e.pointerId);
                            } catch (_) {}
                        }
                    }

                    const sens = 0.42 / zoomFactor;
                    currentRotation[0] += dx * sens;
                    currentRotation[1] = Math.max(-65, Math.min(65, currentRotation[1] - dy * sens));
                    renderGlobe();
                });

                function endDrag(e) {
                    if (!drag.active || e.pointerId !== drag.pointerId) return;
                    drag.active = false;
                    drag.pointerId = null;
                    if (typeof svgEl.releasePointerCapture === 'function') {
                        try {
                            if (svgEl.hasPointerCapture(e.pointerId)) svgEl.releasePointerCapture(e.pointerId);
                        } catch (_) {}
                    }
                    if (draggedRecently) {
                        setTimeout(function () { draggedRecently = false; }, 60);
                    }
                }

                svgEl.addEventListener('pointerup', endDrag);
                svgEl.addEventListener('pointercancel', endDrag);
            }

            function initGlobe() {
                const globeCol = document.getElementById('server-globe-col');
                const controls = document.getElementById('server-globe-controls');
                if (typeof d3 === 'undefined' || typeof d3.geoOrthographic !== 'function' || typeof topojson === 'undefined') {
                    if (globeCol) globeCol.classList.add('d-none');
                    if (controls) controls.classList.add('d-none');
                    return;
                }

                projection = d3.geoOrthographic().clipAngle(90);
                geoPath = d3.geoPath(projection);
                graticuleFeature = d3.geoGraticule10();

                fetch(serverAtlasUrl)
                    .then(function (res) {
                        if (!res.ok) throw new Error('Atlas fetch failed');
                        return res.json();
                    })
                    .then(function (topology) {
                        if (!topology || !topology.objects || !topology.objects.countries) {
                            throw new Error('Invalid atlas topology');
                        }
                        worldFeatures = topojson.feature(topology, topology.objects.countries).features || [];
                        buildGlobeDom();
                        globeReady = true;
                        renderGlobe();
                    })
                    .catch(function (err) {
                        console.error('Failed to load world globe:', err);
                        if (globeCol) globeCol.classList.add('d-none');
                        if (controls) controls.classList.add('d-none');
                    });
            }

            document.querySelectorAll('.server-country-chip').forEach(function (chip) {
                chip.addEventListener('click', function () {
                    const key = chip.dataset.countryKey || '';
                    if (key === '') {
                        selectedCountryKey = '';
                        applyCountrySelection();
                        spinGlobeTo(DEFAULT_ROTATION);
                    } else {
                        selectCountry(key, true);
                    }
                });
            });

            const resetBtn = document.getElementById('btn-map-reset-country');
            if (resetBtn) {
                resetBtn.addEventListener('click', function () {
                    selectedCountryKey = '';
                    applyCountrySelection();
                    spinGlobeTo(DEFAULT_ROTATION);
                });
            }

            document.getElementById('btn-globe-zoom-in')?.addEventListener('click', function () {
                zoomFactor = Math.min(3.5, Number((zoomFactor * 1.55).toFixed(2)));
                renderGlobe();
            });
            document.getElementById('btn-globe-zoom-out')?.addEventListener('click', function () {
                const next = zoomFactor / 1.55;
                zoomFactor = next < 1.08 ? 1 : Number(next.toFixed(2));
                renderGlobe();
            });
            document.getElementById('btn-globe-home')?.addEventListener('click', function () {
                zoomFactor = 1;
                spinGlobeTo(DEFAULT_ROTATION);
            });

            if (document.readyState === 'loading') {
                document.addEventListener('DOMContentLoaded', initGlobe);
            } else {
                initGlobe();
            }

            let resizeTimer = null;
            window.addEventListener('resize', function () {
                clearTimeout(resizeTimer);
                resizeTimer = setTimeout(function () {
                    if (globeReady) {
                        updateGlobeDimensions();
                        renderGlobe();
                    }
                }, 150);
            });

            if (typeof MutationObserver === 'function') {
                const themeObserver = new MutationObserver(function () {
                    updateGlobeColors();
                });
                themeObserver.observe(document.documentElement, { attributes: true, attributeFilter: ['data-bs-theme'] });
                if (document.body) {
                    themeObserver.observe(document.body, { attributes: true, attributeFilter: ['data-bs-theme'] });
                }
            }
        })();
        {/literal}
    </script>
    <div class="modal modal-blur fade" id="rotate-ipv6-confirm-modal" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog modal-sm modal-dialog-centered" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">{trans key='user.server_rotate_ipv6_confirm_title'}</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <p id="rotate-ipv6-confirm-text" class="text-secondary mb-0"></p>
                    <div id="rotate-ipv6-confirm-limits" class="mt-2 pt-2 border-top text-secondary small d-flex flex-column gap-1"></div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn me-auto" data-bs-dismiss="modal">{trans key='common.cancel'}</button>
                    <button type="button" class="btn btn-primary" id="rotate-ipv6-confirm-btn">{trans key='common.confirm'}</button>
                </div>
            </div>
        </div>
    </div>

    <script>
        (function () {
            const rotateLabelIdle = '{trans key="user.server_rotate_ipv6" escape="js"}';
            const rotateLabelBusy = '{trans key="user.server_rotate_ipv6_loading" escape="js"}';
            const rotateFailedMsg = '{trans key="user.server_rotate_ipv6_failed" escape="js"}';
            const rotateConfirmDesc = '{trans key="user.server_rotate_ipv6_confirm_desc" node="__NODE__" escape="js"}';
            const rotateCooldownSec = {$ipv6_rotate_cooldown|default:60};
            const rotateDailyLimit = {$ipv6_rotate_daily_limit|default:5};
            const rotateLimitCooldownTpl = '{trans key="user.server_rotate_ipv6_limit_cooldown" seconds="__SECONDS__" escape="js"}';
            const rotateLimitCooldownNone = '{trans key="user.server_rotate_ipv6_limit_cooldown_none" escape="js"}';
            const rotateLimitDailyTpl = '{trans key="user.server_rotate_ipv6_limit_daily" used="__USED__" limit="__LIMIT__" escape="js"}';
            const rotateLimitDailyNoneTpl = '{trans key="user.server_rotate_ipv6_limit_daily_none" used="__USED__" escape="js"}';
            const ipv6FallbackLabel = '{trans key="user.server_user_ipv6_fallback" escape="js"}';
            {literal}
            const confirmModalEl = document.getElementById('rotate-ipv6-confirm-modal');
            const confirmTextEl = document.getElementById('rotate-ipv6-confirm-text');
            const confirmLimitsEl = document.getElementById('rotate-ipv6-confirm-limits');
            const confirmBtn = document.getElementById('rotate-ipv6-confirm-btn');
            let confirmModal = null;
            let pendingRotate = null;

            function getConfirmModal() {
                if (!confirmModal && confirmModalEl && typeof tabler !== 'undefined') {
                    const Modal = tabler.Modal || (tabler.bootstrap && tabler.bootstrap.Modal);
                    if (Modal) {
                        confirmModal = new Modal(confirmModalEl);
                    }
                }
                return confirmModal;
            }

            function splitIpv6Display(ip) {
                const str = String(ip || '');
                const parts = str.split(':');
                if (parts.length < 5) {
                    return [str, ''];
                }
                const tail = ':' + parts.slice(-3).join(':');
                return [str.slice(0, str.length - tail.length), tail];
            }

            function getLimitLines(todayUsed) {
                const cooldownText = rotateCooldownSec > 0
                    ? rotateLimitCooldownTpl.replace('__SECONDS__', String(rotateCooldownSec))
                    : rotateLimitCooldownNone;
                const dailyText = rotateDailyLimit > 0
                    ? rotateLimitDailyTpl.replace('__USED__', String(todayUsed)).replace('__LIMIT__', String(rotateDailyLimit))
                    : rotateLimitDailyNoneTpl.replace('__USED__', String(todayUsed));
                return [cooldownText, dailyText];
            }

            function renderConfirmLimits(todayUsed) {
                if (!confirmLimitsEl) return;
                const lines = getLimitLines(todayUsed);
                confirmLimitsEl.innerHTML = '';

                const icons = ['ti-clock', 'ti-repeat'];
                lines.forEach(function (text, idx) {
                    const row = document.createElement('div');
                    row.className = 'd-flex align-items-center';
                    const icon = document.createElement('i');
                    icon.className = 'ti ' + icons[idx] + ' me-1 flex-shrink-0';
                    const span = document.createElement('span');
                    span.textContent = text;
                    row.appendChild(icon);
                    row.appendChild(span);
                    confirmLimitsEl.appendChild(row);
                });
            }

            function executeRotate(nodeId, btn) {
                const labelEl = btn ? btn.querySelector('span') : null;
                if (btn) btn.disabled = true;
                if (labelEl) labelEl.textContent = rotateLabelBusy;

                fetch('/user/server/' + encodeURIComponent(nodeId) + '/rotate_ipv6', {
                    method: 'POST',
                    headers: { 'Accept': 'application/json' },
                })
                    .then(function (res) { return res.json(); })
                    .then(function (data) {
                        if (data && data.ret === 1 && data.ip) {
                            const wrapEl = document.getElementById('user-ipv6-text-' + nodeId);
                            const headEl = document.getElementById('user-ipv6-head-' + nodeId);
                            const tailEl = document.getElementById('user-ipv6-tail-' + nodeId);
                            const parts = splitIpv6Display(data.ip);
                            const prefixBits = wrapEl ? (wrapEl.dataset.prefixBits || '') : '';
                            const suffix = prefixBits !== '' ? '/' + prefixBits : '';
                            const fullDisplay = data.ip + suffix;
                            if (wrapEl) {
                                wrapEl.setAttribute(
                                    'title',
                                    wrapEl.dataset.fallback === '1' ? (fullDisplay + ' - ' + ipv6FallbackLabel) : fullDisplay
                                );
                            }
                            if (headEl) headEl.textContent = parts[0];
                            if (tailEl) tailEl.textContent = parts[1] + suffix;
                            if (btn && data.today_used !== undefined) {
                                btn.dataset.todayUsed = String(data.today_used);
                            }
                            if (typeof showToast === 'function') {
                                showToast(data.msg || '');
                            }
                        } else if (typeof showToast === 'function') {
                            showToast((data && data.msg) ? data.msg : rotateFailedMsg, 'danger');
                        }
                    })
                    .catch(function () {
                        if (typeof showToast === 'function') {
                            showToast(rotateFailedMsg, 'danger');
                        }
                    })
                    .finally(function () {
                        if (btn) btn.disabled = false;
                        if (labelEl) labelEl.textContent = rotateLabelIdle;
                    });
            }

            document.addEventListener('click', function (e) {
                const btn = e.target.closest('.btn-rotate-ipv6');
                if (!btn || btn.disabled) return;
                const nodeId = btn.dataset.nodeId;
                if (!nodeId) return;
                const nodeName = btn.dataset.nodeName || ('#' + nodeId);
                const todayUsed = Number(btn.dataset.todayUsed || 0);
                const msg = rotateConfirmDesc.replace('__NODE__', nodeName);
                const modal = getConfirmModal();

                if (modal && confirmTextEl) {
                    pendingRotate = { nodeId: nodeId, btn: btn };
                    confirmTextEl.textContent = msg;
                    renderConfirmLimits(todayUsed);
                    modal.show();
                } else if (window.confirm(msg + '\n' + getLimitLines(todayUsed).join('\n'))) {
                    executeRotate(nodeId, btn);
                }
            });

            if (confirmBtn) {
                confirmBtn.addEventListener('click', function () {
                    if (!pendingRotate) return;
                    const target = pendingRotate;
                    pendingRotate = null;
                    const modal = getConfirmModal();
                    if (modal) modal.hide();
                    executeRotate(target.nodeId, target.btn);
                });
            }
            {/literal}
        })();
    </script>
    {/if}

    {include file="user/footer.tpl"}
