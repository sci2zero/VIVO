<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#-- Macros used to build the statistical information on the home page -->

<#-- Get the classgroups so they can be used to qualify searches -->
<#macro allClassGroupNames classGroups>
    <#list classGroups as group>
        <#-- Only display populated class groups -->
        <#if (group.individualCount > 0)>
            <li role="listitem"><a href="" title="${group.uri}">${group.displayName?capitalize}</a></li>
        </#if>
    </#list>
</#macro>

<#-- Renders the html for the faculty member section on the home page. -->
<#-- Works in conjunction with the homePageUtils.js file, which contains the ajax call. -->
<#macro facultyMbrHtml>
    <section id="home-faculty-mbrs" class="home-sections"  >
        <h4>${i18n().people_capitalized}</h4>
        <div id="tempSpacing">
            <span>${i18n().loading_faculty}&nbsp;&nbsp;&nbsp;
                <img  src="${urls.images}/indicatorWhite.gif">
            </span>
        </div>
        <div id="research-faculty-mbrs">
            <!-- populated via an ajax call -->
            <ul id="facultyThumbs">
            </ul>
        </div>
    </section>
</#macro>

<#-- We need the faculty count in order to randomly select 4 faculty using a search query -->
<#macro facultyMemberCount classGroups>
    <#assign foundClassGroup = false />
    <#list classGroups as group>
        <#if (group.individualCount > 0) && group.uri?contains("people") >
            <#list group.classes as class>
                <#if (class.uri?contains("Person")) >
                    <#assign foundClassGroup = true />
                    <#if (class.individualCount > 0) >
                        <script>var facultyMemberCount = ${class.individualCount?string?replace("[^\\d]", "", "r")};</script>
                    <#else>
                        <script>var facultyMemberCount = 0;</script>
                    </#if>
                </#if>
            </#list>
        </#if>
     </#list>
     <#if !foundClassGroup>
        <script>var facultyMemberCount = 0;</script>
    </#if>
</#macro>

<#-- builds the "stats" section of the home page, i.e., class group counts -->
<#macro allClassGroups classGroups>
    <#-- Loop through classGroups first so we can account for situations when all class groups are empty -->
    <#assign selected = 'class="selected" ' />
    <#assign classGroupList>
        <section id="home-stats" class="home-sections" >
            <h4>${i18n().statistics}</h4>
            <ul id="stats">
                <#assign groupCount = 1>
                <#list classGroups as group>
                    <#if (groupCount > 6) >
                        <#break/>
                    </#if>
                    <#-- Only display populated class groups -->
                    <#if (group.individualCount > 0)>
                        <#-- Catch the first populated class group. Will be used later as the default selected class group -->
                        <#if !firstPopulatedClassGroup??>
                            <#assign firstPopulatedClassGroup = group />
                        </#if>
                        <#if !group.uri?contains("equipment") && !group.uri?contains("course") >
                            <li>
                                <a href="${urls.base}/browse">
                                    <p  class="stats-count">
                                        <#if (group.individualCount > 10000) >
                                            <#assign overTen = group.individualCount/1000>
                                            ${overTen?round}<span>${i18n().thousands_short}</span>
                                        <#elseif (group.individualCount > 1000)>
                                            <#assign underTen = group.individualCount/1000>
                                            ${underTen?string("0.#")}<span>${i18n().thousands_short}</span>
                                        <#else>
                                            ${group.individualCount}<span>&nbsp;</span>
                                        </#if>
                                    </p>
                                    <p class="stats-type">${group.displayName?capitalize}</p>
                                </a>
                            </li>
                            <#assign groupCount = groupCount + 1>
                        </#if>
                    </#if>
                </#list>
            </ul>
        </section>
    </#assign>

    <#-- Display the class group browse only if we have at least one populated class group -->
    <#if firstPopulatedClassGroup??>
            ${classGroupList}
    <#else>
        <h3 id="noContentMsg">${i18n().no_content_create_groups_classes}</h3>

        <#if user.loggedIn>
            <#if user.hasSiteAdminAccess>
                <p>${i18n().you_can} <a href="${urls.siteAdmin}" title="${i18n().add_content_manage_site}">${i18n().add_content_manage_site}</a> ${i18n().from_site_admin_page}</p>
            </#if>
        <#else>
            <p>${i18n().please} <a href="${urls.login}" title="${i18n().login_to_manage_site}">${i18n().log_in}</a> ${i18n().to_manage_content}</p>
        </#if>
    </#if>

</#macro>

<#-- PTCRIS "stats" section: one box per portal page (Projects, Funding Calls, People, Research Outputs,
     Activities) instead of one per class group. Counts match what each portal page's "browse" search lists. -->
<#macro portalStats classGroups>
    <#assign portalStatItems = [
        { "label": "Projects",         "url": "/projects",         "count": classCount(classGroups, "http://vivoweb.org/ontology/core#Project") },
        { "label": "Funding Calls",    "url": "/funding-calls",    "count": 0 },
        { "label": "People",           "url": "/people",           "count": classGroupCount(classGroups, "http://vivoweb.org/ontology#vitroClassGrouppeople") },
        { "label": "Research Outputs", "url": "/research-outputs", "count": classGroupCount(classGroups, "http://vivoweb.org/ontology#vitroClassGrouppublications") },
        { "label": "Activities",       "url": "/activities",       "count": classCount(classGroups, "http://vivoweb.org/ontology/core#Presentation") }
    ] >
    <section id="home-stats" class="home-sections" >
        <h4>${i18n().statistics}</h4>
        <ul id="stats">
            <#list portalStatItems as item>
                <li>
                    <a href="${urls.base}${item.url}">
                        <p class="stats-count"><@statsCount item.count /></p>
                        <p class="stats-type">${item.label}</p>
                    </a>
                </li>
            </#list>
        </ul>
    </section>
</#macro>

<#-- same number format as allClassGroups: 950, 1.2k, 15k -->
<#macro statsCount count>
    <#if (count > 10000) >
        ${(count/1000)?round}<span>${i18n().thousands_short}</span>
    <#elseif (count > 1000)>
        ${(count/1000)?string("0.#")}<span>${i18n().thousands_short}</span>
    <#else>
        ${count}<span>&nbsp;</span>
    </#if>
</#macro>

<#function classGroupCount classGroups groupUri>
    <#list classGroups as group>
        <#if group.uri == groupUri>
            <#return group.individualCount>
        </#if>
    </#list>
    <#return 0>
</#function>

<#-- a class can be listed in more than one class group; it has the same count in each, so the first one wins -->
<#function classCount classGroups classUri>
    <#list classGroups as group>
        <#list group.classes as class>
            <#if class.uri == classUri>
                <#return class.individualCount>
            </#if>
        </#list>
    </#list>
    <#return 0>
</#function>

<#-- Renders the html for the research section on the home page. -->
<#-- Works in conjunction with the homePageUtils.js file -->
<#macro researchClasses classGroups=vClassGroups>
<section id="home-research" class="home-sections">
    <h4>${i18n().research_capitalized}</h4>
        <#if isResearchContentFound(classGroups) >
        	<@printResearchTable classGroups />
        <#else>
            <p><li style="padding-left:1.2em">${i18n().no_research_content_found}</li></p>
        </#if>
</section>
</#macro>


<#function isResearchContentFound classGroups>
	<#list classGroups as group>
        <#if (group.individualCount > 0) && group.uri?contains("publications") >
            <#list group.classes as class>
                <#if (class.individualCount > 0) && (class.uri?contains("AcademicArticle") || class.uri?contains("Book") || class.uri?contains("Chapter") ||class.uri?contains("ConferencePaper") || class.uri?contains("Grant") || class.uri?contains("Report")) >
                    <#return true>
                </#if>
            </#list>
        </#if>
    </#list>
    <#return false>
</#function>

<#macro printResearchTable classGroups>
<#assign researchGroupUri = "http://vivoweb.org/ontology#vitroClassGrouppublications" />
     <table>
	  <tr>
	    <th>${i18n().type_capitalized}</th>
	    <th>${i18n().count_capitalized}</th>
	  </tr>
	  <#list classGroups as group>
            <#if (group.individualCount > 0) && group.uri?contains("publications") >
                <#assign researchGroupUri = group.uri />
                <#list group.classes as class>
                    <#if (class.individualCount > 0) && (class.uri?contains("AcademicArticle") || class.uri?contains("Book") || class.uri?contains("Chapter") ||class.uri?contains("ConferencePaper") || class.uri?contains("Grant") || class.uri?contains("Report")) >
                        <tr>
                            <td>
                            	<a href='${urls.base}/search?querytext=&filters_type=${("type:" + class.uri)?url}&filters_category='>${class.name}</a>
                            </td>
                            <td>
	  							<span>${class.individualCount!}</span>
	  						</td>
	  					</tr>
                    </#if>
                </#list>
            </#if>
        </#list>
	</table>
	<ul>
		<li><a href="${urls.base}/search?querytext=&filters_category=${('category:' + researchGroupUri)?url}&filters_type=" alt="${i18n().view_all_research}">${i18n().view_all}</a></li>
	</ul>
</#macro>


<#-- Renders the html for the academic departments section on the home page. -->
<#-- Works in conjunction with the homePageUtils.js file -->
<#macro academicDeptsHtml>
    <section id="home-academic-depts" class="home-sections">
        <h4>${i18n().organizations_capitalized}</h4>
        <div id="academic-depts">
        </div>
    </section>
</#macro>

<#-- builds the "academic departments" box on the home page -->
<#macro listAcademicDepartments>
<#-- urlsBase in its own block, so bad data in the list below cannot leave it undefined -->
<script>
var urlsBase = "${urls.base?js_string}";
</script>
<script>
var academicDepartments = [
<#if academicDeptDG?has_content>
    <#list academicDeptDG as resultRow>
        <#assign uri = resultRow["theURI"] />
        <#assign label = resultRow["name"] />
        {"uri": "${uri?url}", "name": "${label?js_string}"}<#if (resultRow_has_next)>,</#if>
    </#list>
</#if>
];
</script>
</#macro>

<#-- renders the "geographic focus" section on the home page. works in      -->
<#-- conjunction with the homePageMaps.js and latLongJson.js files, as well -->
<#-- as the leaflet javascript library.                                     -->
<#macro geographicFocusHtml>
    <section id="home-geo-focus" class="home-sections">
        <h4>${i18n().geographic_focus}</h4>
        <#-- map controls allow toggling between multiple map types: e.g., global, country, state/province. -->
        <#-- VIVO default is for only a global display, though the javascript exists to support the other   -->
        <#-- types. See map documentation for additional information on how to implement additional types.  -->
        <#--
            <div id="mapControls">
                <a id="globalLink" class="selected" href="javascript:">${i18n().global_research}</a>&nbsp;|&nbsp;
                <a id="countryLink" href="javascript:">${i18n().country_wide_research}</a>&nbsp;|&nbsp;
                <a id="localLink" href="javascript:">${i18n().local_research}</a>
            </div>
        -->
        <div id="researcherTotal"></div>
        <div id="timeIndicatorGeo">
            <span>${i18n().loading_map_information}&nbsp;&nbsp;&nbsp;
                <img  src="${urls.images}/indicatorWhite.gif">
            </span>
        </div>
        <div id="mapGlobal" class="mapArea"></div>
       <#--
            <div id="mapCountry" class="mapArea"></div>
            <div id="mapLocal" class="mapArea"></div>
       -->
    </section>
</#macro>
