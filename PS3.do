/*Problem Set #3 — Visualizing Relationships and Regression Results*/

/*Author: Ava Foley*/

/*Purpose: Explore and visualize data related to demographics, income, and maternal mortality rate by state*/

/*input files and data sources: 
"mergedACSMMR.dta"
"https://drive.google.com/uc?export=download&id=1vMaDQsb0vkcdny8KUxaxPConKjdK8n4X"
`
Original sources:
Census Bureau American Community Survey Population, Household, Employment, and Income DATA: "https://drive.google.com/uc?export=download&id=1JciLzDV5aEtgUik3k8WruowhVrW8ayzU"
source:https://data.census.gov/table/ACSSPP1Y2023.S0201?q=employment+by+gender&t=Employment:Employment+and+Labor+Force+Status:Industry:Occupation&g=010XX00US,$0400000&moe=false&tp=false&tableFilters=ag-Grid-AutoColumn~(Margin+of+Errorundefined)
NHI Maternal Mortality Rates by State Data:
"https://drive.google.com/uc?export=download&id=195GPwrzJ6GTGIlYkNtZfwW7O_Udf8V4-"
source: https://pmc.ncbi.nlm.nih.gov/articles/PMC12690559/#_ad93_ */

/* output: "mmrdatasetregression.dta", "mmrbyunmarriedmothers.png", "mmrbyimpoverishedsm.png", "marginsmodel1.png", "marginsmodel2.png", "marginsmodel3.png", "MMR_regression.rtf" */

/* 0. Preliminaries */

/*clears previous data*/
clear

/*prevents Stata from pausing output with the more prompt so the do-file runs uninterrupted*/
set more off

/*requires full variable names*/
set varabbrev off

/* Runs this do-file under Stata 19.5 syntax to ensure reproducibility across software versions*/
version 19.5

/*sets working directory*/
cd "/Users/avafoley/Desktop/HBS 302 Stata"

* Close any open log files and start a new log
capture log close
log using "/Users/avafoley/Desktop/HBS 302 Stata/problem_set_2_foley_ava.smcl", replace

/* 1. Data Import */

clear
/* Imports the .dta file from google drive. this step downloads the .dta file locally before it is used, so that stata can properly read variable labels. I used the .dta format so that all of my variable labels were also imported*/ 
copy "https://drive.google.com/uc?export=download&id=1yeyJJeLy5baAE4eqHKueNgKCnXwcS6rW" ///
     "mmrdataset.dta", replace ///
/*This is the second step for importing the data. This imports the locally downloaded .dta file*/ 
use "mmrdataset.dta", clear

/* 2. Regression Models */

/* generates a variable for the proportion of births by unmarried mothers */
gen prop_unmarried_births = unmarried_women_who_birthed / women_who_birthed

order prop_unmarried_births, before(pct_women_who_birthed)
label variable prop_unmarried_births "proportion of births by unmarried women"

/* generates a variable for the proportion of single mother households in poverty */
gen prop_female_children_poverty = single_female_children_poverty / 100
order prop_female_children_poverty, after(single_female_children_poverty)
label variable prop_female_children_poverty "proportion of single female households with children below the poverty line"

save "mmrdatasetregression.dta", replace

/* Dependent Variable (Continuous): Maternal Mortality Rates 
Independent Varibales: Proportion of births by unmarried women, Proportion of single mother households below the poverty line 

Hypothesis: I hypothesize that as the proportion of unmarried births and single mother households in poverty increase, the maternal mortality rate will increase. My overall hypothesis is that the maternal mortality rate is impacted by societal factors, such as poverty and stigma towards unmarried mothers. I think that poverty and stigma may make it difficult for those mothers to access medical care, leading to an increased risk of maternal mortality */

regress MMR_2023 prop_unmarried_births  

regress MMR_2023 prop_female_children_poverty

regress MMR_2023 prop_unmarried_births prop_female_children_poverty

/* regression comments: Preliminarily, these models do show a positive correlation, as I predicted. Together, these two variables can account for 38% of the change in maternal mortality rate. Once I explore this model more, I will know if these variables have a statistically significant impact on maternal mortality rate. */


/* 3. Visualize Regression Results */

/*sets color scheme to white and pink*/
ssc install schemepack, replace
set scheme white_piyg

/* creates and exports scatterplot for MMR and proportion of births by unmarried mothers */
twoway ///
    (scatter MMR_2023 prop_unmarried_births, mlabel(state_abbr)) ///
    (lfitci MMR_2023 prop_unmarried_births, lcolor(pink) fcolor(%30 gs14)), ///
    title("Maternal Mortality Rate by Proportion of Births by Unmarried Mothers") ///
    subtitle("with Linear Fit") ///
    legend(off) ///
    ytitle("Maternal Mortality Rate") ///
    xtitle("Proportion of Unmarried Mothers") ///
    xscale(range(.1 .5) noextend) ///
    yscale(range(5 35) noextend) ///
    xlabel(.1(.1).5) ///
    ylabel(5(5)35) ///
    plotregion(margin(zero) lcolor(none) lstyle(none)) ///
    graphregion(color(white))

/*export graphs*/
graph export "mmrbyunmarriedmothers.png", replace width(1200)

/* creates and exports scatterplot for MMR and proportion of impoverished single mother households */
twoway ///
    (scatter MMR_2023 prop_female_children_poverty, mlabel(state_abbr)) ///
    (lfitci MMR_2023 prop_female_children_poverty, lcolor(pink) fcolor(%30 gs14)), ///
    title("Maternal Mortality Rate by Proportion of Impoverished Single Mother Households", size(medium)) ///
    subtitle("with Linear Fit") ///
    legend(off) ///
    ytitle("Maternal Mortality Rate") ///
    xtitle("Proportion of Impoverished Single Mother Households") ///
    xscale(range(.2 .5) noextend) ///
    yscale(range(5 35) noextend) ///
    xlabel(.2(.1).5) ///
    ylabel(5(5)35) ///
    plotregion(margin(zero) lcolor(none) lstyle(none)) ///
    graphregion(color(white))
	
/*export graphs*/
graph export "mmrbyimpoverishedsm.png", replace width(1200)

/* reflection: These scatterplots do align with my regression results. My regression showed a positive relationship between MMR and single mother births and single mother poverty. The first of these scatterplots shows that as the proportion of births in a state by single mothers increase, so does the state's maternal mortality rate. Likewise, one of these scatterplots show that as the proportion of single mothers in poverty in each state increases, so does the state's maternal mortality rate.*/

/* 4. Visualize Predicted Values */

/* model for proportion of unmarried births. creates marginsplot and exports the graph. */
/* reflection: This model shows that 25% of the change in maternal mortality rate can be explained by the proportion of births in a state by unmarried mothers. The margins plot clearly shows that as the proportion of births by unmarried mothers increases, the maternal mortality rate also increases. */
regress MMR_2023 prop_unmarried_births
est store model1
margins, at (prop_unmarried_births=(0(.1).6))
marginsplot, ///
    title("Predicted Maternal Mortality Rate by Proportion Unmarried Births") ///
    ytitle("Predicted Maternal Mortality Rate") ///
    xtitle("Proportion Unmarried Births") ///
    graphregion(color(white)) ///
    plotregion(color(white))
graph export "marginsmodel1.png", replace width(1200)

/* model for proportion of impoverished single mother households. creates marginsplot and exports the graph. */
/* reflection: This model shows that 33% of the change in maternal mortality rate can be explained by the proportion impoverished single mothers in a state. The margins plot clearly shows that as the proportion of impoverished single mothers increases, the maternal mortality rate also increases. */
regress MMR_2023 prop_female_children_poverty
est store model2
margins, at (prop_female_children_poverty=(0(10)100)) 
marginsplot, ///
    title("Predicted Maternal Mortality Rate by Proportion of Single Mother Households in Poverty") ///
    ytitle("Predicted Maternal Mortality Rate") ///
    xtitle("Proportion Impoverished Single Mother Households") ///
    graphregion(color(white)) ///
    plotregion(color(white))
graph export "marginsmodel2.png", replace width(1200)
	
/* model for both proportion of unmarried births and impoverished single mother households. creates marginsplot and exports the graph. */
/* reflection: This model explains 38% of the change in maternal mortality rate. It demonstrates the positive relationships between both variables and the maternal mortality rate. */
regress MMR_2023 prop_unmarried_births prop_female_children_poverty
est store model3
margins, dydx(prop_unmarried_births prop_female_children_poverty) at (prop_unmarried_births=(0(.1).6))
marginsplot, ///
    title("Marginal Effect of Proportion of Unmarried Births and Impoverished Single Mother Households on MMR", size(medium)) ///
    ytitle("Predicted Maternal Mortality Rate") ///
    xtitle("Proportion Unmarried Births and Impoverished Single Mother Households") ///
	ciopts(lcolor(black)) ///
	plot1opts(lcolor(pink)) ///
    plot2opts(lcolor (blue)) ///
    graphregion(color(white)) ///
    plotregion(color(white))
graph export "marginsmodel3.png", replace width(1200)

/* 5. Export Regression Tables */

/*exports all of the above models to one rtf*/ 
esttab model1 model2 model3 using "MMR_regression.rtf", replace ///
    b(%9.3f) se(%9.3f) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    stats(N r2, labels("N" "R-squared")) ///
    label nocons ///
    addnotes("Robust standard errors in parentheses.")

/* closes log file */
log close
/* clears data */
clear

/* 6. Summary */
/* Overall, both independent variables, the proportion of births by unmarried mothers and the proportion of single mother households in poverty in each state, had a positive correlation with the maternal mortality rate in each state. This matches my hypothesis. I wanted to look at these variables specifically because I believe that they demonstrate some of the main social barriers that drive maternal mortality rates. Those who are impoverished, particularly single mothers, face barriers to accessing health care. Further, single mothers may not be taken as seriously and may not receive the highest quality of medical care. I hypothesize that the lack of access to medical care is a driving force of maternal mortality rates. While these variables did have a positive correlation, the model could only explain 38% of the variation in maternal mortality rate. Thus, I may look at more specific variables regarding medical care relative to maternal mortality rates. I may also pull data about health care for a regression model with my existing variables to understand how social barriers like single motherhood and poverty impact heathcare, which will in turn impact maternal mortality rates. */

