(function () {
    'use strict';

    var EPS = 0.000001;
    var STORAGE_KEY = 'next_node_choice_only';

    function loadStoredParam() {
        try {
            return window.localStorage ? (window.localStorage.getItem(STORAGE_KEY) || '').trim() : '';
        } catch (e) {
            return '';
        }
    }

    function saveStoredParam(param) {
        try {
            if (!window.localStorage) {
                return;
            }
            if (param) {
                window.localStorage.setItem(STORAGE_KEY, param);
            } else {
                window.localStorage.removeItem(STORAGE_KEY);
            }
        } catch (e) {
            // Ignore storage errors (private mode / quota)
        }
    }

    function parseParam(raw) {
        if (!raw || raw.length > 500) {
            return null;
        }
        var tokens = String(raw).trim().split('-');
        var regions = [];
        var rates = [];
        var seen = {};
        for (var i = 0; i < tokens.length; i++) {
            var token = tokens[i];
            if (!token || seen[token]) {
                continue;
            }
            seen[token] = true;
            if (/^[A-Z]{2}$/.test(token)) {
                regions.push(token);
            } else if (/^(\d{1,3}(?:\.\d{1,6})?)x$/.test(token)) {
                rates.push(parseFloat(token.slice(0, -1)));
            } else {
                return null;
            }
        }
        regions.sort();
        var rate = rates.length > 0 ? Math.min.apply(null, rates) : null;
        if (regions.length === 0 && rate === null) {
            return null;
        }
        return { regions: regions, rate: rate };
    }

    function hasOnlyQueryParam() {
        try {
            var url = new URL(window.location.href);
            return url.searchParams.has('only') || url.searchParams.has('only[]');
        } catch (e) {
            return /[?&]only(?:\[\])?=/.test(window.location.search || '');
        }
    }

    function formatRate(rate) {
        var str = Number(rate).toFixed(6).replace(/0+$/, '').replace(/\.$/, '');
        return str === '' ? '0' : str;
    }

    function withOnlySuffix(baseUrl, suffix) {
        if (!suffix) {
            return baseUrl;
        }
        return baseUrl.indexOf('?') !== -1
            ? baseUrl + '&' + suffix.slice(1)
            : baseUrl + suffix;
    }

    function encodeBase64(text) {
        try {
            return window.btoa(text);
        } catch (e) {
            return window.btoa(unescape(encodeURIComponent(text)));
        }
    }

    function buildImportUrl(template, baseSub, format, suffix) {
        if (!template) {
            return '';
        }
        var subWithOnly = withOnlySuffix(baseSub, suffix);
        var subFormatBase = format ? baseSub + '/' + format : baseSub;
        var subFormatWithOnly = withOnlySuffix(subFormatBase, suffix);
        return template
            .replace(/\{sub_format\}/g, subFormatWithOnly)
            .replace(/\{sub_base64\}/g, encodeBase64(subFormatWithOnly))
            .replace(/\{sub\}/g, subWithOnly);
    }

    function setButtonState(el, active) {
        if (!el) {
            return;
        }
        el.classList.toggle('btn-primary', active);
        el.classList.toggle('btn-outline-secondary', !active);
        if (active) {
            el.setAttribute('aria-current', 'true');
        } else {
            el.removeAttribute('aria-current');
        }
    }

    function initNodeChoice() {
        var root = document.getElementById('node-choice');
        var dataEl = document.getElementById('node-choice-data');
        if (!root || !dataEl) {
            return;
        }

        var data;
        try {
            data = JSON.parse(dataEl.textContent || '{}');
        } catch (e) {
            return;
        }

        var baseSub = root.getAttribute('data-sub-base-root') || '';
        var form = root.querySelector('form');
        var rateSelect = document.getElementById('node-choice-rate');
        var resetLink = root.querySelector('[data-node-choice-reset]');
        var allBtn = root.querySelector('[data-node-choice-all]');
        var dailyBtn = root.querySelector('[data-node-choice-daily]');
        var customBtn = root.querySelector('[data-node-choice-custom-btn]');
        var customCollapse = document.getElementById('node-choice-custom');
        var statusEl = root.querySelector('[data-node-choice-status]');
        var buckets = Array.isArray(data.buckets) ? data.buckets : [];
        var i18n = data.i18n || {};
        var textEmpty = i18n.empty || '没有符合条件的节点，放宽一点再试。';
        var textBackToAll = i18n.back_to_all || '改回全部';
        var textStatus = i18n.status || '下面的复制和一键导入都按当前筛选生成：%label%，共 %count% 个。节点有增减，更新订阅会跟着变。';
        var textFewHint = i18n.few_hint || '（当前少于 3 个，建议适当放宽）';
        var labelSep = typeof i18n.label_sep === 'string' ? i18n.label_sep : '，';
        var regionSep = typeof i18n.region_sep === 'string' ? i18n.region_sep : '、';
        var dailyRate = typeof data.daily_rate === 'number' ? data.daily_rate : null;
        var dailyValue = data.daily && data.daily.value ? String(data.daily.value) : '';

        var regionNames = {};
        if (Array.isArray(data.regions)) {
            data.regions.forEach(function (region) {
                regionNames[region.value] = region.text || region.value;
            });
        }

        function getCheckboxes() {
            return Array.prototype.slice.call(
                root.querySelectorAll('input[type="checkbox"][name="only[]"]')
            );
        }

        function parseRateValue(raw) {
            if (!raw) {
                return null;
            }
            var match = /^(\d{1,3}(?:\.\d{1,6})?)x$/.exec(String(raw).trim());
            return match ? parseFloat(match[1]) : null;
        }

        function countMatches(regions, rate) {
            var count = 0;
            for (var i = 0; i < buckets.length; i++) {
                var b = buckets[i];
                if (rate !== null && b.r > rate + EPS) {
                    continue;
                }
                if (regions.length > 0 && (!b.c || regions.indexOf(b.c) === -1)) {
                    continue;
                }
                count += b.n;
            }
            return count;
        }

        function closeCustomPanel() {
            if (!customCollapse) {
                return;
            }
            var CollapseClass =
                (window.bootstrap && window.bootstrap.Collapse) ||
                (window.tabler && window.tabler.Collapse) ||
                (window.tabler && window.tabler.bootstrap && window.tabler.bootstrap.Collapse);
            if (CollapseClass && typeof CollapseClass.getOrCreateInstance === 'function') {
                CollapseClass.getOrCreateInstance(customCollapse, { toggle: false }).hide();
            } else {
                customCollapse.classList.remove('show');
            }
            if (customBtn) {
                customBtn.setAttribute('aria-expanded', 'false');
            }
        }

        function updateSubscriptionUrls(suffix) {
            if (window.APP_CONFIG) {
                window.APP_CONFIG.onlySuffix = suffix;
            }

            var subEls = document.querySelectorAll('[data-sub-base]');
            for (var i = 0; i < subEls.length; i++) {
                var el = subEls[i];
                var url = withOnlySuffix(el.getAttribute('data-sub-base') || '', suffix);
                if (el.hasAttribute('data-clipboard-text')) {
                    el.setAttribute('data-clipboard-text', url);
                }
                if (el.hasAttribute('data-url')) {
                    el.setAttribute('data-url', url);
                }
            }

            var importEls = document.querySelectorAll('[data-import-template]');
            for (var j = 0; j < importEls.length; j++) {
                var link = importEls[j];
                var tpl = link.getAttribute('data-import-template') || '';
                var fmt = link.getAttribute('data-sub-format') || '';
                var importUrl = buildImportUrl(tpl, baseSub, fmt, suffix);
                if (importUrl) {
                    link.setAttribute('href', importUrl);
                }
            }
        }

        function renderStatus(isAll, isEmpty, label, chosenCount) {
            if (!statusEl) {
                return;
            }
            statusEl.textContent = '';

            if (isEmpty) {
                statusEl.className = 'small text-danger mt-2 mb-0';
                statusEl.appendChild(document.createTextNode(textEmpty));
                var backLink = document.createElement('a');
                backLink.href = '/user#node-choice';
                backLink.setAttribute('data-node-choice-preset', '');
                backLink.textContent = textBackToAll;
                statusEl.appendChild(backLink);
                return;
            }

            if (isAll) {
                statusEl.className = 'small text-secondary mt-2 mb-0 d-none';
                return;
            }

            statusEl.className = 'small text-secondary mt-2 mb-0';
            var text = textStatus
                .replace('%label%', label)
                .replace('%count%', String(chosenCount));
            if (chosenCount < 3) {
                text += textFewHint;
            }
            statusEl.textContent = text;
        }

        function updateBrowserUrl(param) {
            if (!window.history || typeof window.history.replaceState !== 'function') {
                return;
            }
            try {
                var url = new URL(window.location.href);
                url.searchParams.delete('only');
                url.searchParams.delete('only[]');
                if (param) {
                    url.searchParams.set('only', param);
                }
                window.history.replaceState(null, '', url.pathname + url.search + url.hash);
            } catch (e) {
                // Ignore invalid URL environments
            }
        }

        function applySelection(regions, rate, options) {
            var opts = options || {};
            var sortedRegions = regions.slice().sort();
            var isAll = sortedRegions.length === 0 && rate === null;
            var isDailyChosen =
                dailyRate !== null &&
                dailyValue !== '' &&
                sortedRegions.length === 0 &&
                rate !== null &&
                Math.abs(rate - dailyRate) < EPS;
            var isPicked = !isAll && !isDailyChosen;

            var parts = sortedRegions.slice();
            if (rate !== null) {
                parts.push(formatRate(rate) + 'x');
            }
            var param = parts.join('-');
            var suffix = param ? '?only=' + param : '';
            var chosenCount = countMatches(sortedRegions, rate);
            var isEmpty = !isAll && chosenCount === 0;

            var labelParts = [];
            if (sortedRegions.length > 0) {
                labelParts.push(
                    sortedRegions
                        .map(function (code) {
                            return regionNames[code] || code;
                        })
                        .join(regionSep)
                );
            }
            if (rate !== null) {
                labelParts.push('≤ ' + formatRate(rate) + 'x');
            }
            var label = labelParts.join(labelSep);

            setButtonState(allBtn, isAll);
            setButtonState(dailyBtn, isDailyChosen);
            if (customBtn) {
                customBtn.classList.toggle('btn-primary', isPicked);
                customBtn.classList.toggle('btn-outline-secondary', !isPicked);
            }
            if (resetLink) {
                resetLink.classList.toggle('d-none', isAll);
            }
            if (opts.closeCustom) {
                closeCustomPanel();
            }

            renderStatus(isAll, isEmpty, label, chosenCount);
            updateSubscriptionUrls(suffix);
            updateBrowserUrl(param);
            if (!opts.skipSave) {
                saveStoredParam(isAll ? '' : param);
            }
        }

        function readFormSelection() {
            var regions = [];
            getCheckboxes().forEach(function (cb) {
                if (cb.checked && /^[A-Z]{2}$/.test(cb.value)) {
                    regions.push(cb.value);
                }
            });
            var rate = rateSelect ? parseRateValue(rateSelect.value) : null;
            return { regions: regions, rate: rate };
        }

        function syncFormControls(regions, rate) {
            getCheckboxes().forEach(function (cb) {
                cb.checked = regions.indexOf(cb.value) !== -1;
            });
            if (rateSelect) {
                var nextVal = rate !== null ? formatRate(rate) + 'x' : '';
                rateSelect.value = '';
                if (nextVal !== '') {
                    for (var i = 0; i < rateSelect.options.length; i++) {
                        if (rateSelect.options[i].value === nextVal) {
                            rateSelect.value = nextVal;
                            break;
                        }
                    }
                }
            }
        }

        root.addEventListener('click', function (e) {
            var presetEl = e.target.closest('[data-node-choice-preset]');
            if (!presetEl || !root.contains(presetEl)) {
                return;
            }
            e.preventDefault();
            var preset = presetEl.getAttribute('data-node-choice-preset') || '';
            var rate = parseRateValue(preset);
            syncFormControls([], rate);
            applySelection([], rate, { closeCustom: true });
        });

        if (form) {
            form.addEventListener('change', function (e) {
                if (e.target && (e.target.name === 'only[]' || e.target.id === 'node-choice-rate')) {
                    var sel = readFormSelection();
                    applySelection(sel.regions, sel.rate, { closeCustom: false });
                }
            });

            form.addEventListener('submit', function (e) {
                e.preventDefault();
                var sel = readFormSelection();
                applySelection(sel.regions, sel.rate, { closeCustom: false });
            });
        }

        // Restore saved preference when opening /user without an explicit ?only= query param
        if (hasOnlyQueryParam()) {
            if (!data.is_all && !data.is_empty && data.param) {
                saveStoredParam(String(data.param));
            }
        } else {
            var stored = parseParam(loadStoredParam());
            if (stored) {
                var validRegions = stored.regions.filter(function (code) {
                    return Object.prototype.hasOwnProperty.call(regionNames, code);
                });
                if (
                    (validRegions.length > 0 || stored.rate !== null) &&
                    countMatches(validRegions, stored.rate) > 0
                ) {
                    syncFormControls(validRegions, stored.rate);
                    applySelection(validRegions, stored.rate, { closeCustom: false, skipSave: true });
                } else {
                    saveStoredParam('');
                }
            }
        }
    }

    if (document.readyState === 'complete') {
        initNodeChoice();
    } else {
        document.addEventListener('DOMContentLoaded', initNodeChoice);
    }
})();
