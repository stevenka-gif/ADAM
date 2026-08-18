/* Adapted from adsl.sas (study_adsl.sas), the ADSL program in this repo.
   Source: %combinesdtm(dm) normally merges sdtm.dm + supp-dm from an external
   SDTM library. Here it's replaced with a small inline mock of the sdtm.dm
   shape (usubjid/arm/actarm/age/rficdtc/rfstdtc/rfxendtc) so the same
   treatment-arm mapping, age-group and enrollment-flag derivations below --
   copied verbatim from data step "adsl1" in adsl.sas -- run unmodified
   against sample data instead of a live SDTM library. */

data dm;
  length usubjid $30 arm actarm $200 rficdtc rfstdtc rfxendtc $19;
  input usubjid $ arm_code actarm_code age rficdtc :$19. rfstdtc :$19. rfxendtc :$19.;
  if arm_code = 1 then arm = "Durvalumab MEDI4736 1500mg Q4W + Olaparib AZD2281 BID";
  else arm = "Durvalumab MEDI4736 1500mg Q4W + Placebo BID";
  if actarm_code = 1 then actarm = "Durvalumab MEDI4736 1500mg Q4W + Olaparib AZD2281 BID";
  else actarm = "Durvalumab MEDI4736 1500mg Q4W + Placebo BID";
  datalines;
0933IC00003-001-0001 1 1 47 2020-01-05T09:00 2020-01-10T00:00 2020-06-10T00:00
0933IC00003-001-0002 2 2 58 2020-01-06T09:10 . .
0933IC00003-001-0003 1 1 63 2020-01-07T08:30 2020-01-12T00:00 2020-07-20
0933IC00003-002-0004 2 2 71 . . .
0933IC00003-002-0005 1 1 77 2020-02-02T10:00 2020-02-05T00:00 2020-05-01T00:00
0933IC00003-002-0006 2 2 82 2020-02-03T11:15 2020-02-08T00:00 .
0933IC00003-003-0007 1 1 89 2020-02-10T09:45 2020-02-14T00:00 2020-04-30T00:00
0933IC00003-003-0008 2 2 55 2020-02-11T09:50 2020-02-16T00:00 2020-08-01T00:00
;
run;

*** Merge main and supplemental SDTM datasets together***;
* originally %combinesdtm(dm) here -- the mock dm dataset above stands in for it ;

*Obtains analysis variables from the sdtm.dm dataset******;
data adsl1;
  length agegr1 agegr2 $20;
  set dm;
  if  actarm = "Durvalumab MEDI4736 1500mg Q4W + Olaparib AZD2281 BID" then trt01a = "Durva + Olaparib";
  else if actarm = "Durvalumab MEDI4736 1500mg Q4W + Placebo BID" then trt01a = "Durva + Placebo";
  else trt01a = "";
  if trt01a = 'Durva + Olaparib' then trt01an = 1;
  else if trt01a = 'Durva + Placebo' then trt01an = 2;
  else trt01an = .;
  if  arm = "Durvalumab MEDI4736 1500mg Q4W + Olaparib AZD2281 BID" then trt01p = "Durva + Olaparib";
  else if actarm = "Durvalumab MEDI4736 1500mg Q4W + Placebo BID" then trt01p = "Durva + Placebo";
  else trt01p = "";
  if trt01p = 'Durva + Olaparib' then trt01pn = 1;
  else if trt01p = 'Durva + Placebo' then trt01pn = 2;
  else trt01pn = .;
  if ~missing(rficdtc) then enrlfl = "Y";
  else enrlfl = "N";
  if ~missing(rfstdtc) then recipfl = "Y";
  else recipfl = "N";
  if recipfl = "Y" then saffl = "Y";
  else saffl = "N";
  if .<age<50 then agegr1 = "< 50";
  else if 50<=age<65 then agegr1 = ">= 50 to < 65";
  else if 65<=age<75 then agegr1 = ">= 65 to < 75";
  else if 75<=age<80 then agegr1 = ">= 75 to < 80";
  else if 80<=age<85 then agegr1 = ">= 80 to < 85";
  else if age>=85 then agegr1 = ">= 85";
  if .<age<50 then agegr1n = 1;
  else if 50<=age<65 then agegr1n = 2;
  else if 65<=age<75 then agegr1n = 3;
  else if 75<=age<80 then agegr1n = 4;
  else if 80<=age<85 then agegr1n = 5;
  else if age>=85 then agegr1n = 6;
  if .<age<65 then agegr2 = "< 65";
  else if age>=65 then agegr2 = ">= 65";
  if .<age<65 then agegr2n = 1;
  else if age>=65 then agegr2n = 2;
  if length(rfxendtc)=16 then trtedt = input(rfxendtc, yymmdd19.);
  else if length(rfxendtc)=10 then trtedt = input(rfxendtc, yymmdd10.);
  if length(rfstdtc)=16 then trtsdt = input(rfstdtc, yymmdd19.);
  else if length(rfstdtc)=10 then trtsdt = input(rfstdtc, yymmdd10.);
  if length(rfxendtc)=16 then trtedtm = input(rfxendtc, b8601dt.);
  else if length(rfxendtc)=10 then trtedtm = input(rfxendtc, b8601dt.);
  if length(rfstdtc)=16 then trtsdtm = input(rfstdtc, b8601dt.);
  else if length(rfstdtc)=10 then trtsdtm = input(rfstdtc, b8601dt.);
  format trtedt trtsdt date9. trtedtm trtsdtm datetime18.;
run;

proc print data=adsl1 noobs;
  var usubjid trt01a trt01an agegr1 agegr1n agegr2 agegr2n enrlfl recipfl saffl;
run;

proc freq data=adsl1;
  tables trt01a*agegr1 / norow nocol nopercent;
run;
