* style.do
* Common style for the website graphs: colours, text sizes and the
* program that exports each graph. Included by web.do and web_en.do.

set scheme s1color
set dp comma
graph set window fontface "Helvetica"
graph set svg fontface "Helvetica"


*----------------------------------------------------------------------
* Colours
*----------------------------------------------------------------------
global spain   "128 0 32"      // garnet: Spain
global europe  "31 78 140"     // blue: EU-27
global other   "165 165 165"   // grey: other countries
global ochre   "204 133 0"     // second series
global purple  "106 61 154"    // third series


*----------------------------------------------------------------------
* Graph options
*----------------------------------------------------------------------
global wlook graphregion(color(white) margin(l+2 r+16 t+2 b+2)) plotregion(color(white) lstyle(none) margin(0 0 0 6)) yscale(noline) xscale(lcolor(gs10))
global wsize "xsize(8) ysize(5.5)"
global wylab "angle(0) labsize(medium) labcolor(gs5) glcolor(gs15) glwidth(vthin) nogextend"
global wxlab "labsize(medium) labcolor(gs5) nogrid tlcolor(gs10)"
global wttl  "size(large) color(black) position(11) justification(left) span"
global wsub  "size(medsmall) color(gs6) position(11) justification(left) span"
global wnt   "size(small) color(gs8) position(7) justification(left) span"

* label at the end of a line
global wend  "msymbol(none) mlabsize(medium) mlabposition(3) mlabgap(1)"

* label on top of a bar
global wbar  "msymbol(none) mlabsize(medium) mlabposition(12) mlabgap(0.5) mlabcolor(gs4)"

* black diamond with what a candidate said (only for false claims)
global liar  "msymbol(D) msize(medlarge) mcolor(black) mlabsize(medium) mlabcolor(black) mlabgap(1.5)"


*----------------------------------------------------------------------
* Export a graph as SVG and PNG to $out/<block>, and as SVG to the
* website folder $site/<block>
*----------------------------------------------------------------------
capture program drop webexp
program define webexp
    args name block
    graph export "$out/`block'/`name'.svg", replace
    graph export "$out/`block'/`name'.png", width(1600) replace
    graph export "$site/`block'/`name'.svg", replace
end
