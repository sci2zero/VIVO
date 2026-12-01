<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#-- Search result for publications, presentations and projects.
     Same as the default card, plus the hidden group marker used when results are grouped
     by institution / scientific domain / year (see shortview_config.n3). -->

<a href="${individual.profileUrl}" title="${i18n().individual_name}">${individual.name}</a>
<#if individual.mostSpecificTypes?has_content>
    <span class="search-type"><#list individual.mostSpecificTypes as t>${t}<#sep>, </#list></span>
</#if>

<p class="snippet">${individual.snippet}</p>

<#-- hidden marker read by themes/ptcris/js/search-grouping.js (values come from shortview_config.n3) -->
<#assign gOrg = ""><#assign gDomain = ""><#assign gYear = "">
<#if groupOrg?? && groupOrg?has_content && (groupOrg[0].groupOrg)??><#assign gOrg = groupOrg[0].groupOrg></#if>
<#if groupDomain?? && groupDomain?has_content && (groupDomain[0].groupDomain)??><#assign gDomain = groupDomain[0].groupDomain></#if>
<#if groupYear?? && groupYear?has_content && (groupYear[0].groupYear)??><#assign gYear = groupYear[0].groupYear></#if>
<span class="group-key" hidden data-org="${gOrg?html}" data-domain="${gDomain?html}" data-year="${gYear?html}"></span>
