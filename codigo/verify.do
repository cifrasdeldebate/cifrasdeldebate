* verify.do
* Prints the official figures used to rate each claim, from the .dta
* saved by eurostat.do and ine.do and from a few extra Eurostat series.
* The claim numbers are the ids of the verdict table on the website.
* Each block runs on its own: if one fails, the others still run.
* Output: verify.log in $root/graphs.
*
* Figures from sources without an API (CGPJ, Ministry of Housing,
* Cadastre, Ministry of the Interior, Social Security, Tax Agency,
* Banco de España, etc.) are not here: their source is given next to
* each claim on the website.

clear all
set more off
capture log close
log using "$root/graphs/verify.log", text replace

global api "https://ec.europa.eu/eurostat/api/dissemination/sdmx/2.1/data"


*----------------------------------------------------------------------
* Claims 5 and 49. House prices: change between 2018 and 2025
* (INE, Housing Price Index, annual average, table 80271)
*----------------------------------------------------------------------
capture noisily {
    use "$ine/ipv.dta", clear
    summarize value if year == 2018, meanonly
    local a = r(mean)
    summarize value if year == 2025, meanonly
    local b = r(mean)
    display "House prices 2018-2025: " %5.1f 100 * (`b' / `a' - 1) " %"
}


*----------------------------------------------------------------------
* Claims 5, 50 and 59. Rents, food and electricity: change between
* June 2018 and the latest month (Eurostat HICP, prc_hicp_midx)
*----------------------------------------------------------------------
capture noisily {
    use "$eurostat/hicp_items.dta", clear
    bysort coicop (t): keep if _n == _N
    gen change = index - 100
    list coicop t change, noobs
}


*----------------------------------------------------------------------
* Claim 30. CPI inflation, monthly annual rate in 2026
* (INE, table 79181)
*----------------------------------------------------------------------
capture noisily {
    use "$ine/cpi.dta", clear
    list t value if t >= tm(2026m1), noobs sep(0)
}


*----------------------------------------------------------------------
* Claim 58. Months with inflation in Spain above the euro area
* (Eurostat HICP annual rate, prc_hicp_manr)
*----------------------------------------------------------------------
capture noisily {
    import delimited "$api/prc_hicp_manr/M.RCH_A.CP00.ES+EA?format=SDMX-CSV&startPeriod=2024-01", clear
    keep geo time_period obs_value
    reshape wide obs_value, i(time_period) j(geo) string
    gen above = obs_valueES > obs_valueEA
    list time_period obs_valueES obs_valueEA above, noobs sep(0)
}


*----------------------------------------------------------------------
* Claims 26 and 33. GDP and employment growth in 2025: Spain,
* Germany, France, Italy and EU-27 (Eurostat nama_10_gdp, nama_10_pe)
*----------------------------------------------------------------------
capture noisily {
    import delimited "$api/nama_10_gdp/A.CLV_PCH_PRE.B1GQ.ES+DE+FR+IT+EU27_2020?format=SDMX-CSV&startPeriod=2025", clear
    display "GDP growth 2025 (%)"
    list geo time_period obs_value, noobs sep(0)
}
capture noisily {
    import delimited "$api/nama_10_pe/A.PCH_PRE_PER.EMP_DC.ES+DE+FR+IT+EU27_2020?format=SDMX-CSV&startPeriod=2025", clear
    display "Employment growth 2025 (%)"
    list geo time_period obs_value, noobs sep(0)
}


*----------------------------------------------------------------------
* Claims 27, 34 and 75. Employed persons, thousands: end of 2019 and
* latest quarter (INE, EPA, table 65109)
*----------------------------------------------------------------------
capture noisily {
    use "$ine/epa_employed_sex.dta", clear
    summarize t, meanonly
    list sex t value if t == tq(2019q4) | t == r(max), noobs sep(0)
}


*----------------------------------------------------------------------
* Claim 35. Gender pay gap, unadjusted (Eurostat sdg_05_20)
*----------------------------------------------------------------------
capture noisily {
    import delimited "$api/sdg_05_20?format=SDMX-CSV", clear
    keep if inlist(geo, "ES", "EU27_2020")
    list geo time_period obs_value if time_period >= 2018, noobs sep(0)
}


*----------------------------------------------------------------------
* Claim 29. Real disposable income of households per head, index
* 2008 = 100: Spain and Italy (Eurostat tepsr_wc310)
*----------------------------------------------------------------------
capture noisily {
    import delimited "$api/tepsr_wc310?format=SDMX-CSV", clear
    keep if inlist(geo, "ES", "IT")
    list geo time_period obs_value if time_period >= 2017, noobs sep(0)
}


*----------------------------------------------------------------------
* Claims 28, 37 and 47. Public spending by function, million euro:
* old-age pensions (GF1002), health (GF07), education (GF09) and
* social protection (GF10) (Eurostat gov_10a_exp)
*----------------------------------------------------------------------
capture noisily {
    import delimited "$api/gov_10a_exp/A.MIO_EUR.S13.GF07+GF09+GF10+GF1002.TE.ES?format=SDMX-CSV&startPeriod=2010", clear
    keep cofog99 time_period obs_value
    reshape wide obs_value, i(time_period) j(cofog99) string
    gen health_educ = obs_valueGF07 + obs_valueGF09
    gen welfare = obs_valueGF07 + obs_valueGF09 + obs_valueGF10
    list time_period obs_valueGF1002 obs_valueGF07 health_educ welfare, noobs sep(0)
}


*----------------------------------------------------------------------
* Claim 60. Tax burden, % of GDP, Spain and EU-27 (Eurostat
* gov_10a_taxag)
*----------------------------------------------------------------------
capture noisily {
    use "$eurostat/tax_burden.dta", clear
    list geo year obs_value if year >= 2018, noobs sep(0)
}


*----------------------------------------------------------------------
* Claim 11. Public revenue in euros of 2025: the five highest years
* (Eurostat gov_10a_main, deflated with prc_hicp_aind)
*----------------------------------------------------------------------
capture noisily {
    use "$eurostat/revenue.dta", clear
    keep if unit == "MIO_EUR"
    gsort -real
    list year obs_value real in 1/5, noobs
}


*----------------------------------------------------------------------
* Claims 2, 4 and 15. Immigrations to Spain per year, all
* nationalities (Eurostat migr_imm1ctz, data from INE)
*----------------------------------------------------------------------
capture noisily {
    import delimited "$api/migr_imm1ctz/A.TOTAL.COMPLET.TOTAL.NR.T.ES?format=SDMX-CSV&startPeriod=2018", clear
    sort time_period
    list time_period obs_value, noobs sep(0)
}


*----------------------------------------------------------------------
* Claim 10. Emigrations of Spanish nationals since 2011
* (Eurostat migr_emi1ctz, data from INE)
*----------------------------------------------------------------------
capture noisily {
    import delimited "$api/migr_emi1ctz/A.NAT.COMPLET.TOTAL.NR.T.ES?format=SDMX-CSV&startPeriod=2011", clear
    sort time_period
    list time_period obs_value, noobs sep(0)
    summarize obs_value
    display "Emigrations of Spanish nationals, total: " %12.0fc r(sum)
}


*----------------------------------------------------------------------
* Claims 31 and 76. Minimum wage, euros per month in 12 payments and
* converted to 14 payments (Eurostat earn_mw_cur)
*----------------------------------------------------------------------
capture noisily {
    import delimited "$api/earn_mw_cur/S.EUR.ES?format=SDMX-CSV&startPeriod=2018-S1", clear
    sort time_period
    gen fourteen = obs_value * 12 / 14
    list time_period obs_value fourteen, noobs sep(0)
}

log close
