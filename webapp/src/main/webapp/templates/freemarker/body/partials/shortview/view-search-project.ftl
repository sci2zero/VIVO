<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#-- Search result for projects: date block on the left, title / authors / description on the right.
     Data comes from shortview_config.n3 (:projectSearchView). Also prints the hidden group marker.
     The date block has the TeslaRIS cover background (themes/ptcris/js/ptcris-cover.js), seeded by the
     number at the end of the URI (…/teslaris-project-914 -> 914), so a project always gets the same one. -->

<#assign months = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]>

<#-- "2021-03-01T00:00:00" -> "Mar 2021" -->
<#function fmtDate d>
    <#if !d?has_content><#return ""></#if>
    <#local s = d?string>
    <#local y = s?substring(0, 4)>
    <#if s?length gte 7 && s?substring(5, 7)?matches("0[1-9]|1[0-2]")>
        <#return months[s?substring(5, 7)?number - 1] + " " + y>
    </#if>
    <#return y>
</#function>

<#assign startTxt = ""><#assign endTxt = "">
<#if projectStart?? && projectStart?has_content && (projectStart[0].startDate)??><#assign startTxt = fmtDate(projectStart[0].startDate)></#if>
<#if projectEnd?? && projectEnd?has_content && (projectEnd[0].endDate)??><#assign endTxt = fmtDate(projectEnd[0].endDate)></#if>

<#assign descTxt = "">
<#if projectDescription?? && projectDescription?has_content && (projectDescription[0].description)??>
    <#assign descTxt = projectDescription[0].description?replace("<[^>]*>", " ", "r")?trim>
    <#if descTxt?length gt 350><#assign descTxt = descTxt?substring(0, 350) + "…"></#if>
</#if>

<div class="project-card">
    <div class="project-date pt-cover" data-uri="${individual.uri?html}" data-type="PROJECT">
        <svg class="pt-cover-pattern" viewBox="0 0 192 280" preserveAspectRatio="none" aria-hidden="true"></svg>
        <#if startTxt?has_content || endTxt?has_content>
            <span class="project-date-text">${startTxt}</span>
            <#if startTxt?has_content && endTxt?has_content><span class="project-date-sep">–</span></#if>
            <span class="project-date-text">${endTxt}</span>
        <#else>
            <span class="project-date-none">&nbsp;</span>
        </#if>
    </div>
    <div class="project-body">
        <h3 class="project-title"><a href="${individual.profileUrl}" title="${i18n().individual_name}">${individual.name}</a></h3>
        <#if projectAuthors?? && projectAuthors?has_content>
            <div class="project-authors">
                <#list projectAuthors as a>
                    <a href="${urls.base}/individual?uri=${a.person?url}">${a.personLabel}</a><#sep>, </#sep>
                </#list>
            </div>
        </#if>
        <#if descTxt?has_content>
            <p class="project-description">${descTxt}</p>
        <#elseif individual.snippet?has_content>
            <p class="project-description">${individual.snippet}</p>
        </#if>
    </div>
</div>

<#-- hidden marker read by themes/ptcris/js/search-grouping.js -->
<#assign gOrg = ""><#assign gDomain = ""><#assign gYear = ""><#assign gFundedOrg = "">
<#if groupOrg?? && groupOrg?has_content && (groupOrg[0].groupOrg)??><#assign gOrg = groupOrg[0].groupOrg></#if>
<#if groupFundedOrg?? && groupFundedOrg?has_content && (groupFundedOrg[0].groupFundedOrg)??><#assign gFundedOrg = groupFundedOrg[0].groupFundedOrg></#if>
<#if groupDomain?? && groupDomain?has_content && (groupDomain[0].groupDomain)??><#assign gDomain = groupDomain[0].groupDomain></#if>
<#if groupYear?? && groupYear?has_content && (groupYear[0].groupYear)??><#assign gYear = groupYear[0].groupYear></#if>
<span class="group-key" hidden data-org="${gOrg?html}" data-domain="${gDomain?html}" data-year="${gYear?html}" data-funded-org="${gFundedOrg?html}"></span>
