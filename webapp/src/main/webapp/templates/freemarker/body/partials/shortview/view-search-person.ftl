<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#-- Search result for a person: name, positions (title, organization) and biography snippet.
     Data comes from shortview_config.n3 (variables "positions" and "overview"). -->

<a href="${individual.profileUrl}" title="${i18n().individual_name}">${individual.name}</a>

<#if positions?? && positions?has_content>
    <ul class="person-positions" style="list-style:none; margin:.3em 0; padding:0;">
        <#list positions as pos>
            <#if (pos.positionTitle)?? || (pos.orgLabel)??>
                <li>
                    <#if (pos.positionTitle)??><strong>${pos.positionTitle}</strong></#if><#if (pos.positionTitle)?? && (pos.orgLabel)??>, </#if><#if (pos.orgLabel)??>${pos.orgLabel}</#if>
                </li>
            </#if>
        </#list>
    </ul>
</#if>

<#if overview?? && overview?has_content && (overview[0].overview)??>
    <#-- biography: strip HTML tags, cut to 300 characters -->
    <#assign bio = overview[0].overview?replace("<[^>]*>", " ", "r")?trim>
    <#if (bio?length > 300)><#assign bio = bio?substring(0, 300) + "..."></#if>
    <p class="snippet">${bio}</p>
<#else>
    <p class="snippet">${individual.snippet}</p>
</#if>

<#-- hidden marker read by themes/ptcris/js/search-grouping.js (values come from shortview_config.n3) -->
<#assign gOrg = ""><#assign gDomain = ""><#assign gYear = "">
<#if groupOrg?? && groupOrg?has_content && (groupOrg[0].groupOrg)??><#assign gOrg = groupOrg[0].groupOrg></#if>
<#if groupDomain?? && groupDomain?has_content && (groupDomain[0].groupDomain)??><#assign gDomain = groupDomain[0].groupDomain></#if>
<#if groupYear?? && groupYear?has_content && (groupYear[0].groupYear)??><#assign gYear = groupYear[0].groupYear></#if>
<span class="group-key" hidden data-org="${gOrg?html}" data-domain="${gDomain?html}" data-year="${gYear?html}"></span>
