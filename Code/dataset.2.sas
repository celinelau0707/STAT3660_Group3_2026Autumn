libname raw "&root/Data";

%let datapath=%sysfunc(pathname(raw));

data raw.rental_indices;
    infile "&root/Data/1.3M.csv"
        dlm=','         
        dsd             
        firstobs=3      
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
