<div id="epay-gateway" data-invoice-id="{$invoice->id}"
     data-error-msg="{trans key='common.unexpected_error' escape='html'}">
    <h4 class="mb-2">
        EPay
    </h4>
    <div class="row g-2">
        {if $public_setting['epay_alipay']}
        <div class="col-6">
            <button class="btn btn-primary w-100 d-flex align-items-center justify-content-center gap-2" type="button" data-epay-type="alipay">
                <span class="d-inline-flex align-items-center justify-content-center bg-white rounded-1 flex-shrink-0" style="width: 22px; height: 22px; padding: 2px;">
                    <img src="/images/alipay.svg" alt="" aria-hidden="true" style="width: 100%; height: 100%; object-fit: contain;">
                </span>
                <span>{trans key='user.gateway_epay_alipay'}</span>
            </button>
        </div>
        {/if}
        {if $public_setting['epay_wechat']}
        <div class="col-6">
            <button class="btn btn-primary w-100 d-flex align-items-center justify-content-center gap-2" type="button" data-epay-type="wxpay">
                <span class="d-inline-flex align-items-center justify-content-center bg-white rounded-1 flex-shrink-0" style="width: 22px; height: 22px; padding: 2px;">
                    <img src="/images/wechat.svg" alt="" aria-hidden="true" style="width: 100%; height: 100%; object-fit: contain;">
                </span>
                <span>{trans key='user.gateway_epay_wechat'}</span>
            </button>
        </div>
        {/if}
        {if $public_setting['epay_qq']}
        <div class="col-6">
            <button class="btn btn-primary w-100 d-flex align-items-center justify-content-center gap-2" type="button" data-epay-type="qqpay">
                <span class="d-inline-flex align-items-center justify-content-center bg-white rounded-1 flex-shrink-0" style="width: 22px; height: 22px; padding: 2px;">
                    <img src="/images/qq.svg" alt="" aria-hidden="true" style="width: 100%; height: 100%; object-fit: contain;">
                </span>
                <span>{trans key='user.gateway_epay_qq'}</span>
            </button>
        </div>
        {/if}
        {if $public_setting['epay_usdt']}
        <div class="col-6">
            <button class="btn btn-primary w-100 d-flex align-items-center justify-content-center gap-2" type="button" data-epay-type="usdt">
                <span class="d-inline-flex align-items-center justify-content-center bg-white rounded-1 flex-shrink-0" style="width: 22px; height: 22px; padding: 2px;">
                    <img src="/images/tether.svg" alt="" aria-hidden="true" style="width: 100%; height: 100%; object-fit: contain;">
                </span>
                <span>{trans key='user.gateway_epay_usdt'}</span>
            </button>
        </div>
        {/if}
    </div>
    <div class="d-none flex-column align-items-center gap-2 mt-3" data-epay-result>
        <p class="text-secondary small mb-1 text-center">{trans key='user.scan_qrcode'}</p>
        <div id="epay-qrcode" class="bg-white p-2 rounded border d-inline-block" data-epay-qrcode></div>
        <p class="text-secondary small mb-1 text-center">{trans key='user.payment_success_refresh_prompt'}</p>
        <button class="btn btn-outline-secondary btn-sm" type="button" onclick="location.reload()">
            <i class="ti ti-refresh icon me-1"></i>{trans key='common.refresh'}
        </button>
    </div>
    <p class="mt-3 mb-0">{trans key='user.gateway_epay_fee_notice'}</p>
</div>

{literal}
<script>
    (function () {
        const root = document.getElementById('epay-gateway');
        if (!root) {
            return;
        }
        const buttons = root.querySelectorAll('[data-epay-type]');
        const result = root.querySelector('[data-epay-result]');
        const holder = root.querySelector('[data-epay-qrcode]');

        function setButtonsDisabled(disabled) {
            buttons.forEach(function (btn) {
                btn.disabled = disabled;
            });
        }

        window.addEventListener('pageshow', function () {
            setButtonsDisabled(false);
        });

        function showGatewayError(msg) {
            const failEl = document.getElementById('fail-message');
            if (failEl && window.failDialog) {
                failEl.textContent = msg;
                window.failDialog.show();
            } else if (typeof showToast === 'function') {
                showToast(msg, 'danger');
            }
        }

        buttons.forEach(function (btn) {
            btn.addEventListener('click', function () {
                const payType = btn.getAttribute('data-epay-type');
                if (!payType) {
                    return;
                }
                setButtonsDisabled(true);

                fetch('/user/payment/purchase/epay', {
                    method: 'POST',
                    body: new URLSearchParams({
                        invoice_id: root.dataset.invoiceId,
                        type: payType,
                        redir: window.location.href,
                    }),
                })
                    .then(function (resp) {
                        const redirectUrl = resp.headers.get('HX-Redirect');
                        if (redirectUrl) {
                            window.location.href = redirectUrl;
                            return null;
                        }
                        return resp.json();
                    })
                    .then(function (data) {
                        if (!data) {
                            return;
                        }
                        if (data.ret !== 1) {
                            showGatewayError(data.msg || root.dataset.errorMsg);
                            setButtonsDisabled(false);
                            return;
                        }
                        if ((data.type === 'payurl' || data.type === 'urlscheme') && data.url) {
                            window.location.href = data.url;
                            if (data.type === 'urlscheme') {
                                setTimeout(function () {
                                    setButtonsDisabled(false);
                                }, 1500);
                            }
                            return;
                        }
                        if (data.type === 'qrcode' && data.qrcode) {
                            if (typeof QRCode === 'undefined') {
                                showGatewayError(root.dataset.errorMsg);
                                setButtonsDisabled(false);
                                return;
                            }
                            holder.innerHTML = '';
                            new QRCode(holder, {
                                text: data.qrcode,
                                width: 200,
                                height: 200,
                                colorDark: '#000000',
                                colorLight: '#ffffff',
                                correctLevel: QRCode.CorrectLevel.M,
                            });
                            result.classList.remove('d-none');
                            result.classList.add('d-flex');
                            setButtonsDisabled(false);
                            return;
                        }
                        showGatewayError(data.msg || root.dataset.errorMsg);
                        setButtonsDisabled(false);
                    })
                    .catch(function () {
                        showGatewayError(root.dataset.errorMsg);
                        setButtonsDisabled(false);
                    });
            });
        });
    })();
</script>
{/literal}