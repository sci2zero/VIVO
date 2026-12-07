<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#--
    Default individual profile page template of the PTCRIS theme, for the classes without their own
    template (events, grants, equipment, ...). Replaces templates/freemarker/body/individual/individual.ftl.

    Main column: image + name, overview, description, competency question buttons, downloads.
    Sidebar:     date, period, websites, location, geographic focus, scientific domains, indicators.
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
<#assign obo = "http://purl.obolibrary.org/obo/">
<#assign overview       = propertyGroups.pullProperty("${core}overview")!>
<#assign description    = propertyGroups.pullProperty("${core}description")!>
<#assign dates          = pt.pullAll(propertyGroups, "${core}dateTimeValue")>
<#assign period         = propertyGroups.pullProperty("${core}dateTimeInterval", "${core}DateTimeInterval")!>
<#assign webpage        = propertyGroups.pullProperty("${obo}ARG_2000028", "http://www.w3.org/2006/vcard/ns#URL")!>
<#assign location       = propertyGroups.pullProperty("${obo}RO_0001025")!>
<#assign geoFocus       = propertyGroups.pullProperty("${core}geographicFocus")!>
<#assign subjectAreas   = propertyGroups.pullProperty("${core}hasSubjectArea")!>
<#assign researchAreas  = propertyGroups.pullProperty("${core}hasResearchArea")!>

<#-- Competency questions: searches on the research topics of the individual -->
<#assign concepts = pt.objectUris(subjectAreas) + pt.objectUris(researchAreas)>
<#assign cqButtons = []>
<#assign indicatorLinks = []>
<#if concepts?has_content>
    <#assign concept = "concepts:" + concepts[0]>
    <#assign cqButtons = [
        { "label": i18n().ptcris_cq_people_research,  "url": pt.searchUrl([pt.catPeople, concept]) },
        { "label": i18n().ptcris_cq_people_activities, "url": pt.searchUrl([pt.typeActivity, concept]) },
        { "label": i18n().ptcris_cq_projects_domain,  "url": pt.searchUrl([pt.catActivities, pt.typeProject, concept], "group_domain") },
        { "label": i18n().ptcris_cq_related_outputs,  "url": pt.searchUrl([pt.catPubs, concept], "group_year") }
    ]>
    <#assign indicatorLinks = [
        { "label": i18n().ptcris_ind_researchers_domain, "url": pt.searchUrl([pt.catPeople, concept]) },
        { "label": i18n().ptcris_ind_projects_domain,    "url": pt.searchUrl([pt.catActivities, pt.typeProject, concept], "group_year") }
    ]>
</#if>

<#include "individual-adminPanel.ftl">

<#-- sidebar first, so the main column can take the full width when it is empty -->
<#assign sideHtml>
    <@pt.sideCard label=i18n().ptcris_date properties=pt.shownVariants(dates, editable) editable=editable />
    <@pt.sideCard label=i18n().ptcris_period properties=[period] editable=editable />
    <@pt.sideCard label=i18n().websites properties=[webpage] editable=editable />
    <@pt.sideCard label=i18n().ptcris_location properties=[location] editable=editable />
    <@pt.sideCard label=i18n().ptcris_geographic_focus properties=[geoFocus] editable=editable />
    <@pt.sideCard label=i18n().ptcris_scientific_domains properties=[subjectAreas, researchAreas] editable=editable />
    <@pt.indicators indicatorLinks />
</#assign>

<div class="pt-profile<#if !sideHtml?trim?has_content> pt-no-side</#if>">
<div class="pt-main">

    <#assign introImage>
        <@p.image individual=individual
                  propertyGroups=propertyGroups
                  namespaces=namespaces
                  editable=editable
                  showPlaceholder="with_add_link" />
    </#assign>
    <#include "individual-ptcris-intro.ftl">

    <@pt.textCard i18n().ptcris_overview overview editable "pt-overview" />
    <@pt.textCard i18n().ptcris_description description editable "pt-description" />

    <@pt.competencyButtons cqButtons />
    <@pt.downloads individual />
</div>

<#if sideHtml?trim?has_content>
    <aside class="pt-side" role="complementary">
${sideHtml}
    </aside>
</#if>
</div>

<#include "individual-ptcris-footer.ftl">
