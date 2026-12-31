{include file='user/header.tpl'}

<main class="content">
    <div class="content-header ui-content-header">
        <div class="container">
            <h1 class="content-heading">邀请</h1>
        </div>
    </div>
    <div class="container">
        <section class="content-inner margin-top-no">
            <div class="row">
                <div class="col-xx-12 col-sm-6">
                    <div class="card margin-bottom-no">
                        <div class="card-main">
                            <div class="card-inner">
                                <p class="card-heading">邀请规则</p>
                                <p>当前返利比例：<code>{$invite_reward_rate}%</code></p>
                                <p>累计返利金额：<code>{$paybacks_sum}</code> 元</p>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-xx-12 col-sm-6">
                    <div class="card margin-bottom-no">
                        <div class="card-main">
                            <div class="card-inner">
                                <p class="card-heading">邀请链接</p>
                                {if $can_invite}
                                    <div class="invite-row">
                                        <input class="form-control cust-link" type="text" aria-label="邀请链接"
                                               value="{$invite_url|escape}" readonly>
                                        <button class="copy btn btn-subscription" type="button"
                                                data-clipboard-text="{$invite_url|escape}">复制</button>
                                    </div>
                                {else}
                                    {foreach $invite_reasons|default:[] as $reason}
                                        <p>{$reason|escape}</p>
                                    {/foreach}
                                {/if}
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <div class="card">
                <div class="card-main">
                    <div class="card-inner">
                        <p class="card-heading">返利记录</p>
                        <div class="table-responsive">
                            <table class="table table-hover">
                                <thead>
                                <tr>
                                    <th>#</th>
                                    <th>邀请用户 ID</th>
                                    <th>金额</th>
                                    <th>时间</th>
                                </tr>
                                </thead>
                                <tbody>
                                {foreach $paybacks as $payback}
                                    <tr>
                                        <td>{$payback->id}</td>
                                        <td>{$payback->userid}</td>
                                        <td>{$payback->ref_get}</td>
                                        <td>{$payback->datetime|date_format:'Y-m-d H:i:s'}</td>
                                    </tr>
                                {foreachelse}
                                    <tr>
                                        <td colspan="4">暂无返利记录</td>
                                    </tr>
                                {/foreach}
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </section>
    </div>
</main>

{include file='user/footer.tpl'}
