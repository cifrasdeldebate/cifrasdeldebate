* ine.do
* Downloads from INE the series used in the website graphs and saves
* them as .dta in $ine.
* Source: INEbase, CSV file of each table (separated by ";"), no key
* needed. The table id is the number after "t=" in
* https://www.ine.es/jaxiT3/Tabla.htm?t=XXXXX
* Each block: download -> name columns -> keep the series -> numbers.

clear all
set more off

global api "https://www.ine.es/jaxiT3/files/t/es/csv_bdsc"


*----------------------------------------------------------------------
* 1. Housing Price Index (IPV), national, general index, annual
*    average. Index 2025 = 100.
*    Table 80271: https://www.ine.es/jaxiT3/Tabla.htm?t=80271
*    Claims: Abascal 26:47, Feijoo 20:06
*----------------------------------------------------------------------
import delimited "$api/80271.csv", delimiter(";") varnames(nonames) ///
    encoding("utf-8") stringcols(_all) clear

drop in 1
rename (v1 v2 v3 v4 v5) (area type measure period value)

keep if area == "Nacional"
keep if type == "General"
keep if measure == "Media anual"

destring value, replace ignore(".") dpcomma
gen year = real(period)
keep year value
sort year

save "$ine/ipv.dta", replace


*----------------------------------------------------------------------
* 2. Consumer Price Index (CPI), general index, annual rate, monthly,
*    from 2018. Base 2025.
*    Table 79181: https://www.ine.es/jaxiT3/Tabla.htm?t=79181
*    Claim: Sanchez 49:30
*----------------------------------------------------------------------
import delimited "$api/79181.csv", delimiter(";") varnames(nonames) ///
    encoding("utf-8") stringcols(_all) clear

drop in 1
rename (v1 v2 v3 v4) (group measure period value)

keep if group == "Índice general"
keep if measure == "Variación anual"

destring value, replace ignore(".") dpcomma
gen t = monthly(period, "YM")
format t %tm
keep if t >= tm(2018m1)
keep t value
sort t

save "$ine/cpi.dta", replace


*----------------------------------------------------------------------
* 3. Labour Force Survey (EPA): employed persons by sex, all ages,
*    thousands, quarterly
*    Table 65109: https://www.ine.es/jaxiT3/Tabla.htm?t=65109
*    Claims: Sanchez 44:43 and 57:01, Colau 42:30
*----------------------------------------------------------------------
import delimited "$api/65109.csv", delimiter(";") varnames(nonames) ///
    encoding("utf-8") stringcols(_all) clear

drop in 1
rename (v1 v2 v3 v4 v5) (age sex unit period value)

keep if age == "Total"
keep if unit == "Valor absoluto"

destring value, replace ignore(".") dpcomma
gen t = quarterly(subinstr(period, "T", "q", 1), "YQ")
format t %tq
keep sex t value
sort sex t

save "$ine/epa_employed_sex.dta", replace
