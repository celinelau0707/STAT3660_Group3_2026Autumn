libname raw '/home/u64592377/STAT3660project';

%let datapath=%sysfunc(pathname(raw));

data raw.rental_indices;
    infile '/home/u64592377/STAT3660project/1.3M.csv'
        dlm=','         
        dsd             
        firstobs=2      
        truncover;      

    length Month $10. 
           ClassA_Remark $2. ClassB_Remark $2. ClassC_Remark $2. 
           ClassD_Remark $2. ClassE_Remark $2. 
           ClassesABC_Remark $2. ClassesDE_Remark $2. All_Classes_Remark $2.;

    input 
        Month $
        ClassA ClassA_Remark $
        ClassB ClassB_Remark $
        ClassC ClassC_Remark $
        ClassD ClassD_Remark $
        ClassE ClassE_Remark $
        ClassesABC ClassesABC_Remark $
        ClassesDE ClassesDE_Remark $
        All_Classes All_Classes_Remark $;
run;

data raw.rental_clean;
    set raw.rental_indices;
    
    drop ClassA_Remark -- All_Classes_Remark;

    month_num = input(scan(Month, 1, '-'), best.);
    year_num = input(scan(Month, 2, '-'), best.);

    SAS_Date = mdy(month_num, 1, year_num);

    format SAS_Date monyy7.;
run;

proc print data=raw.rental_clean (obs=20);
    var Month SAS_Date ClassA ClassB ClassC ClassD ClassE All_Classes;
    title 'Sample of Dataset 2: Rental Indices';
run;

proc means data=raw.rental_clean n min max mean std;
    var ClassA ClassB ClassC ClassD ClassE ClassesABC ClassesDE All_Classes;
    title 'Summary Statistics of Rental Indices by Class';
run;



/* RQ1: Rental Index Analysis by Property Class */

/* Step 1: Check the cleaned dataset */
proc contents data=raw.rental_clean;
    title "Dataset Structure for RQ1";
run;

/* Step 2: Summary statistics for Classes A-E */
proc means data=raw.rental_clean
    n nmiss mean std min max maxdec=2;
    var ClassA ClassB ClassC ClassD ClassE;
    title "Summary Statistics of Rental Indices by Property Class";
run;

/* Step 3: Plot monthly rental index trends */
proc sgplot data=raw.rental_clean;
    series x=SAS_Date y=ClassA /
        legendlabel="Class A";
    series x=SAS_Date y=ClassB /
        legendlabel="Class B";
    series x=SAS_Date y=ClassC /
        legendlabel="Class C";
    series x=SAS_Date y=ClassD /
        legendlabel="Class D";
    series x=SAS_Date y=ClassE /
        legendlabel="Class E";

    xaxis label="Month" 
          interval=year
          fitpolicy=rotate;
    yaxis label="Rental Index";

    keylegend / position=bottom across=3;
    title "Monthly Rental Index Trends by Property Class";
run;




/* RQ1: Restrict the analysis period to 2000-2025 */

data work.rq1_2000_2025;
    set raw.rental_clean;

    where SAS_Date >= '01JAN2000'd
      and SAS_Date <= '31DEC2025'd;
run;

/* Check the analysis period and number of observations */
proc sql;
    title "RQ1 Dataset: 2000-2025";

    select
        count(*) as Number_of_Observations,
        min(SAS_Date) format=monyy7. as First_Month,
        max(SAS_Date) format=monyy7. as Last_Month
    from work.rq1_2000_2025;
quit;

/* Check for missing rental index values */
proc means data=work.rq1_2000_2025
    n nmiss mean std min max maxdec=2;
    var ClassA ClassB ClassC ClassD ClassE;
    title "Descriptive Statistics: Rental Indices, 2000-2025";
run;


/* Plot rental index trends from 2000 to 2025 */

proc sgplot data=work.rq1_2000_2025;
    series x=SAS_Date y=ClassA /
        legendlabel="Class A";
    series x=SAS_Date y=ClassB /
        legendlabel="Class B";
    series x=SAS_Date y=ClassC /
        legendlabel="Class C";
    series x=SAS_Date y=ClassD /
        legendlabel="Class D";
    series x=SAS_Date y=ClassE /
        legendlabel="Class E";
    xaxis label="Year"
          interval=year
          fitpolicy=rotate;
    yaxis label="Rental Index";

    keylegend / position=bottom across=3;

    title "Private Domestic Rental Indices by Property Class, 2000-2025";
run;



/* Calculate rental index percentage changes */
/* Compare January 2000 with December 2025 */

proc sort data=work.rq1_2000_2025
          out=work.rq1_sorted;
    by SAS_Date;
run;

data work.rq1_change;
    set work.rq1_sorted end=last;
    
    array classes[5] ClassA ClassB ClassC ClassD ClassE;
    array initial[5] _temporary_;
    array final[5] _temporary_;

    /* Store the first month's index */
    if _N_=1 then do i=1 to 5;
        initial[i]=classes[i];
    end;

    /* Store the last month's index */
    if last then do i=1 to 5;
        final[i]=classes[i];
    end;

    if last then do;
        do i=1 to 5;
            Class=scan("A B C D E",i);
            Initial_Index=initial[i];
            Final_Index=final[i];
            Percentage_Change=
                (Final_Index-Initial_Index)
                / Initial_Index*100;
            output;
        end;
    end;

    keep Class Initial_Index Final_Index Percentage_Change;
    format Initial_Index Final_Index 8.2
           Percentage_Change 8.2;
run;

proc print data=work.rq1_change noobs;
    title "Cumulative Rental Index Changes by Class, 2000-2025";
    label Class="Property Class"
          Initial_Index="January 2000 Index"
          Final_Index="December 2025 Index"
          Percentage_Change="Percentage Change (%)";
run;




/* Monthly Rental Index Volatility Analysis */
/* Study period: 2000-2025 */

/* Step 1: Sort data by date */
proc sort data=work.rq1_2000_2025
          out=work.rq1_sorted;
    by SAS_Date;
run;

/* Step 2: Calculate monthly percentage changes */
data work.rq1_monthly_change;
    set work.rq1_sorted;

    /* Percentage change from the previous month */
    Change_A = (ClassA - lag(ClassA)) / lag(ClassA) * 100;
    Change_B = (ClassB - lag(ClassB)) / lag(ClassB) * 100;
    Change_C = (ClassC - lag(ClassC)) / lag(ClassC) * 100;
    Change_D = (ClassD - lag(ClassD)) / lag(ClassD) * 100;
    Change_E = (ClassE - lag(ClassE)) / lag(ClassE) * 100;

    /* Remove the first observation */
    if _N_ = 1 then
        call missing(Change_A, Change_B, Change_C, Change_D, Change_E);
run;

/* Step 3: Compare volatility using standard deviation */
proc means data=work.rq1_monthly_change
    n mean std min max maxdec=4;
    var Change_A Change_B Change_C Change_D Change_E;
    title "Monthly Rental Index Changes and Volatility, 2000-2025";
run;




/* Cumulative Rental Index Changes by Property Class */

proc sgplot data=work.rq1_change;
    vbar Class /
        response=Percentage_Change
        datalabel
        fillattrs=(color=CX4472C4);

    xaxis label="Property Class";
    yaxis label="Cumulative Rental Index Change (%)"
          grid
          values=(0 to 140 by 20);

    title "Cumulative Rental Index Changes by Property Class, 2000-2025";
run;