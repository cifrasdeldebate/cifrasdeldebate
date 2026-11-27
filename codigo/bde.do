* bde.do
* Banco de España, Survey of Household Finances (Encuesta Financiera de
* las Familias, EFF): share of total net wealth held by the richest 1%,
* 5% and 10% of households. Saves eff_concentration.dta in $bde.
* Source: Banco de España, EFF results tables, series
* EFF_A00_CTOP1_TOT, EFF_A00_CTOP5_TOT and EFF_A00_CTOP10_TOT.
* The Banco de España has no open API for these tables: the file was
* downloaded by hand from its statistics website and saved as
* $bde/eff_data.xlsx.
* Claim: Colau 43:36 (the top 1% holds 26% of wealth)

clear all
set more off

import excel using "$bde/eff_data.xlsx", sheet("Datos - formato vertical") ///
    cellrange(A19:D27) clear

rename (A B C D) (year top1 top10 top5)
destring year top1 top10 top5, replace
sort year

save "$bde/eff_concentration.dta", replace
