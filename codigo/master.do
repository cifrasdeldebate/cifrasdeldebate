* master.do
* Runs the whole project in order: download the official data, print
* the figures used for each verdict, and draw the website graphs.
*
*   1. eurostat.do   Eurostat API: prices, public spending, taxes, revenue
*   2. ine.do        INE API: house prices, CPI, employment
*   3. bde.do        Banco de España: wealth concentration (EFF)
*   4. verify.do     prints the official figures behind each verdict
*   5. web.do        18 website graphs, in Spanish
*   6. web_en.do     the same 18 graphs, in English
*
* Only the folder below needs to be changed. To run a single do-file,
* run this block of globals first.

clear all
set more off

global root "/Users/usuario/Downloads/elecciones"

global code     "$root/code"
global eurostat "$root/graphs/eurostat"
global ine      "$root/graphs/ine"
global bde      "$root/graphs/bde"

capture mkdir "$root/graphs"
capture mkdir "$eurostat"
capture mkdir "$ine"
capture mkdir "$bde"

do "$code/eurostat.do"
do "$code/ine.do"
do "$code/bde.do"
do "$code/verify.do"
do "$code/web.do"
do "$code/web_en.do"
