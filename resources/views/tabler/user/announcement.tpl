{include file='user/header.tpl' page_title='user.announcement_title'|trans page_section='common.usage'|trans page_subtitle='user.announcement_subtitle'|trans}

<div class="page-wrapper">
    <div class="container-xl next-page-header-moved">
        <div class="page-header d-print-none next-page-header-moved">
            <div class="row align-items-center">
                <div class="col">
                    <h2 class="page-title">
                        <span class="home-title">{trans key='user.announcement_title'}</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">{trans key='user.announcement_subtitle'}</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            <div class="row row-deck row-cards">
                <div class="col-12">
                    <div class="d-flex flex-column gap-3">
                        {foreach $anns as $ann}
                            <div class="card">
                                <div class="card-header py-2 px-3">
                                    <div class="d-flex align-items-center gap-2">
                                        <span class="next-kpi-icon bg-azure-lt text-azure">
                                            <i class="ti ti-speakerphone icon"></i>
                                        </span>
                                        <span class="fw-semibold tabular-nums">#{$ann->id}</span>
                                    </div>
                                    <div class="card-actions">
                                        <span class="badge bg-secondary-lt tabular-nums" dir="ltr">{$ann->date}</span>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <div class="text-body" style="overflow-wrap: anywhere; overflow-x: auto;">
                                        {$ann->content}
                                    </div>
                                </div>
                            </div>
                        {foreachelse}
                            <div class="card">
                                <div class="card-body text-center text-secondary py-5">
                                    <i class="ti ti-speakerphone mb-2 d-inline-block" style="font-size: 2rem; opacity: 0.5;"></i>
                                    <div>{trans key='user.no_announcement'}</div>
                                </div>
                            </div>
                        {/foreach}
                    </div>
                </div>
            </div>
        </div>
    </div>

{include file='user/footer.tpl'}
