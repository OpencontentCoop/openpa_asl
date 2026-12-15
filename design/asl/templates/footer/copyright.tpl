{def $sdc_href = 'https://catalogo-software.developers.italia.it/software/dc4a6716-cd9a-4c0f-a011-6782c2c27209'}
{def $site_href = 'https://catalogo-software.developers.italia.it/software/79f9de10-b0ce-44c1-80c0-9bc6a55d49f6'}
{def $product_link = concat('https://link.opencitylabs.it/footer-credits?utm_source=', openpa_instance_identifier(), '&utm_medium=footer')}
{def $partner = current_partner()}

<div class="container text-secondary x-small mt-1 mb-1">
    <div class="row">
        <div class="col-12 text-end">
        {if openpaini('CreditsSettings', 'UseDearOldCreditsTemplate', 'disabled')|eq('enabled')}
            &copy; {currentdate()|datetime( 'custom', '%Y' )} {ezini('SiteSettings','SiteName')}
            {if openpaini('CreditsSettings', 'ShowCredits', 'enabled')|eq('enabled')}
                powered by
                <a class=""
                   href="{openpaini('CreditsSettings', 'Url', 'http://www.opencontent.it/openpa')}" title="{openpaini('CreditsSettings', 'Title', 'OpenPA - Strumenti di comunicazione per la pubblica amministrazione')}">
                    {openpaini('CreditsSettings', 'Name', 'OpenCity')}
                </a>
                {if openpaini('CreditsSettings', 'CodeVersion', false())}<a class="" href="{openpaini('CreditsSettings', 'CodeUrl', false())}">{openpaini('CreditsSettings', 'CodeVersion', false())}</a>{/if}
            {/if}
            &#8212; concept & design by {display_icon('it-designers-italia', 'svg', 'icon icon-xs icon-primary')} <a class="" href="https://designers.italia.it/kit/comuni/"> Designers Italia</a>
        {else}
            <a href="{$site_href|wash()}" title="Opencity Italia - Sito web comunale">Sito web</a>
            {if has_bridge_connection()}
                e <a href="{$sdc_href|wash()}" title="OpenCity Italia - La Stanza del Cittadino">servizi digitali</a>
            {/if}
            <a href="{$product_link|wash()}" title="OpenCity Italia - Servizi pubblici digitali per la tua città">OpenCity Italia</a>
            {if $partner}
                distributed by
                <a href="{$partner.url|wash()}" title="{$partner.name|wash()}">{$partner.name|wash()}</a>
            {/if}
            {if openpaini('CreditsSettings', 'CodeVersion', false())}
            <svg id="product-version"
                 data-bs-toggle="tooltip"
                 data-bs-html="false"
                 class="icon icon-xs"
                 aria-label="{openpaini('CreditsSettings', 'CodeVersion', false())}"
                 title="{openpaini('CreditsSettings', 'CodeVersion', false())}">
                <use href="{'images/svg/sprites.svg'|ezdesign('no')}#it-info-circle"></use>
            </svg>
            {/if}
        {/if}
            &middot; <a data-login-bottom-button href="{"/user/login"|ezurl(no)}" class="">{'Site editors access'|i18n('bootstrapitalia')}</a>
            {literal}
                <script>
                    $(document).ready(function(){
                      if ($('#product-version').length > 0) {
                        new bootstrap.Tooltip(document.getElementById('product-version'));
                      }

                      var trimmedPrefix = UriPrefix.replace(/~+$/g,"");
                        if(trimmedPrefix === '/') trimmedPrefix = '';
                        var login = $('[data-login-bottom-button]');
                        if(CurrentUserIsLoggedIn) {
                            login.attr('href', trimmedPrefix+'/user/logout');
                            login.html('{/literal}{'Logout'|i18n('bootstrapitalia')}{literal}');
                        }else{
                            login.attr('href', trimmedPrefix+'/accesso_redazione');
                            login.html('{/literal}{'Site editors access'|i18n('bootstrapitalia')}{literal}');
                        }
                    });
                </script>
            {/literal}
        </div>
    </div>
</div>
