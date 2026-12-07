/* PTCRIS: show a heading in the search results each time the grouping value changes.
 *
 * Works when the results are sorted with  sort=group_org | group_domain | group_year | group_funded_org
 * (those sorts are defined in rdf/display/everytime/searchGroupingPortugal.n3).
 * Every result card carries a hidden  <span class="group-key" data-org data-domain data-year>
 * (see view-search-person.ftl / view-search-grouped.ftl; project cards also have data-funded-org,
 * view-search-project.ftl); results without it, or without a
 * value, are put under a "not specified" heading.
 */
(function () {
    var GROUPS = {
        group_org:    { attr: "data-org",    empty: "Institution not specified" },
        group_domain: { attr: "data-domain", empty: "Scientific domain not specified" },
        group_year:   { attr: "data-year",   empty: "Year not specified" },
        group_funded_org: { attr: "data-funded-org", empty: "Funded institution not specified" }
    };

    function run() {
        var list = document.querySelector("ul.searchhits");
        if (!list) { return; }
        var sort = new URLSearchParams(window.location.search).get("sort");
        var cfg = GROUPS[sort];
        if (!cfg) { return; }

        var runs = [], current = null;
        Array.prototype.forEach.call(list.children, function (li) {
            if (li.tagName !== "LI") { return; }
            var marker = li.querySelector(".group-key");
            var key = marker ? (marker.getAttribute(cfg.attr) || "") : "";
            if (!current || current.key !== key) {
                current = { key: key, first: li, count: 0 };
                runs.push(current);
            }
            current.count++;
        });

        runs.forEach(function (r) {
            var heading = document.createElement("li");
            heading.className = "group-heading";
            var title = document.createElement("span");
            title.className = "group-title";
            title.textContent = r.key || cfg.empty;
            var count = document.createElement("span");
            count.className = "group-count";
            count.textContent = r.count + (r.count === 1 ? " result" : " results") + " on this page";
            heading.appendChild(title);
            heading.appendChild(count);
            list.insertBefore(heading, r.first);
        });
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", run);
    } else {
        run();
    }
})();
