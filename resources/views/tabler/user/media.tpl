{include file='user/header.tpl' page_title='user.media_title'|trans page_section='common.usage'|trans page_subtitle='user.media_subtitle'|trans}
<script src="https://code.jquery.com/jquery-3.7.1.slim.min.js"></script>
<style>
.media-sticky-wrap {
    max-height: calc(100vh - 11rem);
    max-height: calc(100dvh - 11rem);
    overflow: auto;
    -webkit-overflow-scrolling: touch;
}

@media (min-width: 992px) {
    .media-sticky-wrap {
        max-height: calc(100vh - 7rem);
        max-height: calc(100dvh - 7rem);
    }
}

.media-sticky-wrap thead th {
    position: sticky;
    top: 0;
    z-index: 2;
    background-color: var(--tblr-bg-surface-tertiary, var(--tblr-bg-surface-secondary));
    box-shadow: inset 0 -1px 0 var(--tblr-border-color);
}
</style>

<div class="page-wrapper">
    <div class="container-xl next-page-header-moved">
        <div class="page-header d-print-none next-page-header-moved">
            <div class="row align-items-center">
                <div class="col">
                    <h2 class="page-title">
                        <span class="home-title">{trans key='user.media_title'}</span>
                    </h2>
                    <div class="page-pretitle my-3">
                        <span class="home-subtitle">{trans key='user.media_subtitle'}</span>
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
                        <div class="table-responsive media-sticky-wrap">
                            <table class="table card-table table-vcenter text-nowrap datatable">
                                <thead>
                                    <tr>
                                        <th>{trans key='user.node'}</th>
                                        {foreach $unlock_keys as $key}
                                            <th>{$key}</th>
                                        {/foreach}
                                        {foreach $ip_keys as $key}
                                            <th>{$key}</th>
                                        {/foreach}
                                        <th>{trans key='user.update_time'}</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    {foreach $results as $result}
                                        <tr>
                                            <td>{$result['node_name']}</td>
                                            {foreach $unlock_keys as $key}
                                                <td>
                                                    {if isset($result['unlock_item'][$key])}
                                                        <span>{$result['unlock_item'][$key]}</span>
                                                    {else}
                                                        <span class="text-secondary">-</span>
                                                    {/if}
                                                </td>
                                            {/foreach}
                                            {foreach $ip_keys as $key}
                                                <td>
                                                    {if isset($result['ip_info'][$key]) && $result['ip_info'][$key] !== ''}
                                                        <span class="badge bg-blue-lt">{$result['ip_info'][$key]}</span>
                                                    {else}
                                                        <span class="text-secondary">-</span>
                                                    {/if}
                                                </td>
                                            {/foreach}
                                            <td>{$result.created_at|date_format:"%Y-%m-%d %H:%M:%S"}</td>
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
<script>
$(document).ready(function(){
    $('td > span').each(function() {
        var text = $(this).text().trim();
        if (text.indexOf('DNS') !== -1) {
            $(this).addClass('badge bg-cyan-lt');
        } else if (text === 'Yes' || text.startsWith('Yes ') || text.startsWith('Yes(')) {
            $(this).addClass('badge bg-green-lt');
        } else if (text === 'No' || text.startsWith('No ') || text.startsWith('No(')) {
            $(this).addClass('badge bg-red-lt');
        } else if (text.indexOf('Only') !== -1) {
            $(this).addClass('badge bg-purple-lt');
        } else if (text.indexOf('Failed') !== -1) {
            $(this).addClass('badge bg-yellow-lt');
        }
    });
    // IP quality badge coloring
    $('td > span.badge.bg-blue-lt').each(function() {
        var text = $(this).text().trim();
        if (text === 'High') {
            $(this).removeClass('bg-blue-lt').addClass('bg-red-lt');
        } else if (text === 'Medium' || text === 'Broadcast') {
            $(this).removeClass('bg-blue-lt').addClass('bg-orange-lt');
        } else if (text === 'business') {
            $(this).removeClass('bg-blue-lt').addClass('bg-cyan-lt');
        } else if (text === 'Low' || text === 'isp' || text === 'mobile' || text === 'Native') {
            $(this).removeClass('bg-blue-lt').addClass('bg-green-lt');
        } else if (text === 'host') {
            $(this).removeClass('bg-blue-lt').addClass('bg-yellow-lt');
        } else if (text === 'unknown' || text === '') {
            $(this).removeClass('bg-blue-lt').addClass('bg-secondary-lt');
        }
        // education / government / other keep bg-blue-lt
    });

});
</script>
{include file='user/footer.tpl'}