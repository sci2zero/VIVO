<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#--
    Individual profile page template for activities (vivo:Presentation and subclasses, PTCRIS theme).
    Mapped to the class in rdf/tbox/everytime/ptcrisDisplayViews.n3.

    Main column: title, description, other activities of the same people,
                 competency question buttons, downloads.
    Sidebar:     people and the role they performed, date, event, scientific domains, indicators.
    "otherActivities" and "participantConcepts" come from rdf/display/everytime/ptcrisProfileDataGetters.n3.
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
<#assign description    = propertyGroups.pullProperty("${core}description")!>
<#assign participants   = propertyGroups.pullProperty("${obo}BFO_0000055", "${obo}BFO_0000023")!>
<#assign authors        = propertyGroups.pullProperty("${core}relatedBy", "${core}Authorship")!>
<#assign date           = propertyGroups.pullProperty("${core}dateTimeInterval", "${core}DateTimeInterval")!>
<#assign dateValues     = pt.pullAll(propertyGroups, "${core}dateTimeValue")>
<#assign event          = propertyGroups.pullProperty("${obo}BFO_0000050", "http://purl.org/NET/c4dm/event.owl#Event")!>
<#assign presentedAt    = propertyGroups.pullProperty("http://purl.org/ontology/bibo/presentedAt")!>
<#assign subjectAreas   = propertyGroups.pullProperty("${core}hasSubjectArea")!>
<#assign researchAreas  = propertyGroups.pullProperty("${core}hasResearchArea")!>

<#-- Competency questions: searches on the research topics of the activity, else of its people -->
<#assign concepts = pt.objectUris(subjectAreas) + pt.objectUris(researchAreas)>
<#if !concepts?has_content && participantConcepts?has_content>
    <#list participantConcepts as row>
        <#assign concepts = concepts + [row.concept]>
    </#list>
</#if>
<#assign cqButtons = []>
<#assign indicatorLinks = []>
<#if concepts?has_content>
    <#assign concept = "concepts:" + concepts[0]>
    <#assign cqButtons = [
        { "label": i18n().ptcris_cq_people_research,  "url": pt.searchUrl([pt.catPeople, concept]) },
        { "label": i18n().ptcris_cq_people_activities, "url": pt.searchUrl([pt.typeActivity, concept]) },
        { "label": i18n().ptcris_cq_people_review,    "url": pt.searchUrl([pt.catPeople, concept], "group_org") },
        { "label": i18n().ptcris_cq_projects_domain,  "url": pt.searchUrl([pt.catActivities, pt.typeProject, concept], "group_domain") }
    ]>
    <#assign indicatorLinks = [
        { "label": i18n().ptcris_ind_researchers_domain, "url": pt.searchUrl([pt.catPeople, concept]) },
        { "label": i18n().ptcris_ind_activities_domain,  "url": pt.searchUrl([pt.typeActivity, concept], "group_year") }
    ]>
</#if>

<#include "individual-adminPanel.ftl">

<#-- sidebar first, so the main column can take the full width when it is empty -->
<#assign sideHtml>
    <@pt.sideCard label=i18n().ptcris_role_performed properties=[participants, authors] editable=editable />
    <@pt.sideCard label=i18n().ptcris_date properties=[date] + pt.shownVariants(dateValues, editable) editable=editable />
    <@pt.sideCard label=i18n().ptcris_event properties=[event, presentedAt] editable=editable />
    <@pt.sideCard label=i18n().ptcris_scientific_domains properties=[subjectAreas, researchAreas] editable=editable />
    <@pt.indicators indicatorLinks />
</#assign>

<div class="pt-profile<#if !sideHtml?trim?has_content> pt-no-side</#if>">
<div class="pt-main">

    <#include "individual-ptcris-intro.ftl">

    <@pt.textCard i18n().ptcris_description description editable "pt-description" />

    <@pt.relatedCard label=i18n().ptcris_other_activities rows=(otherActivities![]) id="pt-other-activities" />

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
