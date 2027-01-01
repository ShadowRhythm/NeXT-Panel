<div class="card-inner" id="node-choice" data-theme="material" data-sub-base-root="{$UniversalSub|escape}">
    <p class="card-heading"><i class="icon icon-md">filter_list</i> 订阅里放哪些节点</p>
    <p>
        <a class="btn{if $node_choice['is_all']} btn-brand{/if}" data-node-choice-all data-node-choice-preset="" href="/user#node-choice">全部（{$node_choice['total']} 个）</a>
        {if $node_choice['daily'] !== null}
            <a class="btn{if $node_choice['daily']['is_chosen']} btn-brand{/if}" data-node-choice-daily data-node-choice-preset="{$node_choice['daily']['value']|escape}" href="/user?only={$node_choice['daily']['value']}#node-choice">日常 {$node_choice['daily']['text']}（{$node_choice['daily']['count']} 个）</a>
        {/if}
    </p>
    <details{if $node_choice['is_picked']} open{/if}>
        <summary class="btn btn-flat">自己选</summary>
        <form method="get" action="/user#node-choice" style="margin-top: 8px;">
            {if count($node_choice['regions']) > 1}
                <p><strong>地区：</strong>
                    {foreach $node_choice['regions'] as $region}
                        <label style="margin-right: 10px; font-weight: normal;">
                            <input type="checkbox" name="only[]" value="{$region['value']|escape}"{if $region['is_chosen']} checked{/if}>
                            {$region['text']|escape}（{$region['count']}）
                        </label>
                    {/foreach}
                </p>
            {/if}
            {if count($node_choice['rates']) > 1}
                <div class="form-group form-group-label" style="max-width: 240px;">
                    <label class="floating-label" for="node-choice-rate">最高倍率</label>
                    <select class="form-control" id="node-choice-rate" name="only[]">
                        <option value="">不限</option>
                        {foreach $node_choice['rates'] as $rate}
                            <option value="{$rate['value']|escape}"{if $rate['is_chosen']} selected{/if}>{$rate['text']|escape}（{$rate['count']} 个）</option>
                        {/foreach}
                    </select>
                </div>
            {/if}
            <button class="btn btn-brand" type="submit">就用这些</button>
        </form>
    </details>
    {if $node_choice['is_empty']}
        <p class="text-red" data-node-choice-status>没有符合条件的节点。<a href="/user#node-choice" data-node-choice-preset="">改回全部</a></p>
    {elseif ! $node_choice['is_all']}
        <p class="text-black-hint" data-node-choice-status>下方复制和一键导入按当前筛选生成：{$node_choice['label']|escape}，共 {$node_choice['chosen_count']} 个。</p>
    {else}
        <p class="text-black-hint" data-node-choice-status style="display: none;"></p>
    {/if}
    <script type="application/json" id="node-choice-data">{$node_choice_json|default:'{}' nofilter}</script>
    <script src="/assets/js/node-choice.js?v=1" defer></script>
</div>
