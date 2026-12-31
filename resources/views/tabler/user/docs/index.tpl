{include file='user/header.tpl' page_title='user.docs_title'|trans page_section='common.usage'|trans page_subtitle='user.docs_subtitle'|trans}

<div class="page-wrapper">
    <div class="container-xl next-page-header-moved">
        <div class="page-header d-print-none next-page-header-moved">
            <div class="row align-items-center">
                <div class="col">
                    <h2 class="page-title">
                        <span class="home-title">{trans key='user.docs_title'}</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">{trans key='user.docs_subtitle'}</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="page-body">
        <div class="container-xl">
            <div class="row row-deck row-cards">
                <div class="col-12">
                    <div class="card">
                        <div class="card-header">
                            <h3 class="card-title">{trans key='user.docs_list'}</h3>
                        </div>
                        <div class="list-group list-group-flush list-group-hoverable">
                            {foreach $docs as $doc}
                                <div class="list-group-item">
                                    <div class="row align-items-center g-2">
                                        <div class="col-auto">
                                            <span class="next-kpi-icon bg-primary-lt text-primary">
                                                <i class="ti ti-file-text icon"></i>
                                            </span>
                                        </div>
                                        <div class="col text-truncate">
                                            <a href="/user/docs/{$doc->id}/view" class="text-reset fw-medium d-block text-truncate">{$doc->title}</a>
                                            <div class="d-block text-secondary small tabular-nums">
                                                {$doc->date}
                                            </div>
                                        </div>
                                        <div class="col-auto">
                                            <a class="btn btn-sm btn-outline-primary" href="/user/docs/{$doc->id}/view">
                                                {trans key='user.view'}
                                            </a>
                                        </div>
                                    </div>
                                </div>
                            {/foreach}
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

{include file='user/footer.tpl'}
