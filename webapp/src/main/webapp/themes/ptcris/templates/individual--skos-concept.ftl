<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#--
    Individual profile page template for research topics / scientific domains (skos:Concept, PTCRIS theme).
    Replaces templates/freemarker/body/individual/individual--skos-concept.ftl.

    Main column: name, description, people with this research area, competency question buttons, downloads.
    Sidebar:     broader / narrower / related concepts, affiliated departments, vocabulary, indicators.
    "departmentsResults" and "vocabularyService" come from rdf/display/everytime/vivoConceptDataGetters.n3.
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

<#-- Properties shown on this page (pulled, so they are not repeated in the tabs) -->
<#assign skos = "http://www.w3.org/2004/02/skos/core#">
<#assign description    = propertyGroups.pullProperty("${core}description")!>
<#assign researchers    = propertyGroups.pullProperty("${core}researchAreaOf")!>
<#assign broader        = propertyGroups.pullProperty("${skos}broader")!>
<#assign narrower       = propertyGroups.pullProperty("${skos}narrower")!>
<#assign related        = propertyGroups.pullProperty("${skos}related")!>

<#-- departments of the people with this research area -->
<#assign departments = []>
<#list departmentsResults![] as row>
    <#assign departments = departments + [{ "label": row.deptLabel, "url": "${urls.base}/affiliatedDepartments?orgURI=${row.dept?url}&raURI=${individual.uri?url}" }]>
</#list>

<#-- Competency questions: searches on this concept -->
<#assign concept = "concepts:" + individual.uri>
<#assign cqButtons = [
    { "label": i18n().ptcris_cq_people_research,  "url": pt.searchUrl([pt.catPeople, concept]) },
    { "label": i18n().ptcris_cq_people_review,    "url": pt.searchUrl([pt.catPeople, concept], "group_org") },
    { "label": i18n().ptcris_cq_projects_domain,  "url": pt.searchUrl([pt.catActivities, pt.typeProject, concept], "group_domain") },
    { "label": i18n().ptcris_cq_related_outputs,  "url": pt.searchUrl([pt.catPubs, concept], "group_year") }
]>
<#assign indicatorLinks = [
    { "label": i18n().ptcris_ind_researchers_domain, "url": pt.searchUrl([pt.catPeople, concept]) },
    { "label": i18n().ptcris_ind_projects_domain,    "url": pt.searchUrl([pt.catActivities, pt.typeProject, concept], "group_year") },
    { "label": i18n().ptcris_ind_activities_domain,  "url": pt.searchUrl([pt.typeActivity, concept], "group_year") },
    { "label": i18n().ptcris_ind_outputs_per_org,    "url": pt.searchUrl([pt.catPubs, concept], "group_org") }
]>

<#include "individual-adminPanel.ftl">

<#-- sidebar first, so the main column can take the full width when it is empty -->
<#assign sideHtml>
    <@pt.sideCard label=i18n().ptcris_broader properties=[broader] editable=editable />
    <@pt.sideCard label=i18n().ptcris_narrower properties=[narrower] editable=editable />
    <@pt.sideCard label=i18n().ptcris_related_concepts properties=[related] editable=editable />
    <@pt.sideLinks label=i18n().affiliated_departments items=departments />
    <#assign vocabularyHtml><#include "individual-vocabularyService.ftl"></#assign>
    <#if vocabularyHtml?trim?has_content>
        <section class="pt-side-card pt-vocabulary">${vocabularyHtml}</section>
    </#if>
    <@pt.indicators indicatorLinks />
</#assign>

<div class="pt-profile">
<div class="pt-main">

    <#include "individual-ptcris-intro.ftl">

    <@pt.textCard i18n().ptcris_description description editable "pt-description" />

    <@pt.mainCard i18n().ptcris_researchers researchers editable "pt-researchers" />

    <@pt.competencyButtons cqButtons />
    <@pt.downloads individual />
</div>

    <aside class="pt-side" role="complementary">
${sideHtml}
    </aside>
</div>

<#include "individual-ptcris-footer.ftl">
