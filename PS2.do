/*Problem Set #2 — Exploring and Visualizing Your Data*/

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

/* output: "educationboxplots.png", "mmrbyfeducation".png */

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
     "dataset.dta", replace ///
/*This is the second step for importing the data. This imports the locally downloaded .dta file*/ 
use "dataset.dta", clear

/* 2. Explore Data */

/* Generates summary statistics for maternal mortality rates. summarizing tells me that no state has the same maternal mortality rate, and that the highest maternal mortality rate is 34.2, the lowest is 9.2, and the mean is 18.8 */
summarize MMR_2023

/* Generates a frequnecy table for unemployment. This tells me that there are some states with the same unemployment rates, and that the most frequent unemployment rate is 4% */
tabulate unemployment_rate

/* Generates summary statistics for family poverty levels. Summarizing tells me that the lowest family poverty rate is 4.5%, the highest is 14.3%, and the mean is 8.4% */
summarize family_poverty

/* 3. Generate Tables */

/* Generates a frequency table of maternal mortality rate. This tells me that there is a great variety in maternal mortality rates between states, but that some states do have the same maternal mortality rate. It will be interesting to investigate which states have the same rates to understand if there are common causes or factors that cause those rates. */
tabulate MMR_2023

/*Generates cross-tabulations of educational attainment for men and women. These cross-tabulations help me discern the differences between men and women's educational attainment. I was curious to know if states with gaps in educational attainment between men and women have higher maternal mortality rates. This table tells me that most states' level of high school and college education are mostly equal between women and men, and if there is a difference it is often women that outpace men. */
tabulate male_over_high_school female_over_high_school
tabulate male_over_bachelors female_over_bachelors

/* 4. Visualize Findings */

/*sets color scheme to white and pink*/
ssc install schemepack, replace
set scheme white_piyg

/*First Graph: Educational Attainment Box Plots. This graph shows the quartiles for the percentages of each state's population with less than high school education, high school education, associates degrees, bachelors degrees, and graduate degrees. This allows us to visually compare levels of educational attainment at national level.*/
graph box under_high_school high_school associates_degree bachelors_degree graduate_degree, ///
    title("Educational Attainment Box Plots") ///
    ytitle("Percent") ///
    legend(position(6) ring(3) region(lstyle(none))) ///
	legend(label(1 "Under High School") ///
           label(2 "High School") ///
           label(3 "Associates") ///
           label(4 "Bachelors") ///
           label(5 "Graduate")) ///
    graphregion(color(white))
/*export graphs*/
graph export "educationboxplots.png", replace width(1200)
	
/*Second Graph: Scatterplot of Maternal Mortality Rate over the Percent of Women with Graduate Degrees by state. This allows us to look at the correlation between maternal mortality rates and higher education among women and establish a trend among the states with a line of best fit. */
 twoway ///
	/* scatters the two variables, labels each dot by state */ ///
    (scatter MMR_2023 female_over_bachelors, mlabel(state_abbr)) ///
	/*creates line of best fit*/ ///
    (lfit MMR_2023 female_over_bachelors, lcolor(pink)), ///
    title("Maternal Mortality Rate by Female Educational Attainment") ///
    subtitle("with Linear Fit") ///
    legend(off) ///
    ytitle("Maternal Mortality Rate") ///
    xtitle("Percent of Female Population with Graduate Degrees") ///
	/*sets the range and scale of the axes*/ ///
    xscale(range(25 65) noextend) ///
    yscale(range(5 35) noextend) ///
    xlabel(25(10)65) ///
    ylabel(5(5)35) ///
	/*gets rid of any extra lines or colors in the margins*/ ///
    plotregion(margin(zero) lcolor(none) lstyle(none)) ///
    graphregion(color(white))
/*export graphs*/
graph export "mmrbyfeducation.png", replace width(1200)

/* 5. Summary */
/* These graphs have provided me with a preliminary understanding of educational attainment in the United States and its potential correlation with Maternal Mortality Rates. The box plot graph first helped me understand which levels of educational attainment were most common nationally. The box plots established that, on average, the most common level of education is an associates degree (or some college). This informed me that if there were to be a difference in Maternal Mortality Rates due to educational attainment, it would be due to differences in levels of education above an associates degree. Thus, I decided to focus my scatterplot on the percentage of women who had attained graduate degrees. I put the Maternal Mortality Rate over the percentage of women who had obtained graduate degrees. The line of best fit revealed that there is a negative correlation; as the percentage of women with graduate degrees went up, the maternal mortality rate fell. This indicates that there is a need to further investigate this correlation to determine if this is a causal relationship between Graduate-level educational attainment rates and Maternal Mortality, or if other spurrious factors may be at work. */
