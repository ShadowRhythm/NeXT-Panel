{include file='header.tpl'}

<script src="https://unpkg.com/@simplewebauthn/browser/dist/bundle/index.umd.min.js"></script>

<body class="border-top-wide border-primary d-flex flex-column">
<div class="page page-center">
    <div class="container-tight my-auto py-4">
        <div class="text-center mb-4">
            <a href="/" class="next-auth-brand">
                <img src="{$config['logo']|default:'/images/uim-logo-round_96x96.png'|escape}" height="52" width="52" alt="{$config['appName']|escape}" class="rounded-3 shadow-sm">
                <span class="next-auth-brand-name">{$config['appName']|escape}</span>
            </a>
        </div>
        <div class="card card-md">
            <div class="card-body">
                <h2 class="h2 text-center mb-4">{trans key='auth.login_title'}</h2>
                {if ! empty($oauth_error)}
                    <div class="alert alert-danger" role="alert">
                        {$oauth_error|escape}
                    </div>
                {/if}
                <div class="mb-3">
                    <label class="form-label" for="email">{trans key='auth.email'}</label>
                    <input id="email" type="email" class="form-control">
                </div>
                <div class="mb-2">
                    <label class="form-label" for="password">
                        {trans key='auth.password'}
                        <span class="form-label-description">
                            <a href="/password/reset">{trans key='auth.forgot_password'}</a>
                        </span>
                    </label>
                    <div class="input-group input-group-flat">
                        <input id="password" type="password" class="form-control" autocomplete="off">
                    </div>
                    <div class="form-text text-secondary mt-1">{trans key='auth.login_upgrade_notice'}</div>
                </div>
                <div class="mb-2">
                    <label class="form-check">
                        <input id="remember_me" type="checkbox" class="form-check-input"/>
                        <span class="form-check-label">{trans key='auth.remember_me'}</span>
                    </label>
                </div>
                <div class="mb-3">
                    <div class="input-group mb-3">
                    {if $public_setting['enable_login_captcha']}
                        {include file='captcha/div.tpl'}
                    {/if}
                    </div>
                </div>
                <div class="form-footer">
                    <button class="btn btn-primary w-100 mb-2"
                            hx-post="/auth/login" hx-swap="none" hx-vals='js:{
                                {if $public_setting['enable_login_captcha']}
                                    {include file='captcha/ajax.tpl'}
                                {/if}
                                email: document.getElementById("email").value,
                                password: document.getElementById("password").value,
                                remember_me: document.getElementById("remember_me").checked,
                             }'>
                        {trans key='auth.btn_login'}
                    </button>
                    <button class="btn btn-outline-secondary w-100" id="webauthnLogin">
                        <i class="ti ti-key icon me-1"></i>
                        {trans key='auth.btn_webauthn_login'}
                    </button>
                </div>
                {if ! empty($public_setting['enable_google_oauth']) || ! empty($public_setting['enable_github_oauth'])}
                    <div class="hr-text">{trans key='auth.or_continue_with'}</div>
                    <div class="row g-2">
                        {if ! empty($public_setting['enable_google_oauth'])}
                            <div class="col">
                                <a href="/oauth/google" class="btn btn-red w-100">
                                    <i class="ti ti-brand-google icon me-1"></i>
                                    Google
                                </a>
                            </div>
                        {/if}
                        {if ! empty($public_setting['enable_github_oauth'])}
                            <div class="col">
                                <a href="/oauth/github" class="btn btn-dark w-100">
                                    <i class="ti ti-brand-github icon me-1"></i>
                                    GitHub
                                </a>
                            </div>
                        {/if}
                    </div>
                {/if}
            </div>
        </div>
        <div class="text-center text-secondary mt-3">
            {trans key='auth.no_account'} <a href="/auth/register" tabindex="-1">{trans key='auth.click_to_register'}</a>
        </div>
    </div>
</div>

{if $public_setting['enable_login_captcha']}
    {include file='captcha/js.tpl'}
{/if}

{include file='footer.tpl'}

{literal}
    <script>
        const { startAuthentication } = SimpleWebAuthnBrowser;
        document.getElementById('webauthnLogin').addEventListener('click', async () => {
            const resp = await fetch('/auth/webauthn');
            const options = await resp.json();
            let asseResp;
            try {
                asseResp = await startAuthentication({ optionsJSON: options });
            } catch (error) {
                document.getElementById("fail-message").innerHTML = error;
                throw error;
            }
            const verificationResp = await fetch('/auth/webauthn', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify(asseResp),
            });
            const verificationJSON = await verificationResp.json();
            if (verificationJSON.ret === 1) {
                document.getElementById("success-message").innerHTML = verificationJSON.msg;
                if (typeof successDialog !== 'undefined' && successDialog) successDialog.show();
                window.location.href = verificationJSON.redir;
            } else {
                document.getElementById("fail-message").innerHTML = verificationJSON.msg;
                if (typeof failDialog !== 'undefined' && failDialog) failDialog.show();
            }
        });
    </script>
{/literal}