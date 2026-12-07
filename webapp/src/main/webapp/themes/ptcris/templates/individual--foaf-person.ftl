<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#--
    Individual profile page template for foaf:Person individuals (PTCRIS theme).

    Main column: photo + name, affiliations + short bio, publications,
                 competency question buttons, downloads.
    Sidebar:     author identifiers, degrees, education, scientific domains, indicators.
    The properties that are not shown here are listed in the property group tabs below.
-->

<#include "individual-setup.ftl">
<#import "lib-vivo-properties.ftl" as vp>
<#import "individual-ptcris-lib.ftl" as pt>
<#--Number of labels present-->
<#if !labelCount??>
    <#assign labelCount = 0 >
</#if>
<#--Number of available locales-->
<#if !localesCount??>
    <#assign localesCount = 1>
</#if>
<#--Number of distinct languages represented, with no language tag counting as a language, across labels-->
<#if !languageCount??>
    <#assign languageCount = 1>
</#if>

<#--add the VIVO-ORCID interface -->
<#include "individual-orcidInterface.ftl">

<#-- Co-author / co-investigator (grants) / co-participant (project teams) network links. Authorship is
     checked before the properties are pulled below, because pulling removes it from propertyGroups.
     Grant and project participation come from the coInvestigation / coParticipation data getters
     (display/everytime/ptcrisProfileDataGetters.n3). -->
<#assign isAuthor = p.hasVisualizationStatements(propertyGroups, "${core}relatedBy", "${core}Authorship")>
<#assign isInvestigator = coInvestigation?has_content>
<#assign isCoParticipant = coParticipation?has_content>

<#-- Properties shown on this page (pulled, so they are not repeated in the tabs) -->
<#assign title          = propertyGroups.pullProperty("http://purl.obolibrary.org/obo/ARG_2000028","http://www.w3.org/2006/vcard/ns#Title")!>
<#assign orcid          = propertyGroups.pullProperty("${core}orcidId")!>
<#assign scopusId       = propertyGroups.pullProperty("${core}scopusId")!>
<#assign researcherId   = propertyGroups.pullProperty("${core}researcherId")!>
<#assign degrees        = propertyGroups.pullProperty("${core}relatedBy", "${core}AwardedDegree")!>
<#assign education      = propertyGroups.pullProperty("http://purl.obolibrary.org/obo/RO_0000056", "${core}EducationalProcess")!>
<#assign researchAreas  = propertyGroups.pullProperty("${core}hasResearchArea")!>
<#assign subjectAreas   = propertyGroups.pullProperty("${core}hasSubjectArea")!>
<#assign publications   = propertyGroups.pullProperty("${core}relatedBy", "${core}Authorship")!>
<#if !editable>
    <#-- We don't want to see the first name and last name unless we might edit them. -->
    <#assign skipThis = propertyGroups.pullProperty("http://xmlns.com/foaf/0.1/firstName")!>
    <#assign skipThis = propertyGroups.pullProperty("http://xmlns.com/foaf/0.1/lastName")!>
</#if>

<#-- Competency questions: searches on the research topics (skos:Concept) of the person -->
<#assign concepts = pt.objectUris(researchAreas) + pt.objectUris(subjectAreas)>
<#assign cqButtons = []>
<#assign indicatorLinks = []>
<#if concepts?has_content>
    <#assign concept = "concepts:" + concepts[0]>
    <#assign cqButtons = [
        { "label": i18n().ptcris_cq_people_research,  "url": pt.searchUrl([pt.catPeople, concept]) },
        { "label": i18n().ptcris_cq_people_activities, "url": pt.searchUrl([pt.catActivities, concept]) },
        { "label": i18n().ptcris_cq_people_review,    "url": pt.searchUrl([pt.catPeople, concept], "group_org") },
        { "label": i18n().ptcris_cq_projects_domain,  "url": pt.searchUrl([pt.catActivities, pt.typeProject, concept], "group_domain") }
    ]>
    <#assign indicatorLinks = indicatorLinks + [
        { "label": i18n().ptcris_ind_researchers_domain, "url": pt.searchUrl([pt.catPeople, concept]) }
    ]>
</#if>

<#include "individual-adminPanel.ftl">

<#-- sidebar first, so the main column can take the full width when it is empty -->
<#assign sideHtml>
    <@pt.sideCard label=i18n().ptcris_author_identifier properties=[orcid, scopusId, researcherId] editable=editable />
    <@pt.sideCard label=i18n().ptcris_degrees properties=[degrees] editable=editable />
    <@pt.sideCard label=i18n().ptcris_education properties=[education] editable=editable />
    <@pt.sideCard label=i18n().ptcris_scientific_domains properties=[researchAreas, subjectAreas] editable=editable />
    <@pt.indicators indicatorLinks />
    <#if isAuthor || isInvestigator || isCoParticipant>
        <section class="pt-side-card pt-visualizations">
            <#if isAuthor>
                <h3><img src="${urls.images}/visualization/coauthorship/co_author_icon.png" alt="" /><a href="${individual.coAuthorVisUrl()}" title="${i18n().co_author_network}">${i18n().co_author_network}</a></h3>
            </#if>
            <#if isInvestigator>
                <h3><img src="${urls.images}/visualization/coauthorship/co_investigator_icon.png" alt="" /><a href="${individual.coInvestigatorVisUrl()}" title="${i18n().co_investigator_network}">${i18n().co_investigator_network_capitalized}</a></h3>
            </#if>
            <#if isCoParticipant>
                <h3><img src="${urls.images}/visualization/coauthorship/co_investigator_icon.png" alt="" /><a href="${individual.coParticipantVisUrl()}" title="${i18n().co_participant_network}">${i18n().co_participant_network_capitalized}</a></h3>
            </#if>
        </section>
    </#if>
    <#include "individual-contactInfo.ftl">
</#assign>

<div class="pt-profile<#if !sideHtml?trim?has_content> pt-no-side</#if>">
<div class="pt-main">

    <section id="individual-intro" class="vcard person pt-card pt-intro" role="region">
        <section id="share-contact" role="region">
            <#assign individualImage>
                <@p.image individual=individual
                          propertyGroups=propertyGroups
                          namespaces=namespaces
                          editable=editable
                          showPlaceholder="always" />
            </#assign>
            <div id="photo-wrapper">${individualImage}</div>
        </section>

        <section id="individual-info" role="region">
            <header>
                <#if relatedSubject??>
                    <h2>${relatedSubject.relatingPredicateDomainPublic} ${i18n().indiv_foafperson_for} ${relatedSubject.name}</h2>
                    <p><a href="${relatedSubject.url}" title="${i18n().indiv_foafperson_return}">&larr; ${i18n().indiv_foafperson_return} ${relatedSubject.name}</a></p>
                <#else>
                    <h1 class="foaf-person">
                        <span itemprop="name" class="fn"><@p.label individual editable labelCount localesCount languageCount /></span>
                        <span id="iconControlsLeftSide"><img id="uriIcon" title="${individual.uri}" src="${urls.images}/individual/uriIcon.gif" alt="${i18n().uri_icon}"/></span>
                    </h1>
                    <section id="preferredTitle">
                        <#--  Display preferredTitle if it exists; otherwise mostSpecificTypes -->
                        <#if title?has_content>
                            <#if (title.statements?size < 1) >
                                <@p.addLinkWithLabel title editable />
                            <#elseif editable>
                                <h2>${title.name}</h2>
                                <@p.verboseDisplay title />
                            </#if>
                            <#list title.statements as statement>
                                <span itemprop="jobTitle" class="display-title<#if editable>-editable</#if>">${statement.preferredTitle}</span>
                                <@p.editingLinks "${title.localName}" "${title.name}" statement editable title.rangeUri />
                            </#list>
                        </#if>
                        <#if ! (title.statements)?has_content>
                            <@p.mostSpecificTypes individual />
                        </#if>
                    </section>
                </#if>
            </header>
            <#include "individual-webpage.ftl">
        </section>
    </section>

    <#assign positionsHtml><#include "individual-positions.ftl"></#assign>
    <#assign overviewHtml><#include "individual-overview.ftl"></#assign>
    <#if overviewHtml?trim?has_content>
        <section class="pt-card pt-overview" role="region">
            <h2>${i18n().ptcris_overview}</h2>
            <div class="pt-overview-body">
                ${overviewHtml}
                <#if overview?has_content && overview.statements?has_content>
                    <button type="button" class="pt-pill pt-copy" data-copy=".pt-overview-body .overview-value">${i18n().ptcris_copy}</button>
                </#if>
            </div>
        </section>
    </#if>

    <#if positionsHtml?trim?has_content>
        <section class="pt-card pt-affiliations" role="region">
            <h2>${i18n().ptcris_affiliations}</h2>
            <div class="pt-affiliations-positions">
                ${positionsHtml}
            </div>
        </section>
    </#if>

    <@pt.mainCard i18n().ptcris_publications publications editable "pt-publications" />

    <@pt.competencyButtons cqButtons />
    <@pt.downloads individual />
</div>

<#if sideHtml?trim?has_content>
    <aside class="pt-side" role="complementary">
${sideHtml}
    </aside>
</#if>
</div>

<#assign nameForOtherGroup = "${i18n().other}">

<!-- Property group menu or tabs -->
<#include "individual-property-group-tabs.ftl">

<#assign rdfUrl = individual.rdfUrl>

<#if rdfUrl??>
    <script>
        var individualRdfUrl = '${rdfUrl}';
    </script>
</#if>
<script>
    var imagesPath = '${urls.images}';
    var individualUri = '${individual.uri!}';
    var individualPhoto = '${individual.thumbNail!}';
    var exportQrCodeUrl = '${urls.base}/qrcode?uri=${individual.uri!}';
    var baseUrl = '${urls.base}';
    var i18nStrings = {
        displayLess: '${i18n().display_less?js_string}',
        displayMoreEllipsis: '${i18n().display_more_ellipsis?js_string}',
        showMoreContent: '${i18n().show_more_content?js_string}',
        verboseTurnOff: '${i18n().verbose_turn_off?js_string}',
        exportQrCodes: '${i18n().export_qr_codes?js_string}',
        researchAreaTooltipOne: '${i18n().research_area_tooltip_one?js_string}',
        researchAreaTooltipTwo: '${i18n().research_area_tooltip_two?js_string}'
    };
    var i18nStringsUriRdf = {
        shareProfileUri: '${i18n().share_profile_uri?js_string}',
        viewRDFProfile: '${i18n().view_profile_in_rdf?js_string}',
        closeString: '${i18n().close?js_string}'
    };
</script>

${stylesheets.add('<link rel="stylesheet" href="${urls.base}/css/individual/individual.css" />',
                  '<link rel="stylesheet" href="${urls.base}/css/individual/individual-vivo.css" />',
                  '<link rel="stylesheet" href="${urls.base}/webjars/jquery-ui-themes/smoothness/jquery-ui.min.css" />')}

${headScripts.add('<script type="text/javascript" src="${urls.base}/js/tiny_mce/tiny_mce.js"></script>',
                  '<script type="text/javascript" src="${urls.base}/js/jquery_plugins/jquery.truncator.js"></script>')}

${scripts.add('<script type="text/javascript" src="${urls.base}/js/individual/individualUtils.js"></script>',
              '<script type="text/javascript" src="${urls.base}/js/individual/individualTooltipBubble.js"></script>',
              '<script type="text/javascript" src="${urls.base}/js/individual/individualUriRdf.js"></script>',
              '<script type="text/javascript" src="${urls.base}/js/individual/moreLessController.js"></script>',
              '<script type="text/javascript" src="${urls.base}/webjars/jquery-ui/jquery-ui.min.js"></script>',
              '<script type="text/javascript" src="${urls.base}/js/imageUpload/imageUploadUtils.js"></script>',
              '<script type="text/javascript" src="${urls.theme}/js/individual-ptcris.js"></script>')}

<script type="text/javascript">
    i18n_confirmDelete = "${i18n().confirm_delete?js_string}";
</script>
