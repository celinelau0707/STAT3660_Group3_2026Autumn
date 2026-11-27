/* RQ3: Relationship btw rental index & housing supply and vacancy conditions */

libname data '/home/u64592378/data';  /*Define library*/
proc contents data=data.completion_cleaned;  /*to check the structure of each dataset*/
title 'Dataset Structure - Housing Completions';
run;
proc contents data=data.stock_cleaned;
title 'Dataset Structure - Housing Stock';
run;
proc contents data=data.vacancy_cleaned;
title 'Dataset Structure - Housing Vacancy';
run;

/* Sort housing supply datasets using common variable */
proc sort data=data.completion_cleaned;
by Year;   /*common variable*/
run;
proc sort data=data.stock_cleaned;
by Year;
run;
proc sort data=data.vacancy_cleaned;
by Year;
run;

/* Merge dataset 1: housing supply */
data housingSupply;   /*create a new dataset*/
  merge
  data.completion_cleaned(rename=(Total=Completions))
  data.stock_cleaned(rename=(Total=Stock))
  data.vacancy_cleaned(rename=(Total=Vacancy Percentage=VacancyRate));
  by Year;
  format VacancyRate percent6.1;
  label Completions = 'Housing Completions (Units)'
  		Stock = 'Housing Stock (Units)'
  		Vacancy = 'Vacancy Units'
  		VacancyRate = 'Vacancy Rate(%)';
run;

proc print data=housingSupply;  /*check merged dataset*/
title 'Merged Housing Supply Dataset';
run;

/* Summary statistics */
proc means data=housingSupply
n mean median min max std;
var Completions Stock VacancyRate;
title 'Summary Statistics of Housing Supply';
run;

/* Extract 2000-2025 data only */
data housingSupply_2000;
set housingSupply;
where Year >= 2000 and Year <= 2025;
run;

/* Housing completions trend */
proc sgplot data=housingSupply_2000;
series x=Year y=Completions /
       markers
	   lineattrs=(color=blue thickness=1)
	   markerattrs=(color=blue symbol=x size=9);
xaxis values=(2000 to 2025 by 5) label='Year';
yaxis values=(6000 to 40000 by 3000) label='Completed Units';
title "Private Domestic Completions (2000-2025)";
run;

/* Housing stock trend */
proc sgplot data=housingSupply_2000;
series x=Year y=Stock /
	   markers 
	   lineattrs=(color=CX595959 thickness=2)
	   markerattrs=(color=CX595959 symbol=x size=10);
xaxis values=(2000 to 2025 by 5) label='Year';
yaxis values=(1000000 to 1350000 by 50000) label='Housing Stock (Units)';
title "Private Domestic Housing Stock (2000-2025)";
run;

/* Vacancy rate trend */
proc sgplot data=housingSupply_2000;
series x=Year y=VacancyRate / 
	   markers 
	   lineattrs=(color=orange thickness=2)
	   markerattrs=(color=orange symbol=x size=10);
xaxis values=(2000 to 2025 by 5) label='Year';
yaxis values=(0.03 to 0.072 by 0.003) label='Vacancy Rate (%)';
format VacancyRate percent6.1;
title 'Private Domestic Vacancy Rate (2000-2025)';
run;


/* ============================================================================= */
/* Dataset 2 analysis */
libname raw '/home/u64592378/data';  /*define library for dataset2*/
proc contents data=raw.rental_clean;  /*check the datasets*/
title 'Dataset Structure - Rental Index';
run;

/* Summary statistics */
proc means data=raw.rental_clean n mean min max std;
var All_Classes;
title 'Summary Statistics of Rental Index';
run;
/* Monthly rental index trend */
proc sgplot data=raw.rental_clean;  
series x=SAS_Date y=All_Classes;
xaxis label='Year';
yaxis label='Rental Index';
title 'Private Domestic Rental Index (Monthly)';
run;

data rentalAnnual;  /*create annual rental dataset*/
set raw.rental_clean;
Year = year(SAS_Date);  /*create Year variable: combine months to year*/
if Year >= 2000 and Year <= 2025;
run;

/* Calculate annual average rental index */
proc means data=rentalAnnual;
class Year;
var All_Classes;
output out=RentalYearly mean=RentalIndex;
run;

/* Create final annual rental dataset */
data rentalYearly_final;
set RentalYearly;
if _TYPE_ = 1;    /*suggestions: Results grouped by 'Year'*/
keep Year RentalIndex;
run;

proc print data=rentalYearly_final; /*verify annual data*/
title 'Annual Average Rental Index (2000-2025)';
run;

proc sgplot data=rentalYearly_final;
series x=Year y=RentalIndex /
		markers 
		lineattrs=(color=CX70AD47 thickness=2)
		markerattrs=(color=green);
xaxis values=(2000 to 2025 by 5) label='Year';
yaxis label='Annual Average Rental Index';
title 'Annual Average Rental Index (2000-2025)';
run;

/* Sort datasets before merging dataset 1 and 2 */
proc sort data=housingSupply_2000;
by Year;
run;
proc sort data=rentalYearly_final;
by Year;
run;

/* Merge dataset 1 and 2 */
data finalData;
merge housingSupply_2000 
	  rentalYearly_final;
by Year;
run;
/* Check final dataset */
proc print data=finalData;
title 'Final Dataset for RQ3';
run;

/* Descriptive statistics for final dataset */
proc means data=finalData n mean min max std;
var RentalIndex
	Completions
	Stock
	VacancyRate;
title 'Descriptive Statistics of Merged Dataset';
run;


/* Correlation Analysis */
proc corr data=finalData plots= (scatter matrix);
	var RentalIndex;
	with Completions Stock VacancyRate;
	title 'Correlation between Rental Index and Housing Indicators';
run;

/* Multiple Regression Analysis */
proc reg data=finalData;
	model RentalIndex =
		  Completions Stock VacancyRate;
	title 'Results of Rental Index Regression Analysis';
run;

/* Scatter plot: Retal index vs Housing Supply */
proc sgplot data=finalData;
	scatter x=Completions y=RentalIndex;
	reg x=Completions y=RentalIndex;
	xaxis label='Housing Completions';
	yaxis label='Rental Index';
	title 'Rental Index vs Housing Completions';
run;

proc sgplot data=finalData;
	scatter x=Stock y=RentalIndex;
	reg x=Stock y=RentalIndex;
	xaxis label='Housing Stock';
	yaxis label='Rental Index';
	title 'Rental Index vs Housing Stock';
run;

proc sgplot data=finalData;
	scatter x=VacancyRate y=RentalIndex;
	reg x=VacancyRate y=RentalIndex;
	xaxis label='Vacancy Rate';
	yaxis label='Rental Index';
	format VacancyRate percent6.1;
	title 'Rental Index vs VacancyRate';
run;

ods graphics on;
proc reg data=finalData plots=partial(unpack);
    model RentalIndex = Completions Stock VacancyRate / partial;
    title 'Multiple Regression Analysis with Partial Regression Plots';
run;
quit;
ods graphics off;
