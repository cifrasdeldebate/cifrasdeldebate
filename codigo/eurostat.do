* eurostat.do
* Downloads from Eurostat the series used in the website graphs and
* saves them as .dta in $eurostat.
* Source: Eurostat dissemination API (SDMX 2.1), no key needed.
* https://ec.europa.eu/eurostat/web/user-guides/data-browser/api-data-access
* Each dataset code can be looked up at
* https://ec.europa.eu/eurostat/databrowser/view/<code>/default/table

clear all
set more off

global api "https://ec.europa.eu/eurostat/api/dissemination/sdmx/2.1/data"


*----------------------------------------------------------------------
* 1. HICP sub-indices for Spain, monthly, rebased to June 2018 = 100
*    CP01 food, CP041 actual rentals, CP0451 electricity
*    Dataset: prc_hicp_midx (HICP, monthly index)
*    Claims: Abascal 26:47, Feijoo 20:06 and 47:03
*----------------------------------------------------------------------
import delimited "$api/prc_hicp_midx/M..CP01+CP041+CP0451.ES?format=SDMX-CSV", clear

* keep one index unit (the first one returned that starts with "I")
levelsof unit if substr(unit, 1, 1) == "I", local(units)
local u : word 1 of `units'
keep if unit == "`u'"

gen t = monthly(time_period, "YM")
format t %tm
keep if t >= tm(2018m6)
keep coicop t obs_value

* rebase: June 2018 = 100
bysort coicop (t): gen base = obs_value[1]
gen index = 100 * obs_value / base

save "$eurostat/hicp_items.dta", replace


*----------------------------------------------------------------------
* 2. Tax burden: taxes and social contributions, % of GDP
*    Spain and EU-27, annual
*    Dataset: gov_10a_taxag (main national accounts tax aggregates)
*    Claim: Feijoo 47:42
*----------------------------------------------------------------------
import delimited "$api/gov_10a_taxag/A.PC_GDP.S13_S212.D2_D5_D91_D61_M_D995.ES+EU27_2020?format=SDMX-CSV", clear

rename time_period year
keep geo year obs_value

save "$eurostat/tax_burden.dta", replace


*----------------------------------------------------------------------
* 3. Public spending on health (GF07) and old-age pensions (GF1002),
*    million euro, Spain, annual
*    Dataset: gov_10a_exp (government expenditure by function, COFOG)
*    Claims: Sanchez 45:21
*----------------------------------------------------------------------
import delimited "$api/gov_10a_exp/A.MIO_EUR.S13.GF07+GF1002.TE.ES?format=SDMX-CSV", clear

rename time_period year
keep cofog99 year obs_value

save "$eurostat/expenditure_meur.dta", replace


*----------------------------------------------------------------------
* 4. Total public revenue, Spain, annual, in current euros and in
*    euros of 2025 (deflated with the HICP annual average index)
*    Datasets: gov_10a_main (revenue), prc_hicp_aind (HICP, annual)
*    Claim: Abascal 1:08:32
*----------------------------------------------------------------------
import delimited "$api/prc_hicp_aind/A.INX_A_AVG.CP00.ES?format=SDMX-CSV", clear

rename time_period year
rename obs_value hicp
keep year hicp
tempfile hicp
save `hicp'

import delimited "$api/gov_10a_main/A.MIO_EUR+PC_GDP.S13.TR.ES?format=SDMX-CSV", clear

rename time_period year
keep unit year obs_value

merge m:1 year using `hicp', keep(master match) nogenerate

summarize hicp if year == 2025, meanonly
gen real = obs_value * r(mean) / hicp if unit == "MIO_EUR"

save "$eurostat/revenue.dta", replace
