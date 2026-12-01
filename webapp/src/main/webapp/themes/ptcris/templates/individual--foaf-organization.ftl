<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#--
    Individual profile page template for foaf:Organization individuals (PTCRIS theme).
    Replaces templates/freemarker/body/individual/individual--foaf-organization.ftl.

    Main column: logo + name, overview, people (positions), sub-organizations,
                 competency question buttons, downloads.
    Sidebar:     part of, websites, address, contact, scientific domains, affiliated research areas,
                 visualizations / reports, indicators.
    "researchAreaResults" comes from rdf/display/everytime/vivoOrganizationDataGetters.n3.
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
<#assign vcard = "http://www.w3.org/2006/vcard/ns#">
<#assign overview       = propertyGroups.pullProperty("${core}overview")!>
<#assign people         = propertyGroups.pullProperty("${core}relatedBy", "${core}Position")!>
<#assign subOrgs        = propertyGroups.pullProperty("${obo}BFO_0000051", "http://xmlns.com/foaf/0.1/Organization")!>
<#assign parentOrgs     = propertyGroups.pullProperty("${obo}BFO_0000050", "http://xmlns.com/foaf/0.1/Organization")!>
<#assign webpage        = propertyGroups.pullProperty("${obo}ARG_2000028", "${vcard}URL")!>
<#assign address        = propertyGroups.pullProperty("${obo}ARG_2000028", "${vcard}Address")!>
<#assign phone          = propertyGroups.pullProperty("${obo}ARG_2000028", "${vcard}Telephone")!>
<#assign email          = propertyGroups.pullProperty("${obo}ARG_2000028", "${vcard}Email")!>
<#assign location       = propertyGroups.pullProperty("${obo}RO_0001025")!>
<#assign subjectAreas   = propertyGroups.pullProperty("${core}hasSubjectArea")!>
<#assign researchAreas  = propertyGroups.pullProperty("${core}hasResearchArea")!>

<#-- research areas of the people with a position in the organization -->
<#assign detailsPage = individual.mostSpecificTypes?seq_contains("Academic Department")?then("deptResearchAreas", "affiliatedResearchAreas")>
<#assign memberAreas = []>
<#list researchAreaResults![] as row>
    <#assign memberAreas = memberAreas + [{ "label": row.raLabel, "url": "${urls.base}/${detailsPage}?orgURI=${individual.uri?url}&raURI=${row.ra?url}" }]>
</#list>

<#-- Competency questions: searches on the research topics of the organization, else of its people -->
<#assign concepts = pt.objectUris(subjectAreas) + pt.objectUris(researchAreas)>
<#if !concepts?has_content>
    <#list researchAreaResults![] as row>
        <#assign concepts = concepts + [row.ra]>
    </#list>
</#if>
<#assign cqButtons = []>
<#assign indicatorLinks = []>
<#if concepts?has_content>
    <#assign concept = "concepts:" + concepts[0]>
    <#assign cqButtons = [
        { "label": i18n().ptcris_cq_people_research,  "url": pt.searchUrl([pt.catPeople, concept]) },
        { "label": i18n().ptcris_cq_people_review,    "url": pt.searchUrl([pt.catPeople, concept], "group_org") },
        { "label": i18n().ptcris_cq_projects_domain,  "url": pt.searchUrl([pt.catActivities, pt.typeProject, concept], "group_domain") },
        { "label": i18n().ptcris_cq_related_outputs,  "url": pt.searchUrl([pt.catPubs, concept], "group_year") }
    ]>
    <#assign indicatorLinks = [
        { "label": i18n().ptcris_ind_researchers_domain, "url": pt.searchUrl([pt.catPeople, concept]) },
        { "label": i18n().ptcris_ind_outputs_per_org,    "url": pt.searchUrl([pt.catPubs, concept], "group_org") }
    ]>
</#if>

<#include "individual-adminPanel.ftl">

<#-- sidebar first, so the main column can take the full width when it is empty -->
<#assign sideHtml>
    <@pt.sideCard label=i18n().ptcris_part_of properties=[parentOrgs] editable=editable />
    <@pt.sideCard label=i18n().websites properties=[webpage] editable=editable />
    <@pt.sideCard label=i18n().ptcris_address properties=[address, location] editable=editable />
    <@pt.sideCard label=i18n().contact_info properties=[email, phone] editable=editable />
    <@pt.sideCard label=i18n().ptcris_scientific_domains properties=[subjectAreas, researchAreas] editable=editable />
    <@pt.sideLinks label=i18n().affiliated_research_areas items=memberAreas />
    <#if individual.mostSpecificTypes?seq_contains("Academic Department") && getGrantResults?has_content>
        <section class="pt-side-card pt-indicators">
            <h3>${i18n().ptcris_funding}</h3>
            <p><a href="${urls.base}/deptGrants?individualURI=${individual.uri?url}">${i18n().view_all_active_grants}</a></p>
        </section>
    </#if>
    <#if temporalVisualizationEnabled || mapOfScienceVisualizationEnabled
      || isReportAuth("http://vitro.mannlib.cornell.edu/ns/vitro/ApplicationSetup#OrganizationMetricsReport")
      || isReportAuth("http://vitro.mannlib.cornell.edu/ns/vitro/ApplicationSetup#OrganizationTrendsReport")>
        <section class="pt-side-card pt-visualizations">
            <#if temporalVisualizationEnabled>
                <#include "individual-visualizationTemporalGraph.ftl">
            </#if>
            <#if mapOfScienceVisualizationEnabled>
                <#include "individual-visualizationMapOfScience.ftl">
            </#if>
            <#if isReportAuth("http://vitro.mannlib.cornell.edu/ns/vitro/ApplicationSetup#OrganizationMetricsReport")>
                <#include "individual-organizationMetricsReport.ftl">
            </#if>
            <#if isReportAuth("http://vitro.mannlib.cornell.edu/ns/vitro/ApplicationSetup#OrganizationTrendsReport")>
                <#include "individual-organizationTrendsReport.ftl">
            </#if>
        </section>
    </#if>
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
    <#assign introClass = "pt-logo">
    <#include "individual-ptcris-intro.ftl">

    <@pt.textCard i18n().ptcris_overview overview editable "pt-overview" />

    <@pt.mainCard i18n().ptcris_people people editable "pt-people" />

    <@pt.mainCard i18n().ptcris_sub_organizations subOrgs editable "pt-sub-organizations" />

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
