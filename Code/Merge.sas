/* ============================================================
   STAT3660SEF - Build the Year x Class analysis panel

   Layout:
     <root>/Code   <- this script
     <root>/Data   <- all inputs + output

   Dataset 1 (supply, annual):
     completion_cleaned.sas7bdat  Year, Class_A..Class_E, Total
     stock_cleaned.sas7bdat       Year, Class_A..Class_E, Total
     vacancy_cleaned.sas7bdat     Year, Class_A..Class_E, Total, Percentage

   Dataset 2 (rental indices, monthly):
     rental_clean.sas7bdat        <- cleaned version of rental_indices
                                     (remarks dropped, year_num added)

   Dataset 3 (average rents, monthly x region):
     rents.sas7bdat               <- already cleaned (332 rows)

   Output: clean.panel = 130 rows = 26 years (2000-2025) x 5 classes
   ============================================================ */
libname clean "&root/Data";

/* ---------- 1. Dataset 3: cleaned rents, derive Year ---------- */
data rents_raw;
    set clean.rents;

    /* "Jan-99" -> Year, explicit so 1999-2026 are all correct */
    _y = 1900 + input(substr(Month,5,2), 2.);
    if _y < 1970 then _y = _y + 100;
    Year = _y;
    drop _y;
run;


/* ---------- 2. Supply: wide by year, then long by class ---------- */
proc sort data=clean.completion_cleaned; by Year; run;
proc sort data=clean.stock_cleaned;      by Year; run;
proc sort data=clean.vacancy_cleaned;    by Year; run;

data supply_wide;
    merge clean.completion_cleaned
              (keep=Year Class_A Class_B Class_C Class_D Class_E
               rename=(Class_A=Comp_A Class_B=Comp_B Class_C=Comp_C
                       Class_D=Comp_D Class_E=Comp_E))
          clean.stock_cleaned
              (keep=Year Class_A Class_B Class_C Class_D Class_E
               rename=(Class_A=Stock_A Class_B=Stock_B Class_C=Stock_C
                       Class_D=Stock_D Class_E=Stock_E))
          clean.vacancy_cleaned
              (keep=Year Class_A Class_B Class_C Class_D Class_E
               rename=(Class_A=Vac_A Class_B=Vac_B Class_C=Vac_C
                       Class_D=Vac_D Class_E=Vac_E));
    by Year;
    if not (2000 <= Year <= 2025) then delete;
run;

data supply_long;
    set supply_wide;
    length Class $1;
    Class='A'; Completion=input(Comp_A ,best.); Stock=input(Stock_A,best.); Vacancy=input(Vac_A,best.); output;
    Class='B'; Completion=input(Comp_B ,best.); Stock=input(Stock_B,best.); Vacancy=input(Vac_B,best.); output;
    Class='C'; Completion=input(Comp_C ,best.); Stock=input(Stock_C,best.); Vacancy=input(Vac_C,best.); output;
    Class='D'; Completion=input(Comp_D ,best.); Stock=input(Stock_D,best.); Vacancy=input(Vac_D,best.); output;
    Class='E'; Completion=input(Comp_E ,best.); Stock=input(Stock_E,best.); Vacancy=input(Vac_E,best.); output;
    keep Year Class Completion Stock Vacancy;
run;


/* ---------- 3. Dataset 2: monthly index -> annual mean, long ----------
   rental_clean is already the cleaned rental_indices file, so remarks
   are gone and year_num exists. The where also drops its header row. */
proc means data=clean.rental_clean nway noprint;
    where year_num between 2000 and 2025;   /* also removes the stray header row */
    class year_num;
    var ClassA ClassB ClassC ClassD ClassE;
    output out=index_year mean=Index_A Index_B Index_C Index_D Index_E;
run;

data index_long;
    set index_year;
    length Class $1;
    Year = year_num;
    Class='A'; RentIndex=Index_A; output;
    Class='B'; RentIndex=Index_B; output;
    Class='C'; RentIndex=Index_C; output;
    Class='D'; RentIndex=Index_D; output;
    Class='E'; RentIndex=Index_E; output;
    keep Year Class RentIndex;
run;


/* ---------- 4. Dataset 3: monthly x 3 regions -> annual class mean ---------- */
data rents_month;
    set rents_raw;
    Rent_A = mean(ClassA_HK, ClassA_KLN, ClassA_NT);
    Rent_B = mean(ClassB_HK, ClassB_KLN, ClassB_NT);
    Rent_C = mean(ClassC_HK, ClassC_KLN, ClassC_NT);
    Rent_D = mean(ClassD_HK, ClassD_KLN, ClassD_NT);
    Rent_E = mean(ClassE_HK, ClassE_KLN, ClassE_NT);
run;

proc means data=rents_month nway noprint;
    where 2000 <= Year <= 2025;
    class Year;
    var Rent_A Rent_B Rent_C Rent_D Rent_E;
    output out=rent_year mean=Rent_A Rent_B Rent_C Rent_D Rent_E;
run;

data rent_long;
    set rent_year;
    length Class $1;
    Class='A'; AvgRent=Rent_A; output;
    Class='B'; AvgRent=Rent_B; output;
    Class='C'; AvgRent=Rent_C; output;
    Class='D'; AvgRent=Rent_D; output;
    Class='E'; AvgRent=Rent_E; output;
    keep Year Class AvgRent;
run;


/* ---------- 5. Merge on the common key ---------- */
proc sort data=supply_long; by Year Class; run;
proc sort data=index_long;  by Year Class; run;
proc sort data=rent_long;   by Year Class; run;

data clean.panel;
    merge supply_long index_long rent_long;
    by Year Class;
    VacancyRate    = Vacancy / Stock;
    CompletionRate = Completion / Stock;
    format VacancyRate CompletionRate percent8.1;
run;


/* ---------- 6. Checks: should be 130 rows, 5 per year ---------- */
proc contents data=clean.panel; run;
proc print data=clean.panel(obs=15); run;

proc sql;
    title 'Panel size (should be 130)';
    select count(*) as Observations from clean.panel;
    title 'Rows per year (should all be 5)';
    select Year, count(*) as Classes from clean.panel group by Year;
quit;

proc print data=clean.panel(obs=10) noobs label;
    var Year Class Completion Stock Vacancy VacancyRate RentIndex AvgRent;
    format VacancyRate percent8.1;
    label VacancyRate='Vacancy Rate' RentIndex='Rental Index' AvgRent='Average Rent';
    title "Merged panel: 26 years x 5 classes";
run;

/* ---------- 7. Export merged dataset to csv ---------- */
proc export data=clean.panel
    outfile="&root/Data/panel.csv"
    dbms=csv replace;
run;

/* ---------- 8. 4 smallest and 4 largest values ---------- */
proc univariate data=clean.panel nextrobs=4;
    var RentIndex AvgRent Completion VacancyRate;
    id Year Class;
    ods select ExtremeObs;
    title '4 smallest and 4 largest observations';
run;
