<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#--
    Shared body template for the portal pages:
    Projects, Funding Calls, People, Research Outputs, Activities.

    Layout (per page):
      1. Header with 4 shortcut buttons - each redirects to a specific search
      2. Info div (TODO: replace with an iframe later)
      3. "Browse" button - opens a search for all data of that kind

    The page is selected by page.urlMapping. To change a button, edit the
    "buttons" list for that page. A button is one of:
      - { label, url }                         a link (URL relative to the site base)
      - { label, disabled: true }              shown greyed out, not clickable (search not available yet)
      - { label, panel: "concept",   category, typeFilter }
            opens a small form below the buttons: type-ahead of research topics (skos:Concept).
            A topic picked from the list -> /search?querytext=*&filters_concepts=concepts:<URI>
            (filter in searchConceptsPortugal.n3); any other text -> /search?querytext=<text>.
            The list comes from the page data getter "conceptOptions" (searchConceptsPortugal.n3);
            without it the form is a plain keyword search.
      - { label, panel: "yearRange", category, typeFilter }
            opens a small form (from year / to year)
            -> /search?...&filter_range_year_range=<from>-01-01T00:00:00Z <to>-12-31T23:59:59Z
            (filter defined in searchRangeFilterPortugal.n3)
    "category" / "typeFilter" are the values of filters_category / filters_type
    ("category:<class group URI>" / "type:<class URI>"), typeFilter may be "".
-->

<#assign searchBase = "/search?querytext=">

<#-- filters for each kind of result, and the "group by" sorts (defined in searchGroupingPortugal.n3) -->
<#assign fPeople    = "*&filters_category=" + ("category:http://vivoweb.org/ontology#vitroClassGrouppeople")?url>
<#assign fPubs      = "*&filters_category=" + ("category:http://vivoweb.org/ontology#vitroClassGrouppublications")?url>
<#assign fProjects  = "*&filters_category=" + ("category:http://vivoweb.org/ontology#vitroClassGroupactivities")?url + "&filters_type=" + ("type:http://vivoweb.org/ontology/core#Project")?url>
<#assign fActivity  = "*&filters_type=" + ("type:http://vivoweb.org/ontology/core#Presentation")?url>
<#assign byOrg      = "&sort=group_org">
<#assign byDomain   = "&sort=group_domain">
<#assign byYear     = "&sort=group_year">
<#-- projects that received funding, grouped by the institution that received it (searchGroupingPortugal.n3) -->
<#assign fFunded    = "&filters_funding=" + ("funding:funded")?url>
<#assign byFundedOrg = "&sort=group_funded_org">

<#-- raw filter values, for the forms of the panels -->
<#assign catPeople  = "category:http://vivoweb.org/ontology#vitroClassGrouppeople">
<#assign catPubs    = "category:http://vivoweb.org/ontology#vitroClassGrouppublications">
<#assign catProjects = "category:http://vivoweb.org/ontology#vitroClassGroupactivities">
<#assign typeProject = "type:http://vivoweb.org/ontology/core#Project">

<#assign pages = {
  "/projects": {
    "heading": "Projects",
    "intro": "SciPROJ is the national database that aggregates funding records (national and international) that support science and technology activities developed in Portugal. In this respect, SciPROJ provides information on (1) funding for researchers, projects and institutions; (2) the funding bodies that provided funding; (3) the consortium of institutions/organizations where science and technology activities took place with the execution of the respective funding; and (4) investigation teams.",
    "optionsTitle": "Some options for searching Projects",
    "buttons": [
      { "label": "Obtain a list of projects grouped by the Portuguese Scientific Domain.", "url": searchBase + fProjects + byDomain },
      { "label": "Obtain list of projects based on a research topic.", "panel": "concept", "category": catProjects, "typeFilter": typeProject },
      { "label": "Obtain a list of projects grouped by Funded institution.", "labelv2": "Obtain a list of projects grouped by Organizations that received funding.", "url": searchBase + fProjects + fFunded + byFundedOrg },
      { "label": "Obtain a list of projects that received funding based on UN SDGs classification", "disabled": true }
    ],
    "infoTodo": "TODO: Projects info (iframe).",
    "browseUrl": searchBase + "*&filters_category=" + ("category:http://vivoweb.org/ontology#vitroClassGroupactivities")?url + "&filters_type=" + ("type:http://vivoweb.org/ontology/core#Project")?url
  },
  "/funding-calls": {
    "heading": "Funding Calls",
    "notImplemented": true,
    "notImplementedText": "At this stage, information related to Funding Calls is not structured; therefore, although included in the Research Portal Requirements Document, this component was not prioritized within the current project scope. The project instead focuses on Projects and Curriculum (CIENCIAVITAE), where structured and available data enables efficient implementation, while the Funding Calls module will be addressed in a later phase once the necessary data is properly organized by the Agency."
  },
  "/people": {
    "heading": "People",
    "intro": "Using data from CIÊNCIAVITAE, the national science curriculum management system, which is a central element of the information management ecosystem for scientific and technological activity and a support tool for modernising the administrative processes supported by a CV. Framed within the concept of scientific citizenship (Ciência ID), CIÊNCIAVITAE is a privileged space of relationship between the citizen and science, reflected in the form of an integrated and personalised repository of one's path in science.",
    "optionsTitle": "Some options for searching People",
    "buttons": [
      { "label": "Obtain a list of activities from Researcher grouped by their institution.", "url": searchBase + fPeople + byOrg },
      { "label": "Obtain list of Researcher based on a research topic (keywords).", "panel": "concept", "category": catPeople, "typeFilter": "" },
      { "label": "Obtain a list of Researcher grouped by Portuguese Scientific Domains.", "url": searchBase + fPeople + byDomain },
      { "label": "Obtain a list of Research that address topics from UN SDGs classification.", "disabled": true }
    ],
    "infoTodo": "TODO: People info (iframe).",
    "browseUrl": searchBase + "*&filters_category=" + ("category:http://vivoweb.org/ontology#vitroClassGrouppeople")?url
  },
  "/research-outputs": {
    "heading": "Research Outputs",
    "intro": "Using a combination of data from CIÊNCIAVITAE, SciPROJ and others, the national register of science and technology outputs enables this search mechanism to serve its purpose of retrieving data on aggregate national outputs informed by researchers in Portugal.",
    "optionsTitle": "Some options for searching Research Outputs",
    "buttons": [
      { "label": "Obtain a list of publications from scholars grouped by their institution.", "url": searchBase + fPubs + byOrg },
      { "label": "Obtain a list of publications grouped by the Portuguese Scientific Domain", "url": searchBase + fPubs + byDomain },
      { "label": "Obtain a list of scientific publication in a range of time.", "panel": "yearRange", "category": catPubs, "typeFilter": "" },
      { "label": "Obtain a list of research outputs based on SDGs topics.", "disabled": true }
    ],
    "infoTodo": "TODO: Research Outputs info (iframe).",
    "browseUrl": searchBase + "*&filters_category=" + ("category:http://vivoweb.org/ontology#vitroClassGrouppublications")?url
  },
  "/activities": {
    "heading": "Activities",
    "intro": "Using CIÊNCIAVITAE, users find the functionality area for registering their Activities: activities that do not give rise to a publication-type production or an artistic/intellectual creation should be registered there. Thus, the most common activity will be the oral presentation of work, which should be registered here only when it has not materialized in a poster, nor in the publication of an abstract or an article. For these cases there are specific fields in the Publications section of the functional area.",
    "optionsTitle": "Some options for searching Activities",
    "buttons": [
      { "label": "Obtain a list of activities from scholars grouped by their institution.", "url": searchBase + fActivity + byOrg },
      { "label": "Obtain a list activities grouped by the Portuguese Scientific domains", "url": searchBase + fActivity + byDomain },
      { "label": "Obtain a list of activities grouped by year.", "url": searchBase + fActivity + byYear },
      { "label": "Obtain a list of activities based on SDGs topics.", "disabled": true }
    ],
    "infoTodo": "TODO: Activities info (iframe).",
    "browseUrl": searchBase + "*&filters_type=" + ("type:http://vivoweb.org/ontology/core#Presentation")?url
  }
} >

<#assign cfg = pages[page.urlMapping!""]!>

<#if cfg?has_content>
<style>
    .portal-page { margin: 0 0 2em 0; }
    .portal-page h2 { margin-bottom: .6em; }
    .portal-card { margin: 0 0 1.5em 0; padding: 20px 22px 8px; background: #eef4f8; border: 1px solid #c9d9e4; border-radius: 6px; }
    .portal-card .portal-intro { margin-top: 0; }
    .portal-card .portal-buttons { margin-bottom: 14px; }
    .portal-intro { margin: 0 0 1.2em 0; line-height: 1.5; color: #444; }
    .portal-options-title { margin: 0 0 .6em 0; font-size: 1.1em; color: #12395a; }
    /* grid: every button gets the same width and the same height (the tallest one's) */
    .portal-buttons { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); grid-auto-rows: 1fr; gap: 12px; margin: 0 0 1.5em 0; padding: 0; list-style: none; }
    .portal-buttons li { display: flex; margin: 0; }
    .portal-buttons li a { flex: 1; display: flex; align-items: center; justify-content: center; }
    .portal-buttons a, .portal-browse a {
        display: block; padding: 14px 16px; text-align: center; text-decoration: none;
        background: #2a6b9c; color: #fff; border-radius: 4px; font-weight: bold;
    }
    .portal-buttons a:hover, .portal-browse a:hover { background: #1d4f75; }
    .portal-buttons span.portal-disabled {
        flex: 1; display: flex; align-items: center; justify-content: center;
        padding: 14px 16px; text-align: center; border-radius: 4px; font-weight: bold;
        background: #b8c4cc; color: #f4f6f8; cursor: not-allowed;
    }
    .portal-info { min-height: 260px; padding: 16px; margin-bottom: 1.5em; background: #f2f2f2; border: 1px dashed #999; border-radius: 4px; }
    .portal-browse a { display: inline-block; padding: 12px 40px; background: #555; }
    .portal-browse a:hover { background: #333; }
    .portal-todo { color: #888; font-style: italic; font-size: .9em; margin-top: .5em; }
    /* panels opened by the buttons with a form (shown only when JavaScript is on; otherwise always visible) */
    .portal-buttons a.active { background: #12395a; }
    .portal-js .portal-panel { display: none; }
    .portal-js .portal-panel.open { display: block; }
    .portal-panel { margin: 0 0 14px 0; padding: 14px 18px; background: #fff; border: 1px solid #c9d9e4; border-radius: 4px; }
    .portal-panel h4 { margin: 0 0 .6em 0; font-size: 1em; color: #12395a; }
    .portal-form { display: flex; flex-wrap: wrap; align-items: flex-end; gap: 12px; margin: 0; }
    .portal-form label { display: flex; flex-direction: column; font-size: .9em; color: #444; }
    .portal-form input[type=text], .portal-form input[type=number] { padding: 6px 8px; border: 1px solid #999; border-radius: 3px; font-size: 1em; }
    .portal-form input[type=text] { min-width: 280px; }
    .portal-form input[type=number] { width: 7em; }
    .portal-form button { padding: 8px 22px; background: #2a6b9c; color: #fff; border: 0; border-radius: 4px; font-weight: bold; cursor: pointer; }
    .portal-form button:hover { background: #1d4f75; }
    .portal-panel-alt { margin: .8em 0 0 0; font-size: .9em; color: #555; }
</style>

<section class="portal-page" role="region">
    <h2>${cfg.heading}</h2>

<#if cfg.notImplemented!false>
    <div class="portal-card">
        <p class="portal-intro">${(cfg.notImplementedText!"Not implemented")?html}</p>
    </div>
<#else>
    <div class="portal-card">
    <#if cfg.intro?has_content><p class="portal-intro">${cfg.intro?html}</p></#if>
    <#if cfg.optionsTitle?has_content><h3 class="portal-options-title">${cfg.optionsTitle?html}</h3></#if>
    <ul class="portal-buttons">
        <#list cfg.buttons as b>
            <#if b.disabled!false>
            <li><span class="portal-disabled" aria-disabled="true" title="Not available yet">${b.label?html}</span></li>
            <#elseif b.panel??>
            <li><a href="#portal-panel-${b?index}" class="portal-toggle" data-panel="portal-panel-${b?index}" title="${b.label?html}">${b.label?html}</a></li>
            <#else>
            <li><a href="${urls.base}${b.url}" title="${b.label?html}">${b.label?html}</a></li>
            </#if>
        </#list>
    </ul>

    <#-- panels (forms) of the buttons that have one -->
    <#list cfg.buttons as b>
    <#if b.panel??>
    <div class="portal-panel" id="portal-panel-${b?index}">
        <h4>${b.label?html}</h4>
        <#if b.panel == "yearRange">
        <form class="portal-form portal-year-form" action="${urls.search}" method="get">
            <input type="hidden" name="querytext" value="*" />
            <input type="hidden" name="filters_category" value="${(b.category!"")?html}" />
            <#if (b.typeFilter!"")?has_content><input type="hidden" name="filters_type" value="${b.typeFilter?html}" /></#if>
            <#-- filled by the script below: "<from> <to>" -->
            <input type="hidden" name="filter_range_year_range" value="" />
            <label>From year <input type="number" class="portal-year-from" min="1900" max="2030" step="1" placeholder="1900" /></label>
            <label>To year <input type="number" class="portal-year-to" min="1900" max="2030" step="1" placeholder="2030" /></label>
            <button type="submit">Search</button>
        </form>
        <#elseif b.panel == "concept">
        <form class="portal-form portal-concept-form" action="${urls.search}" method="get" autocomplete="off">
            <input type="hidden" name="filters_category" value="${(b.category!"")?html}" />
            <#if (b.typeFilter!"")?has_content><input type="hidden" name="filters_type" value="${b.typeFilter?html}" /></#if>
            <#-- filled by the script below: a picked topic -> querytext=* + filters_concepts=concepts:<URI>; other text -> querytext=<text> -->
            <input type="hidden" name="querytext" value="*" />
            <input type="hidden" name="filters_concepts" value="" disabled="disabled" />
            <label>Research topic
                <input type="text" class="portal-concept-input" list="portal-concepts-${b?index}" required="required" placeholder="Start typing a research topic..." />
            </label>
            <datalist id="portal-concepts-${b?index}">
                <#list (conceptOptions![]) as c>
                <option value="${c.topicLabel?html}" data-uri="${c.topic?html}"></option>
                </#list>
            </datalist>
            <button type="submit">Search</button>
        </form>
        <p class="portal-panel-alt">Pick a topic from the list<#if !(conceptOptions![])?has_content> (list not available)</#if>, or type any keyword.</p>
        </#if>
    </div>
    </#if>
    </#list>
    </div>

    <div class="portal-info">
        <#-- TODO: replace this div content with an <iframe src="..."></iframe> -->
        <p>${cfg.infoTodo?html}</p>
    </div>

    <div class="portal-browse">
        <a href="${urls.base}${cfg.browseUrl}" title="Browse all ${cfg.heading?html}">Browse</a>
    </div>
</#if>
</section>

<script type="text/javascript">
(function () {
    var root = document.querySelector(".portal-page");
    if (!root) { return; }
    root.classList.add("portal-js");   // panels start closed (without JavaScript they stay visible)

    var toggles = root.querySelectorAll(".portal-toggle");
    function closeAll() {
        Array.prototype.forEach.call(root.querySelectorAll(".portal-panel"), function (p) { p.classList.remove("open"); });
        Array.prototype.forEach.call(toggles, function (t) { t.classList.remove("active"); });
    }
    Array.prototype.forEach.call(toggles, function (t) {
        t.addEventListener("click", function (e) {
            e.preventDefault();
            var panel = document.getElementById(t.getAttribute("data-panel"));
            if (!panel) { return; }
            var wasOpen = panel.classList.contains("open");
            closeAll();
            if (!wasOpen) {
                panel.classList.add("open");
                t.classList.add("active");
                var first = panel.querySelector("input[type=text], input[type=number]");
                if (first) { first.focus(); }
            }
        });
    });

    // research topic: a topic picked from the list filters by that concept, other text is a keyword search
    Array.prototype.forEach.call(root.querySelectorAll(".portal-concept-form"), function (f) {
        f.addEventListener("submit", function () {
            var text = f.querySelector(".portal-concept-input").value.replace(/^\s+|\s+$/g, "");
            var query = f.querySelector("input[name=querytext]");
            var concept = f.querySelector("input[name=filters_concepts]");
            var list = document.getElementById(f.querySelector(".portal-concept-input").getAttribute("list"));
            var uri = "";
            if (list) {
                Array.prototype.forEach.call(list.options, function (o) {
                    if (!uri && o.value.toLowerCase() === text.toLowerCase()) { uri = o.getAttribute("data-uri"); }
                });
            }
            if (uri) {
                query.value = "*";
                concept.value = "concepts:" + uri;
                concept.disabled = false;
            } else {
                query.value = text;
                concept.disabled = true;
            }
        });
    });

    // year range: the search page expects ONE parameter, "<from> <to>": two ISO instants separated by a space
    // (Vitro's SearchFilter parses them with Instant.parse; plain years make the search page fail)
    Array.prototype.forEach.call(root.querySelectorAll(".portal-year-form"), function (f) {
        f.addEventListener("submit", function () {
            var from = parseInt(f.querySelector(".portal-year-from").value, 10);
            var to = parseInt(f.querySelector(".portal-year-to").value, 10);
            if (isNaN(from)) { from = 1900; }
            if (isNaN(to)) { to = 2030; }
            if (from > to) { var tmp = from; from = to; to = tmp; }
            f.querySelector("input[name=filter_range_year_range]").value =
                from + "-01-01T00:00:00Z " + to + "-12-31T23:59:59Z";
        });
    });
})();
</script>
<#else>
    <p>${i18n().page_not_configured}</p>
</#if>
