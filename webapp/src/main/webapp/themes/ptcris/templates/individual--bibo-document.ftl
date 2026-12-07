<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#--
    Individual profile page template for research outputs (bibo:Document and subclasses, PTCRIS theme).
    Mapped to the class in rdf/tbox/everytime/ptcrisDisplayViews.n3.

    Main column: title, description, competency question buttons, abstract, keywords, authors, downloads.
    Sidebar:     issue date, publisher, published in, DOI, volume / issue, indicators, altmetrics.
    The properties that are not shown here are listed in the property group tabs below.
-->

<#include "individual-setup.ftl">
<#import "lib-vivo-properties.ftl" as vp>
<#import "individual-ptcris-lib.ftl" as pt>
<#if !labelCount??>
    <#assign labelCount = 0 >
</#if>
<#if !localesCount??>
    <#assign localesCount = 1>
</#if>
<#if !languageCount??>
    <#assign languageCount = 1>
</#if>

<#-- before the DOI is pulled: the badges look it up in the property groups -->
<#assign metricBadges>
    <#include "individual-altmetric.ftl">
    <#include "individual-plum.ftl">
</#assign>

<#-- Properties shown on this page (pulled, so they are not repeated in the tabs) -->
<#assign bibo = "http://purl.org/ontology/bibo/">
<#assign description    = propertyGroups.pullProperty("${core}description")!>
<#assign abstract       = propertyGroups.pullProperty("${bibo}abstract")!>
<#assign keywords       = propertyGroups.pullProperty("${core}freetextKeyword")!>
<#assign subjectAreas   = propertyGroups.pullProperty("${core}hasSubjectArea")!>
<#assign authors        = propertyGroups.pullProperty("${core}relatedBy", "${core}Authorship")!>
<#assign issueDates     = pt.pullAll(propertyGroups, "${core}dateTimeValue")>
<#assign publisher      = propertyGroups.pullProperty("${core}publisher")!>
<#assign venue          = propertyGroups.pullProperty("${core}hasPublicationVenue")!>
<#assign doi            = propertyGroups.pullProperty("${bibo}doi")!>
<#assign volume         = propertyGroups.pullProperty("${bibo}volume")!>
<#assign issue          = propertyGroups.pullProperty("${bibo}issue")!>

<#-- Competency questions: searches on the subject areas (skos:Concept), else on the first keyword -->
<#assign concepts = pt.objectUris(subjectAreas)>
<#assign cqButtons = []>
<#assign indicatorLinks = []>
<#if concepts?has_content>
    <#assign concept = "concepts:" + concepts[0]>
    <#assign cqButtons = [
        { "label": i18n().ptcris_cq_people_topic,      "url": pt.searchUrl([pt.catPeople, concept]) },
        { "label": i18n().ptcris_cq_related_projects,  "url": pt.searchUrl([pt.catActivities, pt.typeProject, concept]) },
        { "label": i18n().ptcris_cq_related_outputs,   "url": pt.searchUrl([pt.catPubs, concept], "group_year") }
    ]>
    <#assign indicatorLinks = [
        { "label": i18n().ptcris_ind_outputs_total,   "url": pt.searchUrl([pt.catPubs, concept]) },
        { "label": i18n().ptcris_ind_outputs_per_org, "url": pt.searchUrl([pt.catPubs, concept], "group_org") }
    ]>
<#elseif keywords?has_content && keywords.statements?has_content>
    <#assign term = keywords.statements[0].value>
    <#assign cqButtons = [
        { "label": i18n().ptcris_cq_people_topic,      "url": pt.searchUrl([pt.catPeople], "", term) },
        { "label": i18n().ptcris_cq_related_projects,  "url": pt.searchUrl([pt.catActivities, pt.typeProject], "", term) },
        { "label": i18n().ptcris_cq_related_outputs,   "url": pt.searchUrl([pt.catPubs], "group_year", term) }
    ]>
</#if>

<#include "individual-adminPanel.ftl">

<#-- sidebar first, so the main column can take the full width when it is empty -->
<#assign sideHtml>
    <@pt.sideCard label=i18n().ptcris_issue_date properties=pt.shownVariants(issueDates, editable) editable=editable />
    <@pt.sideCard label=i18n().ptcris_publisher properties=[publisher] editable=editable />
    <@pt.sideCard label=i18n().ptcris_published_in properties=[venue, volume, issue] editable=editable />
    <@pt.sideCard label="DOI" properties=[doi] editable=editable />
    <@pt.indicators indicatorLinks />
    <#if metricBadges?trim?has_content>
        <section class="pt-side-card pt-metrics">${metricBadges}</section>
    </#if>
</#assign>

<div class="pt-profile<#if !sideHtml?trim?has_content> pt-no-side</#if>">
<div class="pt-main">

    <#assign introExtra>
        <#if description?has_content && (editable || description.statements?has_content)>
            <div class="pt-description">
                <@p.addLinkWithLabel description editable />
                <@p.dataPropertyList description editable />
            </div>
        </#if>
    </#assign>
    <#include "individual-ptcris-intro.ftl">

    <@pt.competencyButtons cqButtons />

    <#if abstract?has_content && (editable || abstract.statements?has_content)>
        <section class="pt-card pt-abstract" role="region">
            <h2>${i18n().ptcris_abstract} <@p.addLink abstract editable /></h2>
            <@p.dataPropertyList abstract editable />
        </section>
    </#if>

    <#if pt.hasValues([keywords, subjectAreas], editable)>
        <section class="pt-card pt-keywords" role="region">
            <#if keywords?has_content && (editable || keywords.statements?has_content)>
                <div>
                    <h2>${i18n().ptcris_keywords} <@p.addLink keywords editable /></h2>
                    <ul class="pt-list" role="list"><@pt.values keywords editable /></ul>
                </div>
            </#if>
            <#if subjectAreas?has_content && (editable || pt.statementsOf(subjectAreas)?has_content)>
                <div>
                    <h2>${i18n().ptcris_related_keywords} <@p.addLink subjectAreas editable /></h2>
                    <ul class="pt-list" role="list"><@pt.values subjectAreas editable /></ul>
                </div>
            </#if>
        </section>
    </#if>

    <@pt.mainCard i18n().ptcris_authors authors editable "pt-authors" />

    <@pt.downloads individual />
</div>

<#if sideHtml?trim?has_content>
    <aside class="pt-side" role="complementary">
${sideHtml}
    </aside>
</#if>
</div>

<#include "individual-ptcris-footer.ftl">

${scripts.add('<script async type="text/javascript" src="https://d1bxh8uas1mnw7.cloudfront.net/assets/embed.js"></script>',
              '<script async type="text/javascript" src="//cdn.plu.mx/widget-popup.js"></script>')}
