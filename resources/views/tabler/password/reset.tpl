{include file='header.tpl'}

<body class="border-top-wide border-primary d-flex flex-column">
<div class="page page-center">
    <div class="container-tight my-auto py-4">
        <div class="text-center mb-4">
            <a href="/" class="next-auth-brand">
                <img src="/images/uim-logo-round_96x96.png" height="52" width="52" alt="{$config['appName']|escape}" class="rounded-3 shadow-sm">
                <span class="next-auth-brand-name">{$config['appName']|escape}</span>
            </a>
        </div>
        <div class="card card-md">
            <div class="card-body">
                <h2 class="h2 text-center mb-2">{trans key='auth.forgot_password_title'}</h2>
                <p class="text-secondary text-center small mb-4">
                    {trans key='auth.reset_password_desc'}
                </p>
                <div class="mb-3">
                    <label class="form-label" for="email">{trans key='auth.registered_email'}</label>
                    <div class="input-icon">
                        <span class="input-icon-addon">
                            <i class="ti ti-mail icon"></i>
                        </span>
                        <input id="email" type="email" class="form-control">
                    </div>
                </div>
                <div class="mb-3">
                    <div class="input-group mb-3">
                    {if $public_setting['enable_reset_password_captcha']}
                        {include file='captcha/div.tpl'}
                    {/if}
                    </div>
                </div>
                <div class="form-footer">
                    <button id="send" class="btn btn-primary w-100"
                        hx-post="/password/reset" hx-swap="none" hx-vals='js:{
                            {if $public_setting['enable_reset_password_captcha']}
                                {include file='captcha/ajax.tpl'}
                            {/if}
                            email: document.getElementById("email").value,
                         }'>
                        <i class="ti ti-brand-telegram icon me-1"></i>
                        {trans key='auth.btn_send_reset_email'}
                    </button>
                </div>
                <p class="text-secondary small text-center mt-3 mb-0">
                    {trans key='auth.reset_email_tip'}
                </p>
            </div>
        </div>
        <div class="text-center text-secondary mt-3">
            {trans key='auth.already_have_account'} <a href="/auth/login" tabindex="-1">{trans key='auth.click_to_login'}</a>
        </div>
    </div>
</div>

{if $public_setting['enable_reset_password_captcha']}
    {include file='captcha/js.tpl'}
{/if}
{include file='footer.tpl'}
