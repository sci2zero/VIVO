<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#--
    Individual profile page template for projects (vivo:Project and subclasses, PTCRIS theme).
    Mapped to the class in rdf/tbox/everytime/ptcrisDisplayViews.n3.

    Main column: title, description, team (people and their roles), other projects of the team,
                 competency question buttons, downloads.
    Sidebar:     period, funding, scientific domain, research topics, geographic focus, indicators.
    "otherProjects" and "participantConcepts" come from rdf/display/everytime/ptcrisProfileDataGetters.n3,
    the domain / topic / funding properties from rdf/display/everytime/projectFauxPropertiesPortugal.n3.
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
<#assign skos = "http://www.w3.org/2004/02/skos/core#">
<#assign description    = propertyGroups.pullProperty("${core}description")!>
<#assign team           = propertyGroups.pullProperty("${obo}BFO_0000055", "${obo}BFO_0000023")!>
<#assign period         = propertyGroups.pullProperty("${core}dateTimeInterval", "${core}DateTimeInterval")!>
<#assign funding        = propertyGroups.pullProperty("${core}hasFundingVehicle", "${core}Grant")!>
<#assign subjectAreas   = propertyGroups.pullProperty("${core}hasSubjectArea", "${skos}Concept")!>
<#assign researchAreas  = propertyGroups.pullProperty("${core}hasResearchArea", "${skos}Concept")!>
<#assign geoFocus       = propertyGroups.pullProperty("${core}geographicFocus")!>

<#-- Competency questions: searches on the scientific domain / topics of the project, else of its team -->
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
        { "label": i18n().ptcris_ind_projects_domain,    "url": pt.searchUrl([pt.catActivities, pt.typeProject, concept], "group_year") },
        { "label": i18n().ptcris_ind_researchers_domain, "url": pt.searchUrl([pt.catPeople, concept]) }
    ]>
</#if>

<#include "individual-adminPanel.ftl">

<#-- sidebar first, so the main column can take the full width when it is empty -->
<#assign sideHtml>
    <@pt.sideCard label=i18n().ptcris_period properties=[period] editable=editable />
    <@pt.sideCard label=i18n().ptcris_funding properties=[funding] editable=editable />
    <@pt.sideCard label=i18n().ptcris_scientific_domains properties=[subjectAreas] editable=editable />
    <@pt.sideCard label=i18n().ptcris_research_topics properties=[researchAreas] editable=editable />
    <@pt.sideCard label=i18n().ptcris_geographic_focus properties=[geoFocus] editable=editable />
    <@pt.indicators indicatorLinks />
</#assign>

<div class="pt-profile<#if !sideHtml?trim?has_content> pt-no-side</#if>">
<div class="pt-main">

    <#include "individual-ptcris-intro.ftl">

    <@pt.textCard i18n().ptcris_description description editable "pt-description" />

    <@pt.mainCard i18n().ptcris_team team editable "pt-team" />

    <@pt.relatedCard label=i18n().ptcris_other_projects rows=(otherProjects![]) id="pt-other-projects" />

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
