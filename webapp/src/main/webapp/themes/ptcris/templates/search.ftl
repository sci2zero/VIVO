<#-- $This file is distributed under the terms of the license in LICENSE$ -->

<#-- PTCRIS header search bar, row 2:  [Search type] [input] [Search]
     Always visible (included by page.ftl and page-home.ftl).

     Each type sets hidden filter fields before submit:
       filters_category=category:<class group URI>
       filters_type=type:<class URI>
     Same parameters the search page itself uses. Edit the <option> list to change the types. -->

<section id="search" role="region">
    <fieldset>
        <legend>${i18n().search_form}</legend>

        <form id="search-form" action="${urls.search}" autocomplete="off" name="search" role="search" accept-charset="UTF-8" method="GET">
            <div id="search-field">
                <select id="search-type" class="search-type" aria-label="Search type">
                    <option value="">All</option>
                    <option value="people"
                            data-category="http://vivoweb.org/ontology#vitroClassGrouppeople">People</option>
                    <option value="projects"
                            data-category="http://vivoweb.org/ontology#vitroClassGroupactivities"
                            data-type="http://vivoweb.org/ontology/core#Project">Projects</option>
                    <option value="research-outputs"
                            data-category="http://vivoweb.org/ontology#vitroClassGrouppublications">Research Outputs</option>
                    <option value="activities"
                            data-category="http://vivoweb.org/ontology#vitroClassGroupactivities"
                            data-type="http://vivoweb.org/ontology/core#Presentation">Activities</option>
                    <option value="funding-calls" disabled>Funding Calls (not implemented)</option>
                </select>
                <input type="text" id="filter_input_querytext" name="querytext" class="search-vivo" value="${querytext!?html}" autocapitalize="off" />
                <input type="submit" value="${i18n().search_button}" class="search">
                <input type="hidden" id="search-type-category" name="filters_category" value="" />
                <input type="hidden" id="search-type-type" name="filters_type" value="" />
            </div>
        </form>
    </fieldset>
</section>

<script type="text/javascript">
(function () {
    var select = document.getElementById("search-type");
    var cat = document.getElementById("search-type-category");
    var typ = document.getElementById("search-type-type");
    if (!select || !cat || !typ) { return; }

    function apply() {
        var o = select.options[select.selectedIndex];
        var c = o.getAttribute("data-category");
        var t = o.getAttribute("data-type");
        cat.value = c ? "category:" + c : "";
        typ.value = t ? "type:" + t : "";
    }

    // Keep the chosen type after the page reloads with search results.
    try {
        var params = new URLSearchParams(window.location.search);
        var wantCat = (params.getAll("filters_category").filter(function (v) { return v.indexOf("category:") === 0; })[0] || "").substring(9);
        var wantType = (params.getAll("filters_type").filter(function (v) { return v.indexOf("type:") === 0; })[0] || "").substring(5);
        for (var i = 0; i < select.options.length; i++) {
            var o = select.options[i];
            if (o.disabled || !o.value) { continue; }
            if ((o.getAttribute("data-category") || "") === wantCat &&
                (o.getAttribute("data-type") || "") === wantType) {
                select.selectedIndex = i;
                break;
            }
        }
    } catch (e) { /* older browser: stays on "All" */ }

    select.addEventListener("change", apply);
    apply();
})();
</script>

<#-- headings between groups when results are sorted by institution / domain / year -->
${scripts.add('<script type="text/javascript" src="${urls.theme}/js/search-grouping.js"></script>')}
<#-- background pattern of the date block of project results (view-search-project.ftl) -->
${scripts.add('<script type="text/javascript" src="${urls.theme}/js/ptcris-cover.js"></script>')}
