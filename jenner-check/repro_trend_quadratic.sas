/* Simulated rows with the variable names used in trend_analysis.sas (not YRBS data). */
data yrbs_sadc_2017_district;
 call streaminit(11);
 do year=2007,2009,2011,2013,2015,2017;
  do i=1 to 16;
   stratum=1+mod(i,2); psu=1+mod(i,4); weight=50+floor(rand('uniform')*100);
   sex=1+(rand('uniform')>0.5); race4=1+floor(rand('uniform')*3); grade=9+floor(rand('uniform')*4);
   survyear=year;
   qn28=1+(rand("uniform")>0.55);
   output;
  end;
 end;
run;

/* As in trend_analysis.sas: first VARSET step creates T3L_L and T3Q ... */
DATA VARSET;
 SET yrbs_sadc_2017_district;
 IF YEAR=2007 THEN DO; T3L_L=-0.597614; T3Q=0.5455447; END;
 ELSE IF YEAR=2009 THEN DO; T3L_L=-0.358569; T3Q=-0.109109; END;
 ELSE IF YEAR=2011 THEN DO; T3L_L=-0.119523; T3Q=-0.436436; END;
 ELSE IF YEAR=2013 THEN DO; T3L_L=0.119523; T3Q=-0.436436; END;
 ELSE IF YEAR=2015 THEN DO; T3L_L=0.3585686; T3Q=-0.109109; END;
 ELSE IF YEAR=2017 THEN DO; T3L_L=0.5976143; T3Q=0.5455447; END;
run;

/* ... then a second step with the same name rebuilds it from the source data, T3L_L only. */
DATA VARSET;
 SET yrbs_sadc_2017_district;
 IF YEAR=2007 THEN T3L_L=-0.597614;
 ELSE IF YEAR=2009 THEN T3L_L=-0.358569;
 ELSE IF YEAR=2011 THEN T3L_L=-0.119523;
 ELSE IF YEAR=2013 THEN T3L_L=0.119523;
 ELSE IF YEAR=2015 THEN T3L_L=0.3585686;
 ELSE IF YEAR=2017 THEN T3L_L=0.5976143;
run;

title 'Before: Table 4 model after the second VARSET step';
proc contents data=varset short; run;
proc surveylogistic data = varset;
CLASS SEX RACE4 GRADE YEAR SURVYEAR;
model qn28 = SEX RACE4 GRADE T3L_L T3Q;
strata stratum ; cluster psu ; weight weight ;
run;

/* After: keep T3Q by building VARSET once. */
DATA VARSET;
 SET yrbs_sadc_2017_district;
 IF YEAR=2007 THEN DO; T3L_L=-0.597614; T3Q=0.5455447; END;
 ELSE IF YEAR=2009 THEN DO; T3L_L=-0.358569; T3Q=-0.109109; END;
 ELSE IF YEAR=2011 THEN DO; T3L_L=-0.119523; T3Q=-0.436436; END;
 ELSE IF YEAR=2013 THEN DO; T3L_L=0.119523; T3Q=-0.436436; END;
 ELSE IF YEAR=2015 THEN DO; T3L_L=0.3585686; T3Q=-0.109109; END;
 ELSE IF YEAR=2017 THEN DO; T3L_L=0.5976143; T3Q=0.5455447; END;
run;
title 'After: same model with T3Q present';
proc surveylogistic data = varset;
CLASS SEX RACE4 GRADE YEAR SURVYEAR;
model qn28 = SEX RACE4 GRADE T3L_L T3Q;
strata stratum ; cluster psu ; weight weight ;
run;
