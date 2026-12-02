libname proj "&root/Data";
data analysis;
    set proj.rents;
    year = substr(Month, 5, 2);
    numyear = input(year, 2.);
    if 0 <= numyear and numyear <= 25;
    
    Overall_Avg = mean(ClassA_HK, ClassB_HK, ClassC_HK, ClassD_HK, ClassE_HK,
                       ClassA_KLN, ClassB_KLN, ClassC_KLN, ClassD_KLN, ClassE_KLN,
                       ClassA_NT, ClassB_NT, ClassC_NT, ClassD_NT, ClassE_NT);
    
    /*Analyze the rent in units of decade*/                   
    if numyear < 10 then Period = '2000s';
    else if numyear < 20 then Period = '2010s';
    else Period = '2020s';
run;

proc means data=analysis noprint;
    class year;
    var Overall_Avg 
    	ClassA_HK ClassA_KLN ClassA_NT 
        ClassB_HK ClassB_KLN ClassB_NT 
        ClassC_HK ClassC_KLN ClassC_NT 
        ClassD_HK ClassD_KLN ClassD_NT 
        ClassE_HK ClassE_KLN ClassE_NT;
    output out=yearly_avg 
    mean= Overall_Yearly 
        AvgA_HK AvgA_KLN AvgA_NT 
        AvgB_HK AvgB_KLN AvgB_NT 
        AvgC_HK AvgC_KLN AvgC_NT 
        AvgD_HK AvgD_KLN AvgD_NT 
        AvgE_HK AvgE_KLN AvgE_NT;
run; 

proc sort data=yearly_avg out=yearly_avg_sorted;
    by year;
run;

/*Generate the table and calculate the year-on-year increase or decrease*/
data yearly_final;
    set  yearly_avg_sorted ;
    if year ne "";
    AvgA = mean(AvgA_HK, AvgA_KLN, AvgA_NT);
    AvgB = mean(AvgB_HK, AvgB_KLN, AvgB_NT);
    AvgC = mean(AvgC_HK, AvgC_KLN, AvgC_NT);
    AvgD = mean(AvgD_HK, AvgD_KLN, AvgD_NT);
    AvgE = mean(AvgE_HK, AvgE_KLN, AvgE_NT);
    
    Overall_Avg = Overall_Yearly;
    Prev_Overall = lag(Overall_Avg);
    Growth_Rate = ((Overall_Avg - Prev_Overall) / Prev_Overall) * 100;
    
    label Overall_Avg = 'Overall Avg (HKD)' 
    	  Growth_Rate = 'Year-over-Year(%)' 
    	  AvgA = 'Class A' AvgB = 'Class B' 
    	  AvgC = 'Class C' AvgD = 'Class D' 
    	  AvgE = 'Class E';
run;
proc print data=yearly_final noobs label;
    title "Annual Rent Trend & Growth Rate (2000-2025)";
    var year Overall_Avg Growth_Rate AvgA AvgB AvgC AvgD AvgE;
run;

/*line chart*/
proc sgplot data=yearly_final;
    series x=year y=Overall_Avg / legendlabel="Overall Average Rent" markers;
    title "Overall Average Rent Trend in Hong Kong (2000-2025)";
    xaxis label="Year" type=discrete; 
    yaxis label="Average Rent (HKD/sqm)";
run;

/* bar chart*/
PROC SGPLOT DATA=yearly_final;
    VBAR year / RESPONSE=Growth_Rate DATALABEL=Growth_Rate;
    REFLINE 0 / AXIS=Y LINEATTRS=(COLOR=BLACK PATTERN=SOLID);
    XAXIS LABEL="Year" TYPE=DISCRETE;
    YAXIS LABEL="Annual Growth Rate (%)" GRID;
    TITLE "Annual Growth Rate of Overall HK Rent (2000-2025)";
RUN;

/*extremevalues*/
ODS SELECT ExtremeObs;
PROC UNIVARIATE DATA=analysis nextrobs=4;
    VAR Overall_Avg; 
    ID Month year; 
    TITLE "4 Largest & 4 Smallest Extreme Values for Overall Market Rent";
RUN;
ODS SELECT ALL; 
ODS GRAPHICS OFF;

/*Regression model during the SARS recovery period from 2003 to 2008*/
data rec03; 
set analysis; 
if numyear >= 3 and numyear <= 8;
run;
proc reg data=rec03 outest=est03; 
model Overall_Avg = numyear; 
run; 
quit;

/*Regression model for the 2020-2025 COVID recovery period*/
data rec20; 
set analysis; 
if numyear >= 20 and numyear <= 25;
run;
proc reg data=rec20 outest=est20; 
model Overall_Avg = numyear; 
run; 
quit;

/*Compare the recovery slopes of the two eras*/
data compare_slopes;
    set est03 (in=a) est20 (in=b);
    length Period $25;
    if a then Period = '2003-2008 SARS Recovery';
    if b then Period = '2020-2025 COVID Recovery';
    keep Period numyear;
    rename numyear = Recovery_Slope; 
run;

/*Comparison table*/
PROC PRINT DATA=compare_slopes noobs label;
    format Recovery_Slope 8.2;
    label Recovery_Slope = 'Slope (HKD/sqm per year)';
    TITLE "Recovery Slopes Comparison";
RUN;

/*Group by year (2000s, 2010s, 2020s) and run descriptive statistics*/
PROC MEANS DATA=analysis N MEAN MIN MAX STDDEV;
    CLASS Period;
    VAR Overall_Avg;
    TITLE "Summary Stats by Era";
RUN;

ods graphics on;
title;
