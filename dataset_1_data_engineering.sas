/*define library project for sas code*/
libname project '/home/u64592418/project';
/*define library where the cleaned dataset saved*/
libname data '/home/u64592418/data';	
/*variable contain raw dataset path, replace it with your own dataset1*/
%let dataset = '/home/u64592418/project/private_domestic.xls';	
*------------------------------------------------------------------------------------------------------*;
proc import datafile = "&dataset."
    out = project.Completion
    dbms = xls 
    replace ; 
    sheet = "Completions_落成量" ; 
    range = "Completions_落成量$C11:O57" ; 
    getnames = yes ; 
    datarow = 16;
run;


data _null_;	/* Find the first column name (Year) automatically */
    dsid = open('project.Completion', 'I');
    first_col = varname(dsid, 1);
    call symputx('first_col', nliteral(first_col));
    rc = close(dsid);
run;

data _null_;	/* Find the last column name (Total) automatically */
    dsid = open('project.Completion', 'I');
    last_col = varname(dsid, 13);
    call symputx('last_col', nliteral(last_col));
    rc = close(dsid);
run;

/* Clean data and rename the first column */
data data.Completion_cleaned;
    set project.Completion(rename = (&first_col = Year &last_col = Total));
    if _N_ <= 4 then delete;
    drop D F H J L N;
    rename A   = Class_A
           B   = Class_B
           C   = Class_C
           D_1 = Class_D
           E   = Class_E;
           
    format Year best8.;
    format Total 8.;
run;


*------------------------------------------------------------------------------------------------------*;
proc import datafile = "&dataset."
    out = project.Stock
    dbms = xls 
    replace ; 
    sheet = "Stock_總存量" ; 
    range = "Stock_總存量$C11:O56" ; 
    getnames = yes ; 
    datarow = 16;
run;


data _null_;	/* Find the first column name automatically */
    dsid = open('project.Stock', 'I');
    first_col = varname(dsid, 1);
    call symputx('first_col', nliteral(first_col));
    rc = close(dsid);
run;

data _null_;	/* Find the last column name (Total) automatically */
    dsid = open('project.Stock', 'I');
    last_col = varname(dsid, 13);
    call symputx('last_col', nliteral(last_col));
    rc = close(dsid);
run;

/* Clean data and rename the first column */
data data.Stock_cleaned;
    set project.Stock(rename = (&first_col = Year &last_col = Total));

    if _N_ <= 4 then delete;

    drop D F H J L N;

    rename A   = Class_A
           B   = Class_B
           C   = Class_C
           D_1 = Class_D
           E   = Class_E;

    format Year best8.;
    format Total 8.;
run;
*------------------------------------------------------------------------------------------------------*;
proc import datafile = "&dataset."
    out = project.Vacancy
    dbms = xls 
    replace ; 
    sheet = "Vacancy_空置量" ; 
    range = "Vacancy_空置量$C11:P56" ; 
    getnames = yes ; 
    datarow = 16;
run;

data _null_;	/* Find the first column name (Year) automatically */
    dsid = open('project.Vacancy', 'I');
    first_col = varname(dsid, 1);
    call symputx('first_col', nliteral(first_col));
    rc = close(dsid);
run;

data _null_;	/* Find the last column name (Total) automatically */
    dsid = open('project.Vacancy', 'I');
    last_col = varname(dsid, 13);
    call symputx('last_col', nliteral(last_col));
    rc = close(dsid);
run;

/* Clean data and rename the first column */
data data.Vacancy_cleaned;
    set project.Vacancy(rename = (&first_col = Year &last_col = Total));

    if _N_ <= 4 then delete;

    drop D F H J L N;

    rename A   = Class_A
           B   = Class_B
           C   = Class_C
           D_1 = Class_D
           E   = Class_E
           P = Percentage;

    format Year best8.;
    format Total 8.;
run;
*------------------------------------------------------------------------------------------------------*;
proc datasets lib = project nolist;
	delete Completion Stock Vacancy;
proc print data = data.Completion_cleaned noobs;
    title "Private Domestic Completions - Cleaned";
run;
proc print data = data.Stock_cleaned noobs;
    title "Private Domestic Stock - Cleaned";
run;
proc print data = data.Vacancy_cleaned noobs;
    title "Private Domestic Vacancy - Cleaned";
run;
