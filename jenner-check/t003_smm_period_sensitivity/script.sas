/* mock cohort standing in for the restricted OSHPD linkage (ssb.second_birth3 / ssb.all_vars) */
data ssb.all_vars;
	do _brthidhst = 1 to 100;
		_year = 1997 + mod(_brthidhst*7, 16);
		firstsmm = (mod(_brthidhst, 5) = 0);
		first_smmnotrans = (firstsmm and mod(_brthidhst, 3) ne 0);
		smmnotrans = (mod(_brthidhst, 4) = 1 or mod(_brthidhst, 9) = 0 or (first_smmnotrans and mod(_brthidhst, 4) = 2));
		first_transfusion = (mod(_brthidhst, 6) = 0);
		first_dic = (mod(_brthidhst, 11) = 0);
		first_peahf = (mod(_brthidhst, 13) = 0);
		first_eclampsia = (mod(_brthidhst, 9) = 0);
		first_sickle = (mod(_brthidhst, 17) = 0);
		smm = (mod(_brthidhst, 7) = 0 or (firstsmm and mod(_brthidhst, 3) = 0) or (first_sickle and mod(_brthidhst, 2) = 0) or (first_dic and mod(_brthidhst, 2) = 1));
		mrace5c = 1 + mod(floor(_brthidhst/3) + _brthidhst, 5);
		delpayer3c = 1 + mod(floor(_brthidhst/2), 3);
		meduc4c = 1 + mod(floor(_brthidhst/5), 4);
		mage_cat = 1 + mod(floor(_brthidhst/7) + _brthidhst, 4);
		prehyp = (mod(_brthidhst, 10) = 1);
		predia = (mod(_brthidhst, 12) = 1);
		output;
	end;
run;

data ssb.second_birth3;
	set ssb.all_vars;
run;


/*7a. Make 4 datasets for each cohort of 5 year internals*/
data a_97to00 b_01to04 c_05to08 d_09to12; 
set ssb.all_vars;
if _year in (1997:2000) then output a_97to00;
if _year in (2001:2004) then output b_01to04;
if _year in (2005:2008) then output c_05to08;
if _year in (2009:2012) then output d_09to12;
run;

proc freq data=a_97to00; table _year; run;
proc freq data=b_01to04; table _year; run;
proc freq data=c_05to08; table _year; run;
proc freq data=d_09to12; table _year; run;

/*7b. Run main analysis for overall SMM including transfusion*/
/*SMM*/
proc freq data=ssb.all_vars;  table firstsmm*smm/ nocol nopercent; run;
proc freq data=a_97to00;  table firstsmm*smm/ nocol nopercent; run;
proc freq data=b_01to04;  table firstsmm*smm/ nocol nopercent; run;
proc freq data=c_05to08;  table firstsmm*smm/ nocol nopercent; run;
proc freq data=d_09to12;  table firstsmm*smm/ nocol nopercent; run;

/*SMM*/
proc genmod data = ssb.all_vars desc;
	model smm = firstsmm/dist=poisson link=log;
    estimate 'SMM at First Birth' firstsmm 1 -1/exp;
run;

proc genmod data = a_97to00 desc;
	model smm = firstsmm/dist=poisson link=log;
    estimate 'SMM at First Birth' firstsmm 1 -1/exp;
run;

proc genmod data = b_01to04 desc;
	model smm = firstsmm/dist=poisson link=log;
    estimate 'SMM at First Birth' firstsmm 1 -1/exp;
run;

proc genmod data = c_05to08 desc;
	model smm = firstsmm/dist=poisson link=log;
    estimate 'SMM at First Birth' firstsmm 1 -1/exp;
run;

proc genmod data = d_09to12 desc;
	model smm = firstsmm/dist=poisson link=log;
    estimate 'SMM at First Birth' firstsmm 1 -1/exp;
run;


