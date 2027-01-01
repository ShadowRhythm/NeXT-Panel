<div class="node-choice mb-3 p-3 bg-body-tertiary border rounded" id="node-choice" data-theme="tabler" data-sub-base-root="{$UniversalSub|escape}">
    <div class="d-flex align-items-center justify-content-between gap-2 mb-2">
        <div class="fw-medium">
            <i class="ti ti-filter icon me-1"></i>{trans key='user.node_choice_title'}
        </div>
        <a href="/user#node-choice" class="small link-secondary{if $node_choice['is_all']} d-none{/if}" data-node-choice-reset data-node-choice-preset="">{trans key='user.node_choice_reset'}</a>
    </div>
    <div class="d-flex flex-wrap gap-2 align-items-center">
        <a class="btn btn-sm {if $node_choice['is_all']}btn-primary{else}btn-outline-secondary{/if}"
           {if $node_choice['is_all']}aria-current="true"{/if}
           data-node-choice-all data-node-choice-preset=""
           href="/user#node-choice">{trans key='user.node_choice_all' count=$node_choice['total']}</a>
        {if $node_choice['daily'] !== null}
            <a class="btn btn-sm {if $node_choice['daily']['is_chosen']}btn-primary{else}btn-outline-secondary{/if}"
               {if $node_choice['daily']['is_chosen']}aria-current="true"{/if}
               data-node-choice-daily data-node-choice-preset="{$node_choice['daily']['value']|escape}"
               href="/user?only={$node_choice['daily']['value']}#node-choice">{trans key='user.node_choice_daily' rate=$node_choice['daily']['text'] count=$node_choice['daily']['count']}</a>
        {/if}
        <button class="btn btn-sm {if $node_choice['is_picked']}btn-primary{else}btn-outline-secondary{/if}"
                type="button" data-bs-toggle="collapse" data-bs-target="#node-choice-custom"
                data-node-choice-custom-btn
                aria-expanded="{if $node_choice['is_picked']}true{else}false{/if}" aria-controls="node-choice-custom">
            {trans key='user.node_choice_custom'} <i class="ti ti-chevron-down ms-1"></i>
        </button>
    </div>
    <div class="collapse {if $node_choice['is_picked']}show{/if} mt-3" id="node-choice-custom">
        <form method="get" action="/user#node-choice">
            {if count($node_choice['regions']) > 1}
                <div class="mb-2">
                    <div class="form-label small mb-1">{trans key='user.node_choice_region'}</div>
                    <div class="form-selectgroup">
                        {foreach $node_choice['regions'] as $region}
                            <label class="form-selectgroup-item">
                                <input class="form-selectgroup-input" type="checkbox" name="only[]"
                                       value="{$region['value']|escape}"{if $region['is_chosen']} checked{/if}>
                                <span class="form-selectgroup-label py-1 px-2 small d-inline-flex align-items-center gap-1">
                                    <span class="flag flag-country-{$region['code_lower']|escape} flag-xs flex-shrink-0" aria-hidden="true"></span>
                                    <span>{$region['text']|escape}</span>
                                    <span class="text-secondary">{$region['count']}</span>
                                </span>
                            </label>
                        {/foreach}
                    </div>
                </div>
            {/if}
            {if count($node_choice['rates']) > 1}
                <div class="mb-2">
                    <label class="form-label small mb-1" for="node-choice-rate">{trans key='user.node_choice_max_rate'}</label>
                    <select class="form-select form-select-sm" style="max-width: 14rem;" id="node-choice-rate" name="only[]">
                        <option value="">{trans key='user.node_choice_unlimited'}</option>
                        {foreach $node_choice['rates'] as $rate}
                            <option value="{$rate['value']|escape}"{if $rate['is_chosen']} selected{/if}>{trans key='user.node_choice_rate_option' rate=$rate['text'] count=$rate['count']}</option>
                        {/foreach}
                    </select>
                </div>
            {/if}
            <button class="btn btn-sm btn-outline-secondary mt-1" type="button" data-bs-toggle="collapse" data-bs-target="#node-choice-custom" aria-controls="node-choice-custom">
                <i class="ti ti-chevron-up me-1"></i>{trans key='user.node_choice_collapse'}
            </button>
            <noscript>
                <button class="btn btn-sm btn-primary mt-1" type="submit">{trans key='user.node_choice_apply'}</button>
            </noscript>
        </form>
    </div>
    {if $node_choice['is_empty']}
        <div class="small text-danger mt-2 mb-0" data-node-choice-status>
            {trans key='user.node_choice_empty'}<a href="/user#node-choice" data-node-choice-preset="">{trans key='user.node_choice_back_to_all'}</a>
        </div>
    {elseif ! $node_choice['is_all']}
        <div class="small text-secondary mt-2 mb-0" data-node-choice-status>
            {trans key='user.node_choice_status' label=($node_choice['label']|escape) count=$node_choice['chosen_count']}{if $node_choice['chosen_count'] < 3}{trans key='user.node_choice_few_hint'}{/if}
        </div>
    {else}
        <div class="small text-secondary mt-2 mb-0 d-none" data-node-choice-status></div>
    {/if}
    {if $node_choice['has_high_rates']}
        <div class="small text-secondary mt-1 mb-0">
            {trans key='user.node_choice_high_rate_tip'}
        </div>
    {/if}
    <script type="application/json" id="node-choice-data">{$node_choice_json|default:'{}' nofilter}</script>
    <script src="/assets/js/node-choice.js?v=4" defer></script>
</div>
