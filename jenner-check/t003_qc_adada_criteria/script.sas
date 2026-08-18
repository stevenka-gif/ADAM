/* Adapted from qc_adada.sas, the ADA (anti-drug antibody) QC program in
   this repo. Source: `set adam1.adlb(rename=(aval=avv base=abb));` reads
   from a hardcoded local path (libname adam1 'P:\Training Area\...') that
   only exists on the original author's machine. Replaced here with a small
   inline mock of the ADLB shape it actually reads (usubjid/paramcd/avalc/
   ablfl/ady). Two author-side issues in the original were fixed rather
   than reproduced: line 116 of qc_adada.sas is a stray line of English
   prose left uncommented in the middle of the program (a leftover note the
   author forgot to prefix with `*`), and the closing `proc compare
   base=adada4 compare=xx` references a dataset `xx` that is never created
   anywhere in the file. Both look like debug leftovers rather than
   intended logic, so they're dropped below; everything else -- the
   criteria 1/2/3/4/7/8/9/10/11 derivation for LM86/LM85/LN72 -- is copied
   unmodified. */

data adlb;
  length usubjid $30 paramcd $8 avalc $200;
  input usubjid $ paramcd $ avalc $ ablfl $ ady;
  datalines;
0933IC00003-001-0001 LM86 Positive Y 1
0933IC00003-001-0001 LM86 Positive N 29
0933IC00003-001-0001 LM86 Negative N 57
0933IC00003-001-0002 LM86 Negative Y 1
0933IC00003-001-0002 LM86 Positive N 29
0933IC00003-001-0003 LM86 Negative Y 1
0933IC00003-001-0003 LM86 Negative N 29
0933IC00003-002-0004 LN72 Positive N 29
;
run;

data adada1;
  length crit1 crit2 crit4 crit3 crit7 crit8 crit9 crit10 crit11 crit12 $200
         crit1fl crit2fl crit3fl crit4fl crit7fl crit8fl crit9fl crit10fl crit11fl crit12fl $2;
  set adlb(rename=(avalc=avalc));
  where paramcd in ('LM86' 'LM85' 'LN72');
  if paramcd eq 'LM85' then do;
  if avalc  eq '4' or avalc eq '8' or avalc eq '32' or avalc eq '256' or avalc eq '16' then aval=input(avalc,best12.);
  end;
  if paramcd eq 'LM86' then do;
    *derivation of criteria 1 and its flag;
    if ablfl eq 'Y' and avalc eq 'Positive' then do;
      crit1='ADA positive at baseline';
      crit1fl='Y';
    end;
    *derivation of criteria 2 and its flag;
    if ady gt 1 and avalc eq 'Positive' then do;
      crit2='ADA positive post-baseline';
      crit2fl='Y';
    end;
    *derivation of criteria 8 and its flag;
    if ablfl='Y' and avalc eq 'Positive' then do;
      crit8='Treatment-boosted ADA';
      crit8fl='Y';
    end;
    *derivation of criteria 2 and its flag;
    if ablfl='Y' and avalc in ( 'Positive' 'Negative') and ady gt 1 then do;
      crit12='Treatment-boosted ADA';
      crit12fl='Y';
    end;
  end;
  *derivation of criteria 3 and its flag;
  if crit1fl = 'y' and crit2fl = 'y' then do;
    crit3='ADA positive post-baseline and positive at baseline';
    crit3fl='Y';
  end;
  *derivation of criteria 4 and its flag;
  if crit1fl ne 'y' and crit2fl = 'y' then do;
    crit4='ADA positive post-baseline and not detected at baseline';
    crit4fl='Y';
  end;
  *derivation of criteria 7 and its flag;
  if crit1fl='Y' or crit2fl='Y' then do;
    crit7='Any ADA positive (baseline or post-baseline)';
    crit7fl='Y';
  end;
  *derivation of criteria 10 and its flag;
  if crit1fl='Y' and crit2fl ne 'Y' then do;
    crit10fl='Y';
    crit10='ADA not detected post-baseline and positive at baseline';
  end;
  *derivation of criteria 9 and its flag;
  if crit4fl eq 'Y' or crit8fl eq 'Y' then do;
    crit9='ADA incidence';
    crit9fl='Y';
  end;
  *derivation of criteria 11 and its flag;
  if paramcd eq 'LN72' then do;
    if avalc='Positive' then do;
      crit11='Any nAb positive';
      crit11fl='Y';
    end;
  end;
run;

proc print data=adada1 noobs;
  var usubjid paramcd avalc ablfl ady crit1fl crit2fl crit7fl crit9fl crit11fl;
run;

proc freq data=adada1;
  tables crit7fl crit9fl / missing;
run;
