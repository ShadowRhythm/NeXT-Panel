<div class="node-choice mb-3 p-3 bg-body-tertiary border rounded" id="node-choice" data-theme="tabler" data-sub-base-root="{$UniversalSub|escape}">
    <div class="d-flex align-items-center justify-content-between gap-2 mb-2">
        <div class="fw-medium">
            <i class="ti ti-filter icon me-1"></i>订阅里放哪些节点
        </div>
        <a href="/user#node-choice" class="small link-secondary{if $node_choice['is_all']} d-none{/if}" data-node-choice-reset data-node-choice-preset="">重置为全部</a>
    </div>
    <div class="d-flex flex-wrap gap-2 align-items-center">
        <a class="btn btn-sm {if $node_choice['is_all']}btn-primary{else}btn-outline-secondary{/if}"
           {if $node_choice['is_all']}aria-current="true"{/if}
           data-node-choice-all data-node-choice-preset=""
           href="/user#node-choice">全部（{$node_choice['total']} 个）</a>
        {if $node_choice['daily'] !== null}
            <a class="btn btn-sm {if $node_choice['daily']['is_chosen']}btn-primary{else}btn-outline-secondary{/if}"
               {if $node_choice['daily']['is_chosen']}aria-current="true"{/if}
               data-node-choice-daily data-node-choice-preset="{$node_choice['daily']['value']|escape}"
               href="/user?only={$node_choice['daily']['value']}#node-choice">日常 {$node_choice['daily']['text']}（{$node_choice['daily']['count']} 个）</a>
        {/if}
        <button class="btn btn-sm {if $node_choice['is_picked']}btn-primary{else}btn-outline-secondary{/if}"
                type="button" data-bs-toggle="collapse" data-bs-target="#node-choice-custom"
                data-node-choice-custom-btn
                aria-expanded="{if $node_choice['is_picked']}true{else}false{/if}" aria-controls="node-choice-custom">
            自己选 <i class="ti ti-chevron-down ms-1"></i>
        </button>
    </div>
    <div class="collapse {if $node_choice['is_picked']}show{/if} mt-3" id="node-choice-custom">
        <form method="get" action="/user#node-choice">
            {if count($node_choice['regions']) > 1}
                <div class="mb-2">
                    <div class="form-label small mb-1">地区</div>
                    <div class="form-selectgroup">
                        {foreach $node_choice['regions'] as $region}
                            <label class="form-selectgroup-item">
                                <input class="form-selectgroup-input" type="checkbox" name="only[]"
                                       value="{$region['value']|escape}"{if $region['is_chosen']} checked{/if}>
                                <span class="form-selectgroup-label py-1 px-2 small">{$region['text']|escape} <span class="text-secondary">{$region['count']}</span></span>
                            </label>
                        {/foreach}
                    </div>
                </div>
            {/if}
            {if count($node_choice['rates']) > 1}
                <div class="mb-2">
                    <label class="form-label small mb-1" for="node-choice-rate">最高倍率</label>
                    <select class="form-select form-select-sm" style="max-width: 14rem;" id="node-choice-rate" name="only[]">
                        <option value="">不限</option>
                        {foreach $node_choice['rates'] as $rate}
                            <option value="{$rate['value']|escape}"{if $rate['is_chosen']} selected{/if}>{$rate['text']|escape}（{$rate['count']} 个）</option>
                        {/foreach}
                    </select>
                </div>
            {/if}
            <button class="btn btn-sm btn-primary mt-1" type="submit">就用这些</button>
        </form>
    </div>
    {if $node_choice['is_empty']}
        <div class="small text-danger mt-2 mb-0" data-node-choice-status>
            没有符合条件的节点，放宽一点再试。<a href="/user#node-choice" data-node-choice-preset="">改回全部</a>
        </div>
    {elseif ! $node_choice['is_all']}
        <div class="small text-secondary mt-2 mb-0" data-node-choice-status>
            下面的复制和一键导入都按当前筛选生成：{$node_choice['label']|escape}，共 {$node_choice['chosen_count']} 个。节点有增减，更新订阅会跟着变。{if $node_choice['chosen_count'] < 3}（当前少于 3 个，建议适当放宽）{/if}
        </div>
    {else}
        <div class="small text-secondary mt-2 mb-0 d-none" data-node-choice-status></div>
    {/if}
    {if $node_choice['has_high_rates']}
        <div class="small text-secondary mt-1 mb-0">
            Shadowrocket / Loon / Quantumult X / v2rayN 若无分组自动挑节点时，高倍节点也在内，建议使用「日常」。
        </div>
    {/if}
    <script type="application/json" id="node-choice-data">{$node_choice_json|default:'{}' nofilter}</script>
    <script src="/assets/js/node-choice.js?v=1" defer></script>
</div>
