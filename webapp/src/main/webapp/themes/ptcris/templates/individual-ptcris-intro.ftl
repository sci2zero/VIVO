<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#--
    Intro card of the PTCRIS profile pages (all but foaf:Person):
    title, delete link (editors), most specific types. Optional "introImage" (markup of @p.image)
    is shown left of the title when it has an image or an add link, optional "introExtra" (markup)
    is printed under the title, optional "introClass" is added to the classes of the card.
    Included by the page templates after individual-setup.ftl.
-->
<#import "lib-microformats.ftl" as mf>

<section id="individual-intro" class="vcard pt-card pt-intro ${introClass!}" role="region" <@mf.sectionSchema individual/>>
    <#if (introImage!"")?trim?has_content>
        <section id="share-contact" role="region">
            <div id="photo-wrapper">${introImage}</div>
        </section>
    </#if>
    <section id="individual-info" role="region">
        <header>
            <#if relatedSubject??>
                <h2>${relatedSubject.relatingPredicateDomainPublic} for ${relatedSubject.name}</h2>
                <p><a href="${relatedSubject.url}" title="${i18n().return_to(relatedSubject.name)}">&larr; ${i18n().return_to(relatedSubject.name)}</a></p>
            <#else>
                <h1 class="fn" itemprop="name">
                    <@p.label individual editable labelCount localesCount languageCount/>
                    <#if editable>
                        <@p.deleteIndividualLink individual />
                    </#if>
                    <span id="iconControlsVitro"><img id="uriIcon" title="${individual.uri}" class="middle" src="${urls.images}/individual/uriIcon.gif" alt="uri icon"/></span>
                </h1>
                <@p.mostSpecificTypes individual />
            </#if>
        </header>
        ${introExtra!}
    </section>
</section>
