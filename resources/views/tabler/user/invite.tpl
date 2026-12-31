{include file='user/header.tpl' page_title='user.invite_title'|trans page_section='common.my_account'|trans page_subtitle='user.invite_subtitle'|trans}

<div class="page-wrapper">
    <div class="container-xl next-page-header-moved">
        <div class="page-header d-print-none next-page-header-moved">
            <div class="row align-items-center">
                <div class="col">
                    <h2 class="page-title">
                        <span class="home-title">{trans key='user.invite_title'}</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">{trans key='user.invite_subtitle'}</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            <div class="row row-deck row-cards">
                <div class="col-12">
                    <div class="row row-deck row-cards">
                        <div class="col-sm-12 col-lg-6">
                            <div class="card next-kpi-card">
                                <div class="card-body d-flex flex-column">
                                    <div class="next-kpi-header mb-2">
                                        <div class="next-kpi-label">{trans key='user.invite_rules'}</div>
                                        <span class="next-kpi-icon bg-green-lt text-green">
                                            <i class="ti ti-coin icon"></i>
                                        </span>
                                    </div>
                                    <ul class="text-secondary small ps-3 mb-3">
                                        <li class="mb-1">{trans key='user.invite_reward_rate_desc' rate="<code>{$invite_reward_rate}</code>"}</li>
                                        <li>{trans key='user.invite_reward_exception'}</li>
                                    </ul>
                                    <div class="mt-auto pt-2 border-top d-flex align-items-center justify-content-between">
                                        <span class="text-secondary small">{trans key='user.total_referral_reward' amount="<strong class='text-body fs-3 ms-1 tabular-nums'>{$paybacks_sum}</strong>"}</span>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-12 col-lg-6">
                            <div class="card">
                                <div class="card-body d-flex flex-column">
                                    <div class="next-kpi-header mb-3">
                                        <div class="next-kpi-label">{trans key='user.invitation_link'}</div>
                                        <span class="next-kpi-icon bg-primary-lt text-primary">
                                            <i class="ti ti-link icon"></i>
                                        </span>
                                    </div>
                                    {if $can_invite}
                                    <div class="input-group mb-3">
                                        <input class="form-control" id="invite-url" dir="ltr" value="{$invite_url|escape}" readonly>
                                        <button type="button" data-clipboard-text="{$invite_url|escape}"
                                                class="copy btn btn-primary">
                                            <i class="ti ti-copy icon me-1"></i>{trans key='common.copy'}
                                        </button>
                                    </div>
                                    <div class="mt-auto d-flex">
                                        <button class="btn btn-sm btn-outline-danger ms-auto"
                                                hx-post="/user/invite/reset" hx-swap="none">
                                            <i class="ti ti-refresh icon me-1"></i>{trans key='common.reset'}
                                        </button>
                                    </div>
                                    {else}
                                    <p class="text-secondary mb-2">{trans key='user.no_invite_permission'}</p>
                                    <ul class="text-secondary small ps-3 mb-0">
                                        {foreach $invite_reasons as $reason}
                                            <li>{$reason|escape}</li>
                                        {/foreach}
                                    </ul>
                                    {/if}
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-12 my-3">
                    <div class="card">
                        <div class="card-header">
                            <h3 class="card-title">{trans key='user.rebate_history'}</h3>
                        </div>
                        <div class="table-responsive">
                            <table class="table card-table table-vcenter text-nowrap datatable">
                                <thead>
                                <tr>
                                    <th>{trans key='user.record_id'}</th>
                                    <th>{trans key='user.invitee_id'}</th>
                                    <th>{trans key='user.invitee_name'}</th>
                                    <th>{trans key='user.rebate_amount'}</th>
                                    <th>{trans key='user.rebate_time'}</th>
                                </tr>
                                </thead>
                                <tbody>
                                {foreach $paybacks as $payback}
                                    <tr>
                                        <td>{$payback->id}</td>
                                        <td>{$payback->userid}</td>
                                        <td>{$payback->user_name|escape}</td>
                                        <td>{$payback->ref_get} {trans key='user.cny'}</td>
                                        <td>{$payback->datetime}</td>
                                    </tr>
                                {/foreach}
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    {include file='user/footer.tpl'}
