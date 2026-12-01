/* $This file is distributed under the terms of the license in LICENSE$ */

/*
 * Cover background pattern (PTCRIS theme), ported from the TeslaRIS landing page header.
 * Used by the date block of project search results (view-search-project.ftl).
 * Fills the <svg class="pt-cover-pattern"> of every <div class="pt-cover" data-uri="…" data-type="…">
 * with seeded polygons and lines.
 * The seed is the number at the end of the URI (…/teslaris-project-914 -> 914) and the type,
 * so the same individual always gets the same cover.
 */
(function () {
    var COVER_PALETTE = ["#94a3b8", "#818cf8", "#6366f1", "#a5b4fc", "#64748b", "#c7d2fe", "#cbd5e1"];
    var SVG_NS = "http://www.w3.org/2000/svg";

    function idFromUri(uri) {
        var match = /(\d+)\/?$/.exec(uri || "");
        return match ? Number(match[1]) : 1;
    }

    function hashSeed(id, type) {
        var seed = Number(id || 1) >>> 0;
        var typeStr = String(type || "");

        for (var index = 0; index < typeStr.length; index++) {
            seed = Math.imul(seed ^ typeStr.charCodeAt(index), 2654435761) >>> 0;
        }

        return seed || 1;
    }

    function mulberry32(seed) {
        return function () {
            seed |= 0;
            seed = seed + 0x6D2B79F5 | 0;
            var t = Math.imul(seed ^ seed >>> 15, 1 | seed);
            t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t;
            return ((t ^ t >>> 14) >>> 0) / 4294967296;
        };
    }

    function mix(min, max, value) {
        return min + (max - min) * value;
    }

    function coverPattern(id, type) {
        var random = mulberry32(hashSeed(id, type));
        var pickColor = function () { return COVER_PALETTE[Math.floor(random() * COVER_PALETTE.length)]; };
        var point = function (x, y) { return x.toFixed(1) + "," + y.toFixed(1); };

        // same order of random() calls as TeslaRIS, so the same id gives the same cover
        return {
            polygons: [
                {
                    points: [point(0, mix(168, 224, random())), point(mix(86, 138, random()), 280), point(0, 280)].join(" "),
                    fill: pickColor(),
                    opacity: mix(0.1, 0.22, random())
                },
                {
                    points: [point(mix(20, 76, random()), 280), point(192, mix(136, 192, random())), point(192, 280)].join(" "),
                    fill: pickColor(),
                    opacity: mix(0.08, 0.18, random())
                },
                {
                    points: [point(mix(84, 132, random()), 280), point(192, mix(186, 232, random())), point(192, 280)].join(" "),
                    fill: pickColor(),
                    opacity: mix(0.07, 0.16, random())
                },
                {
                    points: [point(192, 0), point(192, mix(44, 98, random())), point(mix(76, 142, random()), 0)].join(" "),
                    fill: pickColor(),
                    opacity: mix(0.16, 0.34, random())
                }
            ],
            lines: [
                {
                    x: mix(14, 22, random()),
                    y1: mix(18, 40, random()),
                    y2: mix(238, 260, random()),
                    stroke: pickColor(),
                    opacity: mix(0.1, 0.3, random())
                },
                {
                    x: mix(22, 32, random()),
                    y1: mix(34, 58, random()),
                    y2: mix(216, 246, random()),
                    stroke: pickColor(),
                    opacity: mix(0.2, 0.3, random())
                }
            ]
        };
    }

    function svgElement(name, attrs) {
        var el = document.createElementNS(SVG_NS, name);
        for (var key in attrs) {
            el.setAttribute(key, attrs[key]);
        }
        return el;
    }

    function drawCover(cover) {
        var svg = cover.querySelector("svg.pt-cover-pattern");
        if (!svg || svg.childNodes.length) {
            return;
        }
        var pattern = coverPattern(idFromUri(cover.getAttribute("data-uri")), cover.getAttribute("data-type"));
        pattern.polygons.forEach(function (p) {
            svg.appendChild(svgElement("polygon", { points: p.points, fill: p.fill, opacity: p.opacity }));
        });
        pattern.lines.forEach(function (l) {
            svg.appendChild(svgElement("line", {
                x1: l.x, y1: l.y1, x2: l.x, y2: l.y2,
                stroke: l.stroke, "stroke-width": 0.75, opacity: l.opacity,
                // the svg is stretched to the box, keep the lines thin
                "vector-effect": "non-scaling-stroke"
            }));
        });
    }

    function drawAll() {
        Array.prototype.forEach.call(document.querySelectorAll(".pt-cover"), drawCover);
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", drawAll);
    } else {
        drawAll();
    }
})();
