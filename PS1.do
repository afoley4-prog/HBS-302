/*Problem Set #1 — From Raw to Ready*/

/*Author: Ava Foley*/

/*Purpose: Import and clean data for merge and analysis*/

/*input files and data sources: 

Census Bureau American Community Survey Population, Household, Employment, and Income DATA: "https://drive.google.com/uc?export=download&id=1JciLzDV5aEtgUik3k8WruowhVrW8ayzU"
source:https://data.census.gov/table/ACSSPP1Y2023.S0201?q=employment+by+gender&t=Employment:Employment+and+Labor+Force+Status:Industry:Occupation&g=010XX00US,$0400000&moe=false&tp=false&tableFilters=ag-Grid-AutoColumn~(Margin+of+Errorundefined)
I selected this dataset because it contains an exhaustive variety of demographic data broken down on a state level. I am interested in exploring the connection between maternal health outcomes and household characteristics, and this dataset contained a significant amount of information about household structure. I am also curious to explore if women's economic autonomy impacts maternal mortality rates, and this dataset contained information about women's education, employment, occupations, and wages. I used the ACS 1-year estimates from 2023, as these estimates are from the same year as the maternal mortality data I also used.

NHI Maternal Mortality Rates by State Data:
"https://drive.google.com/uc?export=download&id=195GPwrzJ6GTGIlYkNtZfwW7O_Udf8V4-"
source: https://pmc.ncbi.nlm.nih.gov/articles/PMC12690559/#_ad93_ 
I selected this dataset because it was one of the only datasets I could find that contained state level maternal mortality rates. I will be using the rates from the year 2023 so they line up with the dates of the ACS data I am using. I am hoping that my datasets will help me identify other causal factors of high maternal mortality rates other than race and overall economic status. There is research to suggest that the outcomes of children in two parent households are better than those in single parent households; I am wondering if the same is true for women's health outcomes. I am also curious to see if the heath outcomes for women with high levels of educational attainment and economic achievement are better.  */

/*output: "firstcleanACS.dta", "secondcleanACS.dta", "thirdcleanACS.dta", "finalcleanACS.dta", "firstcleanMMR.dta", "mergedACSMMR.dta"*/

/* 0. Preliminaries */

/*clears previous data*/
clear

/*prevents Stata from pausing output with the more prompt so the do-file runs uninterrupted*/
set more off

/*requires full variable names*/
set varabbrev off

/*sets working directory*/
cd "/Users/avafoley/Desktop/HBS 302 Stata"

* Close any open log files and start a new log
capture log close
log using "/Users/avafoley/Desktop/HBS 302 Stata/problem_set_1_foley_ava.smcl", replace

/* 1. Data Import */

/*imports ACS data from google drive*/
clear
import delimited ///
"https://drive.google.com/uc?export=download&id=1JciLzDV5aEtgUik3k8WruowhVrW8ayzU", ///
varnames(1)

/* 2. Data Cleaning */

/*lists all of the variable names*/
describe

/*Creates new column with the state names shifted two rows down so that they line up with the numbers from the ACS data*/
gen label_shifted = labelgrouping[_n-2]

/*moves the new column with the shifted state names next to the original label column*/
order label_shifted, after(labelgrouping)

/*drops the empty "total population" row*/
drop if label_shifted == "    Total population"

/*drops the empty "estimate" row*/
drop if label_shifted == "        Estimate"

/*drops the now empty "labelgrouping" column. the data is now labeled by state in the "label_shifted" row*/
drop labelgrouping 

/*because the state labels were shifted two rows down, the first two rows are now empty. drops the empty rows*/
drop if missing(label_shifted)

/*my analysis will be conducted at the state level, so there is no need for the overal "United States" statistics*/
drop if label_shifted == "United States"

/*save sheet with state data properly labeled*/
save "firstcleanACS.dta", replace

/*lists all of the variable names and labels so I know what should be added and dropped*/
describe

/*drop empty columns, drop redunant data, drop unecessary data*/ 
drop totalnumberof~d v4 v5 v6 v7 sexandage sexandagetota~n sexandageto~5ye sexandagetot~ea sexandaget~24ye sexanda~5to34ye sexandaget~44ye sexandaget~54ye sexand~55to64ye sexandaget~74ye sexand~75yearsa sexanda~8yearsa sexanda~1yearsa sexanda~2yearsa sexand~65yearsa sexandageto~18y v27 v28 sexandagetota~g sexandagetotalpopulation18to34ye v33 v34 sexandagetotalpopulation35to64ye v36 v37 v38 v39 v40 relationship responsibilit~n relationshipp~l v43 v44 v45 v46 v47 householdsbyt~s householdsbytype v51 v53 v55 v57 v58 v59 v60 v61 v62 maritalstatus maritalstatu~an maritalstatus~r maritalstatus~e schoolenrollment schoolenrollm~s v86 v87 v88 v89 v90 v91 v92 v93 v94 v95 v96 educationalat~2 educationalattainment employmentstatus employmentsta~r employmentsta~n fertility fertilitywome~s v116 v117 v118 occupationciv~a veteranstatus veteranstatus~1 v121 disabilitysta~s disabilitysta~n v124 disabilitysta~i v126 v127 v128 v129 v130 residence1yea~o residence1yea~r v133 v134 v135 v136 v137 v138 v139 placeofbirthc~d v141 v142 v143 v144 v145 v146 v147 v148 v149 v150 v151 v152 v153 v154 v155 v156 worldregionof~n worldregionof~f v159 v160 v161 v162 v163 v164 v173 v174 v175 v177 v181 v182 v183 languagespoke~o v166 v167 v168 v169 commutingtowork commutingtowo~d occupation occupationciv~a occupationmal~o occupationfem~d classofworker~p v187 v188 v189 v190 v191 v192 v193 v196 v197 v198 v199 v200 v202 v203 v204 v205 v206 v208 v209 v210 v211 v212 industry industrycivil~i classofworker v215 v216 v217 v218 v219 v220 v221 v222 v223 v224 v225 v226 v227 incomeinthepast12monthsin2023inf v235 v237 v238 v239 v240 v241 v242 v243 v244 v245 v246 v247 v248 v250 v251 v252 v253 v254 v255 v256 v258 v259 v260 v261 v264 povertyratesforfamiliesandpeople healthinsuran~e healthinsuran~n v269 v270 v271 v275 v278 v281 v283 v284 v285 v286 v287 v288 v289 v290 v291 housingtenure housingtenure~t v294 v295 v296 v297 unitsinstruct~e unitsinstruct~u v300 v301 v302 v303 yearstructure~t yearstructure~n v306 v307 v308 v309 v310 v311 v312 vehiclesavail~e vehiclesavail~g v315 v316 househeatingf~l househeatingf~u v319 v320 v321 v322 selectedchara~s selectedchara~h v325 v326 selectedmonth~c v328 v329 v330 ownercharacte~s ownercharacte~e v333 v334 v335 grossrentasap~l v337 v338 v339 grossrent grossrentoccu~t v342 computersandi~e computersandi~s v345 v346

/*save sheet without the dropped variables*/
save "secondcleanACS.dta", replace  

/* 3. Renaming and Labeling Variables */

/*rename and label identifiers and general labels*/
rename label_shifted state

rename totalnumberofracesreportedtotalp population
label variable population "total population"

rename sexandagetotalpopulationmale male_pct
label variable male_pct "male percent of population"

rename sexandagetotalpopulationfemale female_pct
label variable female_pct "female percent of population"

rename v29 adult_population
label variable adult_population "number of adults"

rename v30 male_adult_population
label variable male_adult_population "number of adult men"

rename v31 female_adult_population
label variable female_adult_population "number of adult women"


/*rename and label household data*/
rename householdsbytypehouseholdsfamily family_households
label variable family_households "family percent of households"

rename householdsbytypehouseholdsmarrie married_couple_households
label variable married_couple_households "married couple percent of households"

rename householdsbytypehouseholdsfemale single_female_households
label variable single_female_households "single female percent of households"

rename householdsbytypehouseholdsnonfam non_family_households
label variable non_family_households "non-family percent of households"

rename householdsbytypehouseholdsaverag average_household_size
label variable average_household_size "average household size"

rename v64 average_family_size
label variable average_family_size "average family size"


/*rename and label marriage data*/
rename v67 married_population
label variable married_population "percent of population above 15 married"

rename v68 widowed_population
label variable widowed_population "percent of population above 15 widowed"

rename v69 divorced_population
label variable divorced_population "percent of population above 15 divorced"

rename v70 separated_population
label variable separated_population "percent of population above 15 separated"

rename v71 unmarried_population
label variable unmarried_population "percent of population above 15 never married"

/*rename and label male marriage data*/
rename maritalstatusmale15yearsandovern male_married_population
label variable male_married_population "percent of male population above 15 married"

rename maritalstatusmale15yearsandoverw male_widowed_population
label variable male_widowed_population "percent of male population above 15 widowed"

rename maritalstatusmale15yearsandoverd male_divorced_population
label variable male_divorced_population "percent of male population above 15 divorced"

rename maritalstatusmale15yearsandovers male_separated_population
label variable male_separated_population "percent of male population above 15 separated"

rename v77 male_unmarried_population
label variable male_unmarried_population "percent of male population above 15 never married"

/*rename and label female marriage data*/
rename v79 female_married_population
label variable female_married_population "percent of female population above 15 married"

rename v80 female_widowed_population
label variable female_widowed_population "percent of female population above 15 widowed"

rename v81 female_divorced_population
label variable female_divorced_population "percent of female population above 15 divorced"

rename v82 female_separated_population
label variable female_separated_population "percent of female population above 15 separated"

rename v83 female_unmarried_population
label variable female_unmarried_population "percent of female population above 15 never married"

/*rename and label educational attainment data*/
rename v99 under_high_school
label variable under_high_school "percent of population without high school diploma"

rename v100 high_school
label variable high_school "percent of population with high school as highest education"

rename v101 associates_degree
label variable associates_degree "percent of population with some college or associates degree"

rename v102 bachelors_degree
label variable bachelors_degree "percent of population with bachelors degree"

rename v103 graduate_degree
label variable graduate_degree "percent of population with graduate degree"

rename v104 over_high_school 
label variable over_high_school "percent of population with greater than high school education"

rename v105 male_over_high_school
label variable male_over_high_school "percent of male population with greater than high school education"

rename v106 female_over_high_school
label variable female_over_high_school "percent of female population with greater than high school education"

rename v107 over_bachelors
label variable over_bachelors "percent of population with greater than bachelors degree"

rename v108 male_over_bachelors
label variable male_over_bachelors "percent of male population with greater than bachelors degree"

rename v109 female_over_bachelors
label variable female_over_bachelors "percent of female population with greater than bachelors degree"

/*rename and label fertility data*/
rename fertilitywomen15to50yearswomen15 women_who_birthed
label variable women_who_birthed "women 15-50 with births in the last year"

rename v113 unmarried_women_who_birthed
label variable unmarried_women_who_birthed "unmarried women 15-50 with births in the last year "

rename v114 pct_women_who_birthed
label variable pct_women_who_birthed "percent of women 15-50 with births in the last year"

/*rename and label employment data*/
rename v172 labor_force
label variable labor_force "percent of population in labor force"

rename v176 unemployment_rate
label variable unemployment_rate "percent of labor force unemployed"

rename v178 not_labor_force
label variable not_labor_force "percent of population not in labor force"

rename v180 female_labor_force
label variable female_labor_force "percent of female population in labor force"

rename v184 female_unemployment_rate
label variable female_unemployment_rate "percent of female labor force unemployed"

/*rename and label worker data*/
rename v230 private_workers
label variable private_workers "percent private wage and salary workers"

rename v231 government_workers
label variable government_workers "percent government workers"

rename v232 self_employed
label variable self_employed "percent self-employed workers in own not incorporated business"

rename v233 family_workers
label variable family_workers "percent unpaid family workers"

/*rename and label income data*/
rename v236 median_household_income
label variable median_household_income "median household income in dollars"

rename v249 median_family_income
label variable median_family_income "median family income in dollars"

rename v257 income_per_capita
label variable income_per_capita "per capita income in dollars"

rename v262 male_mean_earnings 
label variable male_mean_earnings "mean earnings in dollars for male full-time year-round workers"

rename v263 female_mean_earnings
label variable female_mean_earnings "mean earnings in dollars for female full-time year-round workers"

rename v265 male_median_earnings
label variable male_median_earnings "median earnings in dollars for male full-time year-round workers"

rename v266 female_median_earnings
label variable female_median_earnings "median earnings in dollars for female full-time year-round workers"

/*rename and label family poverty data*/
rename v273 family_poverty
label variable family_poverty "poverty rates for all families"

rename v274 family_children_poverty
label variable family_children_poverty "poverty rates for families with children under 18"

rename v276 married_family_poverty
label variable married_family_poverty "poverty rates for married-couple families"

rename v277 married_children_family_poverty
label variable married_children_family_poverty "poverty rates for married-couple families with children under 18"

rename v279 single_female_family_poverty
label variable single_female_family_poverty "poverty rates for single-female families"

rename v280 single_female_children_poverty
label variable single_female_children_poverty "poverty rates for single-female families with children under 18"

rename v282 poverty_rate
label variable poverty_rate "poverty rates for all people" 

save "thirdcleanACS.dta", replace

/* 4. Variable Transforming */

/*ensure that all variables are properly named and labeled*/
describe

/*destring all numerical data so that the variables can be used in analysis; include the command ignore(",") so that the commas imported from the ACS CSV do not interrupt the destringing process*/
destring population adult_population women_who_birthed unmarried_women_who_birthed median_household_income median_family_income income_per_capita male_mean_earnings female_mean_earnings male_median_earnings female_median_earnings, replace ignore(",")

/*destring all percentage data so that the variables can be used in analysis; include the command ignore("%") so that the percent symbols imported from the ACS CSV do not interrupt the destringing process*/
destring male_pct female_pct male_adult_population female_adult_population family_households married_couple_households single_female_households non_family_households married_population widowed_population divorced_population separated_population unmarried_population male_married_population male_widowed_population male_divorced_population male_separated_population male_unmarried_population female_married_population female_widowed_population female_divorced_population female_separated_population female_unmarried_population under_high_school high_school associates_degree bachelors_degree graduate_degree over_high_school male_over_high_school female_over_high_school over_bachelors male_over_bachelors female_over_bachelors pct_women_who_birthed labor_force unemployment_rate not_labor_force female_labor_force female_unemployment_rate private_workers government_workers self_employed family_workers family_poverty family_children_poverty married_family_poverty married_children_family_poverty single_female_family_poverty single_female_children_poverty poverty_rate, replace ignore("%")

save "finalcleanACS.dta", replace

/* 5. Missing Values */

/*run summary statistics to see the number of observations. if observations = 51, no missing values*/
summarize population adult_population women_who_birthed unmarried_women_who_birthed median_household_income median_family_income income_per_capita male_mean_earnings female_mean_earnings male_median_earnings female_median_earnings male_pct female_pct male_adult_population female_adult_population family_households married_couple_households single_female_households non_family_households married_population widowed_population divorced_population separated_population unmarried_population male_married_population male_widowed_population male_divorced_population male_separated_population male_unmarried_population female_married_population female_widowed_population female_divorced_population female_separated_population female_unmarried_population under_high_school high_school associates_degree bachelors_degree graduate_degree over_high_school male_over_high_school female_over_high_school over_bachelors male_over_bachelors female_over_bachelors pct_women_who_birthed labor_force unemployment_rate not_labor_force female_labor_force female_unemployment_rate private_workers government_workers self_employed family_workers family_poverty family_children_poverty married_family_poverty married_children_family_poverty single_female_family_poverty single_female_children_poverty poverty_rate 


/* 6. Generate New Variables */

/*generate a variable for state two-letter abbreviations for the purposes of merging with Maternal Mortality Dataset*/
gen str2 state_abbr = ""

/*label two-letter abbreviation variable*/
label variable state_abbr "state 2 letter abbreviation"

/*order abbreviation after full state names*/
order state_abbr, after(state)

/*fill in abbreviations*/
replace state_abbr = "AL" if state == "Alabama"
replace state_abbr = "AK" if state == "Alaska"
replace state_abbr = "AZ" if state == "Arizona"
replace state_abbr = "AR" if state == "Arkansas"
replace state_abbr = "CA" if state == "California"
replace state_abbr = "CO" if state == "Colorado"
replace state_abbr = "CT" if state == "Connecticut"
replace state_abbr = "DE" if state == "Delaware"
replace state_abbr = "DC" if state == "District of Columbia"
replace state_abbr = "FL" if state == "Florida"
replace state_abbr = "GA" if state == "Georgia"
replace state_abbr = "HI" if state == "Hawaii"
replace state_abbr = "ID" if state == "Idaho"
replace state_abbr = "IL" if state == "Illinois"
replace state_abbr = "IN" if state == "Indiana"
replace state_abbr = "IA" if state == "Iowa"
replace state_abbr = "KS" if state == "Kansas"
replace state_abbr = "KY" if state == "Kentucky"
replace state_abbr = "LA" if state == "Louisiana"
replace state_abbr = "ME" if state == "Maine"
replace state_abbr = "MD" if state == "Maryland"
replace state_abbr = "MA" if state == "Massachusetts"
replace state_abbr = "MI" if state == "Michigan"
replace state_abbr = "MN" if state == "Minnesota"
replace state_abbr = "MS" if state == "Mississippi"
replace state_abbr = "MO" if state == "Missouri"
replace state_abbr = "MT" if state == "Montana"
replace state_abbr = "NE" if state == "Nebraska"
replace state_abbr = "NV" if state == "Nevada"
replace state_abbr = "NH" if state == "New Hampshire"
replace state_abbr = "NJ" if state == "New Jersey"
replace state_abbr = "NM" if state == "New Mexico"
replace state_abbr = "NY" if state == "New York"
replace state_abbr = "NC" if state == "North Carolina"
replace state_abbr = "ND" if state == "North Dakota"
replace state_abbr = "OH" if state == "Ohio"
replace state_abbr = "OK" if state == "Oklahoma"
replace state_abbr = "OR" if state == "Oregon"
replace state_abbr = "PA" if state == "Pennsylvania"
replace state_abbr = "RI" if state == "Rhode Island"
replace state_abbr = "SC" if state == "South Carolina"
replace state_abbr = "SD" if state == "South Dakota"
replace state_abbr = "TN" if state == "Tennessee"
replace state_abbr = "TX" if state == "Texas"
replace state_abbr = "UT" if state == "Utah"
replace state_abbr = "VT" if state == "Vermont"
replace state_abbr = "VA" if state == "Virginia"
replace state_abbr = "WA" if state == "Washington"
replace state_abbr = "WV" if state == "West Virginia"
replace state_abbr = "WI" if state == "Wisconsin"
replace state_abbr = "WY" if state == "Wyoming"

/*save final, cleaned version of the ACS data*/
save "finalcleanACS.dta", replace


/* 7. Second Data Import */

/*clear first dataset to begin work on second*/
clear 

/*import Maternal Mortality Dataset CSV from Google Drive*/
import delimited ///
"https://drive.google.com/uc?export=download&id=195GPwrzJ6GTGIlYkNtZfwW7O_Udf8V4-", ///
varnames(1)


/* 8. Second Data Cleaning */

/*drop unecessary years; using only 2023 to match the ACS dataset's year*/ 
drop v2 v3 v4

/*rename state abbreviation variable so that the two datasets have a common varibale to merge with*/
rename v1 state_abbr
/*label state abbreviation variable*/
label variable state_abbr "state 2 letter abbreviation"

/*rename column with 2023 maternal mortality so that the maternal mortality rate is clearly marked when merged with the ACS dataset*/
rename v5 MMR_2023
/*label variable to clearly state the year and what it is describing*/
label variable MMR_2023 "maternal mortality rate 2023"

/*save cleaned dataset so that it may be merged*/
save "firstcleanMMR.dta", replace


/* 9. Merging Datasets */

/*I am using the ACS dataset as the master dataset, so it must be the one loaded into the data editor; I am clearing out the MMR dataset so that I can merge it into the ACS dataset*/
clear 

/*using the final version of the ACS dataset*/
use "finalcleanACS.dta"

/*merging the ACS and MMR datasets using the common variable of state abbreviations*/
merge 1:1 state_abbr using "firstcleanMMR.dta"

/*drop the unecessary merge column created by stata*/
drop _merge

/*save the merged dataset*/
save "mergedACSMMR.dta", replace


/* 10. Explore Dataset */

/*describing tells me that all of the variables are properly named and labeled*/
describe

/*summarizing tells me that the average percent of women in a state with at least a Bachelors degree is an estimated 37%, although there is a large range from a minium of 26% to a maximum of 65%*/
sum female_over_bachelors

/*summarizing tells me that the average family size between the states is around 3 people, although the state averages range from 2.71 to 3.38*/
sum average_family_size

/*tabulating median family income and maternal mortality rate tells me that there are no states with the same maternal mortality rate and median family income*/ 
tab median_family_income MMR_2023

/*Creating a histogram of the maternal mortality rate variable shows me that there is a skew towards a lower maternal mortality rate, menaing that the majority of state maternal mortality rates are clustered at the lower end. However, there are a few states with signficantly higher maternal mortality rates*/
histogram MMR_2023
/*Because there was such a skew in the histogram, I ran the summary statistics. The summary shows that there is a large range in maternal mortality rates, from as low 9.2 to as high as 34.2*/
sum MMR_2023
/*It is clear that there is something driving these durastic differences in outcomes, so I am seeking to investigate if those differnces are caused by different economic and educational conditions for women between states*/


/* 11. Export Final Dataset */

/* Export in .dta*/ 
save "mergedACSMMR.dta", replace

/* Export in CSV */
save "mergedACSMMR.csv", replace

/* Export in XLSX */
save "mergedACSMMR.xlsx", replace

log close
