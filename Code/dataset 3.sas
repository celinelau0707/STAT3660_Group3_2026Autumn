libname raw "&root/Data";

%let datapath=%sysfunc(pathname(raw));

data raw.rents;

    infile "&root/Data/1.1Mtxt.txt"
        dlm='09'x
        dsd
        firstobs=3
        truncover;

    input
        Month :$20.
        ClassA_HK ClassA_HK_Remark :$2.
        ClassA_KLN ClassA_KLN_Remark :$2.
        ClassA_NT ClassA_NT_Remark :$2.
        ClassB_HK ClassB_HK_Remark :$2.
        ClassB_KLN ClassB_KLN_Remark :$2.
        ClassB_NT ClassB_NT_Remark :$2.
        ClassC_HK ClassC_HK_Remark :$2.
        ClassC_KLN ClassC_KLN_Remark :$2.
        ClassC_NT ClassC_NT_Remark :$2.
        ClassD_HK ClassD_HK_Remark :$2.
        ClassD_KLN ClassD_KLN_Remark :$2.
        ClassD_NT ClassD_NT_Remark :$2.
        ClassE_HK ClassE_HK_Remark :$2.
        ClassE_KLN ClassE_KLN_Remark :$2.
        ClassE_NT ClassE_NT_Remark :$2.
    ;

run;

proc print data = raw.rents ; 
run;