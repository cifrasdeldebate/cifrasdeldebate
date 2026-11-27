* web_en.do
* English version of the 18 website graphs (same data and blocks as
* web.do, texts in English).
* Output: SVG and PNG in graphs/graficos_web_en/<block>, and SVG in the
* website folder cifrasdeldebate/graficos_en/<block>.

clear all
set more off

include "$code/style.do"
set dp period

global out  "$root/graphs/graficos_web_en"
global site "$root/cifrasdeldebate/graficos_en"

capture mkdir "$out"
capture mkdir "$site"
foreach b in inmigracion vivienda economia servicios fiscalidad {
    capture mkdir "$out/`b'"
    capture mkdir "$site/`b'"
}


*======================================================================
* INMIGRACION
*======================================================================

*----------------------------------------------------------------------
* 1. Immigrations per year, all nationalities.
*    Source: Eurostat migr_imm1ctz (data from INE, Estadistica de
*    Migraciones). The figures are printed by verify.do.
*----------------------------------------------------------------------
clear
input year value
2018  643684
2019  750480
2020  467918
2021  887960
2022 1258894
2023 1250991
2024 1288562
end
replace value = value / 1000000
gen lab = string(value, "%4.2f")

twoway ///
    (bar value year, color("$spain") barwidth(0.7) lwidth(none)) ///
    (scatter value year, $wbar mlabel(lab)), ///
    $wlook $wsize legend(off) ///
    yscale(range(0 1.5)) ylabel(0(0.5)1.5, format(%3.1f) $wylab) ///
    xlabel(2018(1)2024, $wxlab) xtitle("") ytitle("") ///
    title("Arrivals of residents from abroad", $wttl) ///
    subtitle("Millions of immigrations per year, Spanish nationals included", $wsub) ///
    note("Source: INE, Migration Statistics, via Eurostat. Gross inflows, not net migration.", $wnt)
webexp immigration_total inmigracion


*----------------------------------------------------------------------
* 2. Offences of convicted foreigners vs Colau's 0.1 %. FALSE CLAIM.
*    Source: INE, Estadistica de Condenados, table 49050 (Africa,
*    America, Asia and Oceania; EU nationals not published after 2019)
*    https://www.ine.es/jaxiT3/Tabla.htm?t=49050
*----------------------------------------------------------------------
clear
input year value
2013  44601
2014  41726
2015  41953
2016  51344
2017  55130
2018  58964
2019  64270
2020  51819
2021  69486
2022  76690
2023  79788
2024  95570
2025 102522
end
replace value = value / 1000
gen lab = string(value, "%4.0f")

twoway ///
    (bar value year, color("$ochre") barwidth(0.7) lwidth(none)) ///
    (scatter value year if year == 2025, $wbar mlabel(lab)) ///
    (scatteri 7.2 2025, $liar), ///
    text(22 2019 "Colau: 0.1% of 7 million, about 7,200 (dashed line)", ///
        size(medium) color(black) box bcolor(white) lcolor(black) margin(small)) ///
    $wlook $wsize legend(off) ///
    yline(7.2, lpattern(dash) lcolor(black) lwidth(thin)) ///
    yscale(range(0 110)) ylabel(0(20)100, $wylab) ///
    xlabel(2013(2)2025, $wxlab) xtitle("") ytitle("") ///
    title("Offences by convicted non-EU nationals", $wttl) ///
    subtitle("Thousands of offences per year", $wsub) ///
    note("Source: INE, Statistics on Convicted Persons (table 49050). One person may account for several offences.", $wnt)
webexp crime_colau inmigracion


*----------------------------------------------------------------------
* 3. Contribution of immigration to GDP per capita growth.
*    Source: Banco de Espana, Boletin Economico 2025/T2, article 10,
*    table 1 (figures typed in from the article)
*----------------------------------------------------------------------
clear
input x nat birth
1  0.2  0.4
2 -0.9 -0.9
3  0.2  0.5
4  0.4  0.7
end
gen x1 = x - 0.18
gen x2 = x + 0.18
gen l1 = string(nat, "%3.1f")
gen l2 = string(birth, "%3.1f")

twoway ///
    (bar nat x1, color("$ochre") barwidth(0.34) lwidth(none)) ///
    (bar birth x2, color("$purple") barwidth(0.34) lwidth(none)) ///
    (scatter nat x1, $wbar mlabel(l1)) ///
    (scatter birth x2, $wbar mlabel(l2)), ///
    $wlook $wsize ///
    legend(order(1 "By nationality" 2 "By country of birth") ring(0) position(5) cols(1) region(lstyle(none)) size(medium)) ///
    yline(0, lcolor(gs8) lwidth(thin)) ///
    yscale(range(-1 1)) ylabel(-1(0.5)1, format(%3.1f) $wylab) ///
    xlabel(1 "2006-2007" 2 "2008-2013" 3 "2014-2019" 4 "2022-2024", $wxlab notick) ///
    xtitle("") ytitle("") ///
    title("Contribution of the foreign population to GDP per capita", $wttl) ///
    subtitle("Percentage points of average annual growth", $wsub) ///
    note("Source: Banco de España, Economic Bulletin 2025/Q2. In 2022-2024 GDP per capita grew 2.9% a year.", $wnt)
webexp bde_immigration inmigracion


*----------------------------------------------------------------------
* 4. Emigrations of Spanish nationals.
*    Source: Eurostat migr_emi1ctz (data from INE, Estadistica de
*    Migraciones). The figures are printed by verify.do.
*----------------------------------------------------------------------
clear
input year value
2011  55473
2012  57266
2013  73329
2014  80441
2015  94645
2016  89825
2017  86827
2018  79260
2019  76092
2020  65429
2021 155533
2022 141124
2023 126901
2024 137719
end
replace value = value / 1000

twoway ///
    (bar value year, color("$spain") barwidth(0.7) lwidth(none)), ///
    $wlook $wsize legend(off) ///
    yscale(range(0 160)) ylabel(0(40)160, $wylab) ///
    xlabel(2011(2)2023, $wxlab) xtitle("") ytitle("") ///
    title("Spaniards moving abroad", $wttl) ///
    subtitle("Thousands of emigrations per year", $wsub) ///
    note("Source: INE via Eurostat. Total 2011-2024: 1.32 million departures (returns not deducted).", $wnt)
webexp emigration_spanish inmigracion


*======================================================================
* VIVIENDA
*======================================================================

*----------------------------------------------------------------------
* 5. House prices, 2018 = 100. FALSE CLAIMS (Feijoo +76 %, Abascal +74 %).
*    Source: INE, Housing Price Index, table 80271 (ipv.dta, ine.do)
*----------------------------------------------------------------------
use "$ine/ipv.dta", clear
capture drop lab*
keep year value
sort year
summarize value if year == 2018, meanonly
gen idx = 100 * value / r(mean)
gen lab = "Data: +" + string(idx[_N] - 100, "%3.0f") + "%" if _n == _N

twoway ///
    (line idx year, lcolor("$spain") lwidth(thick)) ///
    (scatter idx year if _n == _N, msymbol(O) mcolor("$spain") mlabel(lab) mlabsize(medium) mlabcolor("$spain") mlabposition(4)) ///
    (scatteri 176 2025 "Feijóo: +76%", $liar mlabposition(10)) ///
    (scatteri 174 2025 "Abascal: +74%", $liar mlabposition(8)), ///
    $wlook $wsize legend(off) ///
    yline(100, lcolor(gs10) lwidth(thin)) ///
    yscale(range(60 190)) ylabel(60(20)180, $wylab) ///
    xscale(range(2007 2026)) xlabel(2008(2)2024, $wxlab) xtitle("") ytitle("") ///
    title("House purchase prices", $wttl) ///
    subtitle("Index, 2018 = 100", $wsub) ///
    note("Source: INE, House Price Index (annual average). Last full year: 2025.", $wnt)
webexp house_prices vivienda


*----------------------------------------------------------------------
* 6. Rents, June 2018 = 100. FALSE CLAIMS (Feijoo +45 %, Abascal +50 %).
*    Source: Eurostat prc_hicp_midx, actual rentals CP041
*    (hicp_items.dta, eurostat.do)
*----------------------------------------------------------------------
use "$eurostat/hicp_items.dta", clear
capture drop lab*
keep if coicop == "CP041"
keep t index
sort t
summarize t, meanonly
local tlast = r(max)
gen lab = "Data: +" + string(index - 100, "%3.0f") + "%" if t == `tlast'

twoway ///
    (line index t, lcolor("$spain") lwidth(thick)) ///
    (scatter index t if t == `tlast', msymbol(O) mcolor("$spain") mlabel(lab) mlabsize(medium) mlabcolor("$spain") mlabposition(4)) ///
    (scatteri 150 `tlast' "Abascal: +50%", $liar mlabposition(10)) ///
    (scatteri 145 `tlast' "Feijóo: +45%", $liar mlabposition(8)), ///
    $wlook $wsize legend(off) ///
    yline(100, lcolor(gs10) lwidth(thin)) ///
    yscale(range(95 155)) ylabel(100(10)150, $wylab) ///
    xscale(range(`=tm(2018m6)' `=`tlast' + 6')) ///
    xlabel(`=tm(2019m1)'(12)`=tm(2025m1)', format(%tmCCYY) $wxlab) xtitle("") ytitle("") ///
    title("Rents", $wttl) ///
    subtitle("Index, June 2018 = 100", $wsub) ///
    note("Source: Eurostat, harmonised CPI (actual rentals). Measures existing rents.", $wnt)
webexp rent_prices vivienda


*----------------------------------------------------------------------
* 7. Evictions per day.
*    Source: CGPJ (General Council of the Judiciary), judicial
*    statistics, evictions carried out ("lanzamientos practicados").
*    Yearly total divided by the number of days.
*----------------------------------------------------------------------
clear
input year value
2013 184.1
2014 186.6
2015 184.5
2016 172.2
2017 166.4
2018 163.5
2019 148.0
2020  80.3
2021 113.3
2022 104.8
2023  73.0
2024  72.9
2025  67.2
end
gen lab = string(value, "%3.0f")

twoway ///
    (bar value year, color("$spain") barwidth(0.7) lwidth(none)) ///
    (scatter value year, $wbar mlabel(lab)), ///
    $wlook $wsize legend(off) ///
    yscale(range(0 200)) ylabel(0(50)200, $wylab) ///
    xlabel(2013(2)2025, $wxlab) xtitle("") ytitle("") ///
    title("Evictions per day", $wttl) ///
    subtitle("Evictions carried out per day, yearly average", $wsub) ///
    note("Source: CGPJ. Average between July 2018 and June 2026: 94 a day.", $wnt)
webexp evictions_day vivienda


*----------------------------------------------------------------------
* 8. Free-market dwellings completed.
*    Source: Ministry of Housing (MIVAU), dataset VDP005
*----------------------------------------------------------------------
clear
input year value
2012 80083
2013 43230
2014 35382
2015 41541
2016 37512
2017 49336
2018 58853
2019 71562
2020 77531
2021 84091
2022 79935
2023 80473
2024 86609
2025 80792
end
replace value = value / 1000
gen lab = string(value, "%3.0f")

twoway ///
    (bar value year, color("$spain") barwidth(0.7) lwidth(none)) ///
    (scatter value year, $wbar mlabel(lab)), ///
    $wlook $wsize legend(off) ///
    yscale(range(0 100)) ylabel(0(25)100, $wylab) ///
    xlabel(2012(2)2024, $wxlab) xtitle("") ytitle("") ///
    title("Homes completed", $wttl) ///
    subtitle("Thousands of private-market homes per year", $wsub) ///
    note("Source: Ministry of Housing. Excludes subsidised housing.", $wnt)
webexp housing_completed vivienda


*======================================================================
* ECONOMIA
*======================================================================

*----------------------------------------------------------------------
* 9. GDP growth in 2025.
*    Source: Eurostat nama_10_gdp. The figures are printed by verify.do.
*----------------------------------------------------------------------
clear
input order str10 name value
5 "Spain"   2.6
4 "EU-27"   1.4
3 "France"  0.8
2 "Italy"   0.6
1 "Germany" 0.2
end
gen lab = string(value, "%3.1f") + "%"

twoway ///
    (bar value order if name == "Spain", horizontal color("$spain") barwidth(0.6) lwidth(none)) ///
    (bar value order if name == "EU-27", horizontal color("$europe") barwidth(0.6) lwidth(none)) ///
    (bar value order if !inlist(name, "Spain", "EU-27"), horizontal color("$other") barwidth(0.6) lwidth(none)) ///
    (scatter order value, $wend mlabel(lab) mlabcolor(gs4)), ///
    $wlook $wsize legend(off) ///
    xscale(range(0 3)) xlabel(0(1)3, $wylab) ///
    ylabel(1 "Germany" 2 "Italy" 3 "France" 4 "EU-27" 5 "Spain", angle(0) labsize(medium) labcolor(gs5) noticks nogrid) ///
    xtitle("") ytitle("") ///
    title("GDP growth in 2025", $wttl) ///
    subtitle("%", $wsub) ///
    note("Source: Eurostat (nama_10_gdp).", $wnt)
webexp gdp_2025 economia


*----------------------------------------------------------------------
* 10. Employed persons, total and women. Source: epa_employed_sex.dta
*     (INE, Labour Force Survey, table 65109; ine.do)
*----------------------------------------------------------------------
use "$ine/epa_employed_sex.dta", clear
capture drop lab*
keep if inlist(sex, "Ambos sexos", "Mujeres")
replace value = value / 1000
sort sex t
summarize t, meanonly
local tlast = r(max)
gen lab = "Total" if sex == "Ambos sexos"
replace lab = "Women" if sex == "Mujeres"
gen lab2 = lab + ": " + string(value, "%4.1f")

twoway ///
    (line value t if sex == "Ambos sexos", lcolor("$spain") lwidth(thick)) ///
    (line value t if sex == "Mujeres", lcolor("$ochre") lwidth(thick)) ///
    (scatter value t if sex == "Ambos sexos" & t == `tlast', $wend mlabel(lab2) mlabcolor("$spain")) ///
    (scatter value t if sex == "Mujeres" & t == `tlast', $wend mlabel(lab2) mlabcolor("$ochre")), ///
    $wlook $wsize legend(off) ///
    yscale(range(0 25)) ylabel(0(5)25, $wylab) ///
    xscale(range(`=tq(2002q1)' `=`tlast' + 20')) ///
    xlabel(`=tq(2004q1)'(16)`=tq(2024q1)', format(%tqCCYY) $wxlab) xtitle("") ytitle("") ///
    title("People in employment", $wttl) ///
    subtitle("Millions", $wsub) ///
    note("Source: INE, Labour Force Survey.", $wnt)
webexp employed economia


*----------------------------------------------------------------------
* 11. CPI inflation.
*     Source: INE, Consumer Price Index, table 79181 (cpi.dta, ine.do)
*----------------------------------------------------------------------
use "$ine/cpi.dta", clear
capture drop lab*
keep t value
sort t
summarize t, meanonly
local tlast = r(max)
gen lab = string(value, "%3.1f") + "%" if t == `tlast'

twoway ///
    (line value t, lcolor("$spain") lwidth(thick)) ///
    (scatter value t if t == `tlast', $wend mlabel(lab) mlabcolor("$spain")), ///
    $wlook $wsize legend(off) ///
    yline(0, lcolor(gs10) lwidth(thin)) ///
    yscale(range(-2 12)) ylabel(-2(2)12, $wylab) ///
    xscale(range(`=tm(2018m1)' `=`tlast' + 8')) ///
    xlabel(`=tm(2018m1)'(12)`=tm(2026m1)', format(%tmCCYY) $wxlab) xtitle("") ytitle("") ///
    title("Inflation", $wttl) ///
    subtitle("CPI, annual change in %", $wsub) ///
    note("Source: INE, Consumer Price Index.", $wnt)
webexp inflation economia


*----------------------------------------------------------------------
* 12. Minimum wage in 14 payments.
*     Source: Eurostat earn_mw_cur (value in 12 payments x 12 / 14).
*     The figures are printed by verify.do.
*----------------------------------------------------------------------
clear
input year value
2018  736
2019  900
2020  950
2021  950
2022 1000
2023 1080
2024 1134
2025 1184
2026 1221
end
gen lab = string(value, "%5.0fc")

twoway ///
    (bar value year, color("$spain") barwidth(0.7) lwidth(none)) ///
    (scatter value year, $wbar mlabel(lab)), ///
    $wlook $wsize legend(off) ///
    yscale(range(0 1400)) ylabel(0(400)1200, format(%5.0fc) $wylab) ///
    xlabel(2018(1)2026, $wxlab) xtitle("") ytitle("") ///
    title("Minimum wage", $wttl) ///
    subtitle("Euros per month, over 14 payments", $wsub) ///
    note("Source: Eurostat (earn_mw_cur). 2018-2026: +66%.", $wnt)
webexp minimum_wage economia


*======================================================================
* SERVICIOS
*======================================================================

*----------------------------------------------------------------------
* 13. Welfare spending (health + education + social protection).
*     FALSE CLAIM (Sanchez: "casi el doble").
*     Source: Eurostat gov_10a_exp (GF07 + GF09 + GF10). The figures
*     are printed by verify.do.
*----------------------------------------------------------------------
clear
input year value
2000 141958
2001 150732
2002 163243
2003 175749
2004 191817
2005 207135
2006 223820
2007 242701
2008 267519
2009 295405
2010 299368
2011 297226
2012 291776
2013 290817
2014 291397
2015 296060
2016 302420
2017 309610
2018 323380
2019 342702
2020 384993
2021 393097
2022 404107
2023 438489
2024 466336
end
replace value = value / 1000
gen lab = "Data: +44% since 2018" if year == 2024

twoway ///
    (line value year, lcolor("$spain") lwidth(thick)) ///
    (scatter value year if year == 2024, msymbol(O) mcolor("$spain") mlabel(lab) mlabsize(medium) mlabcolor("$spain") mlabposition(4)) ///
    (scatteri 646.76 2024 "Sánchez: almost double", $liar mlabposition(10)), ///
    $wlook $wsize legend(off) ///
    yscale(range(0 700)) ylabel(0(100)700, $wylab) ///
    xscale(range(2000 2027)) xlabel(2000(4)2024, $wxlab) xtitle("") ytitle("") ///
    title("Public spending on the welfare state", $wttl) ///
    subtitle("Health, education and social protection, billions of euros", $wsub) ///
    note("Source: Eurostat (gov_10a_exp). The diamond marks twice the 2018 spending.", $wnt)
webexp welfare_spending servicios


*----------------------------------------------------------------------
* 14. Health and old-age pensions spending.
*     Source: Eurostat gov_10a_exp (expenditure_meur.dta, eurostat.do)
*----------------------------------------------------------------------
use "$eurostat/expenditure_meur.dta", clear
capture drop lab*
keep if inlist(cofog99, "GF07", "GF1002")
replace obs_value = obs_value / 1000
gen lab = "Health" if cofog99 == "GF07"
replace lab = "Old-age pensions" if cofog99 == "GF1002"
summarize year, meanonly
local ylast = r(max)

twoway ///
    (line obs_value year if cofog99 == "GF1002", lcolor("$spain") lwidth(thick)) ///
    (line obs_value year if cofog99 == "GF07", lcolor("$ochre") lwidth(thick)) ///
    (scatter obs_value year if cofog99 == "GF1002" & year == `ylast', $wend mlabel(lab) mlabcolor("$spain")) ///
    (scatter obs_value year if cofog99 == "GF07" & year == `ylast', $wend mlabel(lab) mlabcolor("$ochre")), ///
    $wlook $wsize legend(off) ///
    yscale(range(0 175)) ylabel(0(25)175, $wylab) ///
    xscale(range(1995 2031)) xlabel(1995(5)2020, $wxlab) xtitle("") ytitle("") ///
    title("Spending on old-age pensions and health", $wttl) ///
    subtitle("Billions of euros", $wsub) ///
    note("Source: Eurostat (gov_10a_exp). In 2024: pensions €165,050M, health €102,942M.", $wnt)
webexp health_pensions servicios


*----------------------------------------------------------------------
* 15. Scholarship holders per academic year.
*     Source: Ministry of Education, Estadistica de Becas y Ayudas al
*     Estudio (EDUCAbase)
*----------------------------------------------------------------------
clear
input x value
1 2376310
2 2446568
3 2616818
4 2721515
5 2815936
6 2988387
7 3082328
end
replace value = value / 1000000
gen lab = string(value, "%3.1f")

twoway ///
    (bar value x, color("$spain") barwidth(0.7) lwidth(none)) ///
    (scatter value x, $wbar mlabel(lab)), ///
    $wlook $wsize legend(off) ///
    yscale(range(0 3.5)) ylabel(0(1)3, $wylab) ///
    xlabel(1 "18-19" 2 "19-20" 3 "20-21" 4 "21-22" 5 "22-23" 6 "23-24" 7 "24-25", $wxlab notick) ///
    xtitle("") ytitle("") ///
    title("Students with scholarships", $wttl) ///
    subtitle("Millions of scholarship holders per academic year", $wsub) ///
    note("Source: Ministry of Education, Statistics on Scholarships and Study Grants.", $wnt)
webexp scholarships_web servicios


*======================================================================
* FISCALIDAD
*======================================================================

*----------------------------------------------------------------------
* 16. Tax burden, Spain and EU-27.
*     Source: Eurostat gov_10a_taxag (tax_burden.dta, eurostat.do)
*----------------------------------------------------------------------
use "$eurostat/tax_burden.dta", clear
capture drop lab*
summarize year, meanonly
local ylast = r(max)
gen lab = "Spain" if geo == "ES"
replace lab = "EU-27" if geo == "EU27_2020"

twoway ///
    (line obs_value year if geo == "EU27_2020", lcolor("$europe") lwidth(thick)) ///
    (line obs_value year if geo == "ES", lcolor("$spain") lwidth(thick)) ///
    (scatter obs_value year if geo == "EU27_2020" & year == `ylast', $wend mlabel(lab) mlabcolor("$europe")) ///
    (scatter obs_value year if geo == "ES" & year == `ylast', $wend mlabel(lab) mlabcolor("$spain")), ///
    $wlook $wsize legend(off) ///
    yscale(range(30 44)) ylabel(30(2)44, $wylab) ///
    xscale(range(1995 2030)) xlabel(1995(5)2025, $wxlab) xtitle("") ytitle("") ///
    title("Tax burden", $wttl) ///
    subtitle("Taxes and social contributions, % of GDP", $wsub) ///
    note("Source: Eurostat (gov_10a_taxag).", $wnt)
webexp tax_burden_web fiscalidad


*----------------------------------------------------------------------
* 17. Wealth concentration.
*     Source: Banco de Espana, EFF (eff_concentration.dta, bde.do)
*----------------------------------------------------------------------
use "$bde/eff_concentration.dta", clear
capture drop lab*
summarize year, meanonly
local ylast = r(max)
gen lab10 = "Richest 10%" if year == `ylast'
gen lab5  = "Richest 5%" if year == `ylast'
gen lab1  = "Richest 1%" if year == `ylast'

twoway ///
    (connected top10 year, lcolor("$spain") mcolor("$spain") lwidth(thick) msize(small)) ///
    (connected top5 year, lcolor("$ochre") mcolor("$ochre") lwidth(thick) msize(small)) ///
    (connected top1 year, lcolor("$purple") mcolor("$purple") lwidth(thick) msize(small)) ///
    (scatter top10 year if year == `ylast', $wend mlabel(lab10) mlabcolor("$spain")) ///
    (scatter top5 year if year == `ylast', $wend mlabel(lab5) mlabcolor("$ochre")) ///
    (scatter top1 year if year == `ylast', $wend mlabel(lab1) mlabcolor("$purple")), ///
    $wlook $wsize legend(off) ///
    yscale(range(0 60)) ylabel(0(10)60, $wylab) ///
    xscale(range(2002 2030)) xlabel(2002 2008 2014 2020 2024, $wxlab) xtitle("") ytitle("") ///
    title("How much wealth do the richest hold?", $wttl) ///
    subtitle("% of total net wealth", $wsub) ///
    note("Source: Banco de España, Survey of Household Finances. Latest data: 2024.", $wnt)
webexp wealth_top fiscalidad


*----------------------------------------------------------------------
* 18. Public revenue in euros of 2025.
*     Source: Eurostat gov_10a_main and prc_hicp_aind (revenue.dta,
*     eurostat.do)
*----------------------------------------------------------------------
use "$eurostat/revenue.dta", clear
capture drop lab*
keep if unit == "MIO_EUR" & real < .
replace real = real / 1000
summarize year, meanonly
local ylast = r(max)
gen lab = string(real, "%4.0f") if year == `ylast'

twoway ///
    (line real year, lcolor("$spain") lwidth(thick)) ///
    (scatter real year if year == `ylast', $wend mlabel(lab) mlabcolor("$spain")), ///
    $wlook $wsize legend(off) ///
    yscale(range(300 800)) ylabel(300(100)800, $wylab) ///
    xscale(range(1996 2028)) xlabel(1996(4)2024, $wxlab) xtitle("") ytitle("") ///
    title("Public revenue", $wttl) ///
    subtitle("Billions of 2025 euros", $wsub) ///
    note("Source: Eurostat (gov_10a_main), deflated with the harmonised CPI.", $wnt)
webexp revenue_real fiscalidad
