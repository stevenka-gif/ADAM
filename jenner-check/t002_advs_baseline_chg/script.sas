/* Adapted from advs.sas, the ADVS (vital signs) program in this repo.
   Source: %combinesdtm(vs) normally merges sdtm.vs + suppvs from an external
   SDTM library, then advs.sas merges in adam.adsl for treatment/date
   variables. Both are replaced here with small inline mocks of the shapes
   they read (vstestcd/vsorresu/vsstresn/vsblfl for vs; usubjid/trtsdt for
   adsl). The baseline-merge-back and change-from-baseline logic below is
   copied from advs.sas's vs_1/vs_2/vs_5/vs_6 data steps unmodified. */

data vs;
  length usubjid $30 vstestcd $8 vstest $40 vsorresu $10 visit $20;
  input usubjid $ vstestcd $ vstest $ vsorresu $ visit $ vsdtc :$10. vsstresn vsblfl $ vsperf $;
  datalines;
0933IC00003-001-0001 SYSBP SystolicBP mmHg Screening 2020-01-08 128 Y Yes
0933IC00003-001-0001 SYSBP SystolicBP mmHg Cycle1D1  2020-02-08 132 N Yes
0933IC00003-001-0001 DIABP DiastolicBP mmHg Screening 2020-01-08 82 Y Yes
0933IC00003-001-0001 DIABP DiastolicBP mmHg Cycle1D1  2020-02-08 85 N Yes
0933IC00003-001-0002 SYSBP SystolicBP mmHg Screening 2020-01-09 118 Y Yes
0933IC00003-001-0002 SYSBP SystolicBP mmHg Cycle1D1  2020-02-09 115 N Yes
0933IC00003-001-0003 SYSBP SystolicBP mmHg Screening 2020-01-10 140 Y Yes
0933IC00003-001-0003 SYSBP SystolicBP mmHg Cycle1D1  2020-02-10 150 N Yes
;
run;

data adsl_mock;
  length usubjid $30;
  input usubjid $ trtsdt :date9.;
  format trtsdt date9.;
  datalines;
0933IC00003-001-0001 08JAN2020
0933IC00003-001-0002 09JAN2020
0933IC00003-001-0003 10JAN2020
;
run;

*subsetting the dataset to only those where tests were perfomed;
data vs_1;
  set vs;
  if vsperf eq 'Yes' then do;
    param=strip(vstest)||' ('||strip(vsorresu)||')';
    if vsstresn ne .;
    output;
  end;
run;

*datastep to merge adsl and our vs dataset;
proc sort data=vs_1; by usubjid; run;
proc sort data=adsl_mock; by usubjid; run;

data vs_1s;
  merge vs_1(in=a) adsl_mock;
  by usubjid;
  if a;
run;

*setting out vsblfl observations to obtain base after merging back;
proc sort data =vs_1s out=vsb_1(keep=usubjid vstestcd vsstresn vsblfl rename=( vsstresn=base vsblfl=blf));
  by usubjid vstestcd ;
  where vsblfl='Y';
run;

proc sort data=vs_1s out=vs_4;
  by usubjid vstestcd ;
run;

*merging back obsevations with vsblfl to obtain base values;
data vs_5;
  merge vs_4 vsb_1;
  by usubjid vstestcd ;
run;

data vs_6;
  set vs_5;
  aval=vsstresn;
  if aval ne . and base ne . then chg=aval-base;*calculating change between base and results;
  *direct mapping of variables;
  ablfl=vsblfl;
  paramcd=vstestcd;
run;

proc print data=vs_6 noobs;
  var usubjid paramcd visit aval base chg ablfl;
run;
