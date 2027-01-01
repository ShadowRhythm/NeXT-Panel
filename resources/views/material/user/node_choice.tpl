<div class="card-inner" id="node-choice" data-theme="material" data-sub-base-root="{$UniversalSub|escape}">
    <p class="card-heading"><i class="icon icon-md">filter_list</i> {trans key='user.node_choice_title'}</p>
    <p>
        <a class="btn{if $node_choice['is_all']} btn-brand{/if}" data-node-choice-all data-node-choice-preset="" href="/user#node-choice">{trans key='user.node_choice_all' count=$node_choice['total']}</a>
        {if $node_choice['daily'] !== null}
            <a class="btn{if $node_choice['daily']['is_chosen']} btn-brand{/if}" data-node-choice-daily data-node-choice-preset="{$node_choice['daily']['value']|escape}" href="/user?only={$node_choice['daily']['value']}#node-choice">{trans key='user.node_choice_daily' rate=$node_choice['daily']['text'] count=$node_choice['daily']['count']}</a>
        {/if}
    </p>
    <details{if $node_choice['is_picked']} open{/if}>
        <summary class="btn btn-flat">{trans key='user.node_choice_custom'}</summary>
        <form method="get" action="/user#node-choice" style="margin-top: 8px;">
            {if count($node_choice['regions']) > 1}
                <p><strong>{trans key='user.node_choice_region'}</strong>
                    {foreach $node_choice['regions'] as $region}
                        <label style="margin-right: 10px; font-weight: normal;">
                            <input type="checkbox" name="only[]" value="{$region['value']|escape}"{if $region['is_chosen']} checked{/if}>
                            {if ! empty($region['flag'])}{$region['flag']} {/if}{$region['text']|escape}（{$region['count']}）
                        </label>
                    {/foreach}
                </p>
            {/if}
            {if count($node_choice['rates']) > 1}
                <div class="form-group form-group-label" style="max-width: 240px;">
                    <label class="floating-label" for="node-choice-rate">{trans key='user.node_choice_max_rate'}</label>
                    <select class="form-control" id="node-choice-rate" name="only[]">
                        <option value="">{trans key='user.node_choice_unlimited'}</option>
                        {foreach $node_choice['rates'] as $rate}
                            <option value="{$rate['value']|escape}"{if $rate['is_chosen']} selected{/if}>{trans key='user.node_choice_rate_option' rate=$rate['text'] count=$rate['count']}</option>
                        {/foreach}
                    </select>
                </div>
            {/if}
            <button class="btn btn-brand" type="submit">{trans key='user.node_choice_apply'}</button>
        </form>
    </details>
    {if $node_choice['is_empty']}
        <p class="text-red" data-node-choice-status>{trans key='user.node_choice_empty_short'}<a href="/user#node-choice" data-node-choice-preset="">{trans key='user.node_choice_back_to_all'}</a></p>
    {elseif ! $node_choice['is_all']}
        <p class="text-black-hint" data-node-choice-status>{trans key='user.node_choice_status_short' label=($node_choice['label']|escape) count=$node_choice['chosen_count']}</p>
    {else}
        <p class="text-black-hint" data-node-choice-status style="display: none;"></p>
    {/if}
    <script type="application/json" id="node-choice-data">{$node_choice_json|default:'{}' nofilter}</script>
    <script src="/assets/js/node-choice.js?v=2" defer></script>
</div>
