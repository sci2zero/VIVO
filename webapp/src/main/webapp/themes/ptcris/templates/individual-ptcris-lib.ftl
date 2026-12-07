<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#--
    Shared pieces of the PTCRIS profile pages (individual--*.ftl and individual.ftl in this folder).

    Layout:   [ main column (cards, competency buttons, downloads) | sidebar (cards) ]

    The values are the normal VIVO properties, taken out of the property groups with
    propertyGroups.pullProperty(...) and shown with their own list view templates, so the
    edit links keep working. A card is hidden when its properties have no values
    (unless the user can edit the page).
-->

<#import "lib-properties.ftl" as p>

<#-- search filters (same values as in menupage--portalPage.ftl) -->
<#assign catPeople      = "category:http://vivoweb.org/ontology#vitroClassGrouppeople">
<#assign catPubs        = "category:http://vivoweb.org/ontology#vitroClassGrouppublications">
<#assign catActivities  = "category:http://vivoweb.org/ontology#vitroClassGroupactivities">
<#assign typeProject    = "type:http://vivoweb.org/ontology/core#Project">
<#assign typeActivity   = "type:http://vivoweb.org/ontology/core#Presentation">

<#-- /search URL (relative to the site base) for a list of "filterId:value" filters -->
<#function searchUrl filters=[] sort="" query="*">
    <#local url = "/search?querytext=" + query?url>
    <#list filters as f>
        <#local url = url + "&filters_" + f?keep_before(":") + "=" + f?url>
    </#list>
    <#if sort?has_content>
        <#local url = url + "&sort=" + sort>
    </#if>
    <#return url>
</#function>

<#-- all statements of a property, also when it is collated by subclass -->
<#function statementsOf property>
    <#if !property?has_content>
        <#return []>
    </#if>
    <#if property.type == "object" && property.collatedBySubclass>
        <#local all = []>
        <#list property.subclasses as subclass>
            <#local all = all + subclass.statements>
        </#list>
        <#return all>
    </#if>
    <#return property.statements>
</#function>

<#-- URIs of the objects of an object property (variables = list view variables that may hold the URI;
     "concept" in listViewConfig-hasAssociatedConcept.xml, "object" in the default list view) -->
<#function objectUris property variables=["concept", "object"]>
    <#local uris = []>
    <#list statementsOf(property) as statement>
        <#list variables as variable>
            <#local uri = statement.uri(variable)!"">
            <#if uri?has_content>
                <#if !uris?seq_contains(uri)>
                    <#local uris = uris + [uri]>
                </#if>
                <#break>
            </#if>
        </#list>
    </#list>
    <#return uris>
</#function>

<#-- all variants of a property (the base property and its faux properties, e.g. vivo:dateTimeValue and
     "publication date"), pulled out of the property groups; pullProperty(uri) only returns the first one -->
<#function pullAll groups propertyUri>
    <#local found = []>
    <#list 1..20 as i>
        <#local ptm = groups.pullProperty(propertyUri)!>
        <#if !ptm?has_content>
            <#break>
        </#if>
        <#local found = found + [ptm]>
    </#list>
    <#return found>
</#function>

<#-- variants to show: all of them for editors (each with its add link), otherwise only the first one
     with values, since the variants list the same statements -->
<#function shownVariants variants editable>
    <#if editable>
        <#return variants>
    </#if>
    <#list variants as v>
        <#if statementsOf(v)?has_content>
            <#return [v]>
        </#if>
    </#list>
    <#return []>
</#function>

<#function hasValues properties editable>
    <#list properties as property>
        <#if property?has_content && (editable || statementsOf(property)?has_content)>
            <#return true>
        </#if>
    </#list>
    <#return false>
</#function>

<#-- values of a property, with the list view template of the property -->
<#macro values property editable>
    <#if property.type == "data">
        <@p.dataPropertyList property editable />
    <#else>
        <@p.objectProperty property editable />
    </#if>
</#macro>

<#-- sidebar card: a title and the values of one or more properties -->
<#macro sideCard label properties editable>
    <#if hasValues(properties, editable)>
        <section class="pt-side-card">
            <h3>${label}</h3>
            <#list properties as property>
                <#if property?has_content && (editable || statementsOf(property)?has_content)>
                    <#if editable && (properties?size > 1)>
                        <h4>${property.name?capitalize}</h4>
                    </#if>
                    <@p.addLink property editable />
                    <ul class="pt-values" role="list">
                        <@values property editable />
                    </ul>
                </#if>
            </#list>
        </section>
    </#if>
</#macro>

<#-- sidebar card with links found by a data getter: a sequence of { "label", "url" (absolute) } -->
<#macro sideLinks label items>
    <#if items?has_content>
        <section class="pt-side-card">
            <h3>${label}</h3>
            <ul class="pt-values" role="list">
                <#list items as item>
                    <li role="listitem"><a href="${item.url}">${item.label}</a></li>
                </#list>
            </ul>
        </section>
    </#if>
</#macro>

<#-- "2015 - 2016" from two xsd:dateTime values (either may be empty) -->
<#function yearRange start="" end="">
    <#local s = (start?length >= 4)?then(start?substring(0, 4), "")>
    <#local e = (end?length >= 4)?then(end?substring(0, 4), "")>
    <#if s?has_content && e?has_content>
        <#return (s == e)?then(s, s + " – " + e)>
    </#if>
    <#return s?has_content?then(s + " –", e)>
</#function>

<#-- main column card with the text of a data property (description, abstract) and a "Copy" button -->
<#macro textCard label property editable id>
    <#if property?has_content && (editable || property.statements?has_content)>
        <section class="pt-card pt-text-card" id="${id}" role="region">
            <h2>${label} <@p.addLink property editable /></h2>
            <ul class="pt-values pt-text" role="list">
                <@p.dataPropertyList property editable />
            </ul>
            <#if property.statements?has_content>
                <button type="button" class="pt-pill pt-copy" data-copy="#${id} .pt-text">${i18n().ptcris_copy}</button>
            </#if>
        </section>
    </#if>
</#macro>

<#-- main column card with rows found by a data getter (ptcrisProfileDataGetters.n3):
     uri, label, typeLabel, start, end -->
<#macro relatedCard label rows id>
    <#if rows?has_content>
        <section class="pt-card pt-related" id="${id}" role="region">
            <h2>${label}</h2>
            <ul class="pt-list" role="list">
                <#list rows as row>
                    <li role="listitem">
                        <a href="${profileUrl(row.uri)}">${row.label}</a>
                        <#if row.typeLabel?has_content><span class="pt-type">${row.typeLabel}</span></#if>
                        <#local years = yearRange(row.start!"", row.end!"")>
                        <#if years?has_content><span class="pt-date">${years}</span></#if>
                    </li>
                </#list>
            </ul>
        </section>
    </#if>
</#macro>

<#-- main column card with a property list (e.g. publications, authors) -->
<#macro mainCard label property editable id="">
    <#if property?has_content && (editable || statementsOf(property)?has_content)>
        <section class="pt-card"<#if id?has_content> id="${id}"</#if>>
            <h2>${label} <@p.addLink property editable /></h2>
            <ul class="pt-list" role="list">
                <@values property editable />
            </ul>
        </section>
    </#if>
</#macro>

<#-- competency question buttons: a sequence of { "label", "url" (relative to the site base) } -->
<#macro competencyButtons buttons>
    <#if buttons?has_content>
        <nav class="pt-cq" aria-label="${i18n().ptcris_related_searches}">
            <#list buttons as b>
                <a class="pt-pill" href="${urls.base}${b.url}">${b.label}</a>
            </#list>
        </nav>
    </#if>
</#macro>

<#-- indicator links in the sidebar: a sequence of { "label", "url" } -->
<#macro indicators items>
    <#if items?has_content>
        <section class="pt-side-card pt-indicators">
            <#list items as item>
                <h3>${i18n().ptcris_indicator}</h3>
                <p><a href="${urls.base}${item.url}">${item.label}</a></p>
            </#list>
        </section>
    </#if>
</#macro>

<#-- download row: RDF of the page and print / save as PDF -->
<#macro downloads individual>
    <div class="pt-downloads">
        <span>${i18n().ptcris_download_data}</span>
        <#if individual.rdfUrl??>
            <button type="button" class="pt-pill" onclick="var d = document.getElementById('pt-dialog-rdf'); d.returnValue = ''; d.showModal();">RDF</button>
        </#if>
        <button type="button" class="pt-pill" onclick="var d = document.getElementById('pt-dialog-pdf'); d.returnValue = ''; d.showModal();">PDF</button>
    </div>

    <#-- download confirmations (native dialogs; "Cancel" closes them via method="dialog") -->
    <#if individual.rdfUrl??>
        <dialog id="pt-dialog-rdf" class="pt-dialog">
            <form method="dialog">
                <h3>Download RDF</h3>
                <p>You are about to download this record as RDF. Please use the downloaded data in accordance with the <a href="${urls.base}/termsOfUse" target="_blank">Terms of Use</a>.</p>
                <div class="pt-dialog-buttons">
                    <a class="pt-pill" href="${individual.rdfUrl}" onclick="this.closest('dialog').close();">Download RDF</a>
                    <button class="pt-pill" value="cancel">Cancel</button>
                </div>
            </form>
        </dialog>
    </#if>
    <dialog id="pt-dialog-pdf" class="pt-dialog" onclose="if (this.returnValue === 'pdf') { window.print(); }">
        <form method="dialog">
            <h3>Download PDF</h3>
            <p>You are about to download a PDF copy of this record. Please use the PDF in accordance with the <a href="${urls.base}/termsOfUse" target="_blank">Terms of Use</a>.</p>
            <div class="pt-dialog-buttons">
                <button class="pt-pill" value="pdf">Download PDF</button>
                <button class="pt-pill" value="cancel">Cancel</button>
            </div>
        </form>
    </dialog>
</#macro>
