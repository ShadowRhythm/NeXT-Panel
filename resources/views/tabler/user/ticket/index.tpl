{include file='user/header.tpl' page_title='user.ticket_title'|trans page_section='common.my_account'|trans page_subtitle='user.ticket_subtitle'|trans}

<div class="page-wrapper">
    <div class="container-xl">
        <div class="page-header d-print-none">
            <div class="row align-items-center">
                <div class="col next-page-header-moved">
                    <h2 class="page-title">
                        <span class="home-title my-3">{trans key='user.ticket_title'}</span>
                    </h2>
                    <div class="page-pretitle">
                        <span class="home-subtitle">{trans key='user.ticket_subtitle'}</span>
                    </div>
                </div>
                <div class="col-auto">
                    <div class="btn-list">
                        <button href="#" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#create-ticket">
                            <i class="icon ti ti-plus"></i>
                            {trans key='user.create_ticket'}
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            <div class="row row-deck row-cards">
                <div class="col-12">
                    <div class="row row-cards row-deck">
                        {if count($tickets) !== 0}
                            {foreach $tickets as $ticket}
                            <div class="col-md-4 col-sm-12">
                                <div class="card next-kpi-card">
                                    <div class="card-body d-flex flex-column">
                                        <div class="d-flex align-items-center justify-content-between gap-2 mb-2">
                                            <span class="text-secondary fw-semibold tabular-nums">#{$ticket->id}</span>
                                            {if $ticket->status !== 'closed'}
                                                <span class="badge bg-yellow-lt">{$ticket->status|escape}</span>
                                            {else}
                                                <span class="badge bg-green-lt">{$ticket->status|escape}</span>
                                            {/if}
                                        </div>
                                        <h3 class="card-title mb-2 text-truncate" title="{$ticket->title|escape}">
                                            {$ticket->title|escape}
                                        </h3>
                                    </div>
                                    <div class="card-footer">
                                        <div class="d-flex align-items-center justify-content-between gap-2">
                                            <span class="badge bg-azure-lt">{$ticket->type|escape}</span>
                                            <a href="/user/ticket/{$ticket->id}/view"
                                               class="btn btn-sm btn-primary ms-auto">{trans key='user.view'}</a>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            {/foreach}
                        {else}
                        <div class="card">
                            <div class="card-header">
                                <h3 class="card-title">{trans key='user.no_tickets'}</h3>
                            </div>
                            <div class="card-body">{trans key='user.no_tickets_desc'}</div>
                        </div>
                        {/if}
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="modal modal-blur fade" id="create-ticket" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-dialog-scrollable" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">{trans key='user.create_ticket'}</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <select id="ticket-type" class="form-select">
                            <option value="0">{trans key='user.ticket_type_select'}</option>
                            <option value="howto">{trans key='user.ticket_type_howto'}</option>
                            <option value="billing">{trans key='user.ticket_type_billing'}</option>
                            <option value="account">{trans key='user.ticket_type_account'}</option>
                            <option value="other">{trans key='user.ticket_type_other'}</option>
                        </select>
                    </div>
                    <div class="mb-3">
                        <input id="ticket-title" type="text" class="form-control" placeholder="{trans key='user.ticket_title_placeholder'}">
                    </div>
                    <div class="mb-3">
                        <textarea id="ticket-comment" class="form-control" rows="12" placeholder="{trans key='user.ticket_content_placeholder'}"></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn me-auto" data-bs-dismiss="modal">{trans key='common.cancel'}</button>
                    <button id="create-ticket-button" class="btn btn-primary" data-bs-dismiss="modal"
                            hx-post="/user/ticket" hx-swap="none"
                            hx-vals='js:{
                            title: document.getElementById("ticket-title").value,
                            comment: document.getElementById("ticket-comment").value,
                            type: document.getElementById("ticket-type").value }'>
                        {trans key='common.create'}
                    </button>
                </div>
            </div>
        </div>
    </div>

{include file='user/footer.tpl'}
