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


/*6a. get adjusted relative risks for SMM and indicators (age, race, payer type and education level, pregestational diabetes + hypertension)*/
/*SMM*/
proc genmod data = ssb.all_vars desc;
	  class mrace5c delpayer3c meduc4c mage_cat;
      model smm = firstsmm mrace5c delpayer3c meduc4c mage_cat prehyp predia / link=log dist=poisson;
      estimate 'SMM at First Birth' firstsmm 1 -1/exp;
run;
/*SMM no trans*/
proc genmod data = ssb.all_vars desc;
      class mrace5c delpayer3c meduc4c mage_cat;
      model smmnotrans = first_smmnotrans mrace5c delpayer3c meduc4c mage_cat prehyp predia / link=log dist=poisson;
      estimate 'SMM at First Birth - no transfusion' first_smmnotrans 1 -1/exp;
run;

/*Transfusion*/
proc genmod data = ssb.all_vars desc;
      class mrace5c delpayer3c meduc4c mage_cat;
      model smm = first_transfusion mrace5c delpayer3c meduc4c mage_cat prehyp predia / link=log dist=poisson;
      estimate 'SMM Indicator at First Birth - transfusion' first_transfusion 1 -1/exp;
run;

/*DIC*/
proc genmod data = ssb.all_vars desc;
      class mrace5c delpayer3c meduc4c mage_cat;
      model smm = first_dic mrace5c delpayer3c meduc4c mage_cat prehyp predia / link=log dist=poisson;
      estimate 'SMM Indicator at First Birth - DIC' first_dic 1 -1/exp;
run;

/*peahf*/
proc genmod data = ssb.all_vars desc;
      class mrace5c delpayer3c meduc4c mage_cat;
      model smm = first_peahf mrace5c delpayer3c meduc4c mage_cat prehyp predia / link=log dist=poisson;
      estimate 'SMM Indicator at First Birth - PEAHF' first_peahf 1 -1/exp;
run;

/*eclampsia*/
proc genmod data = ssb.all_vars desc;
      class mrace5c delpayer3c meduc4c mage_cat;
      model smm = first_eclampsia mrace5c delpayer3c meduc4c mage_cat prehyp predia / link=log dist=poisson;
      estimate 'SMM Indicator at First Birth - eclampsia' first_eclampsia 1 -1/exp;
run;

/*Sickle cell*/
proc genmod data = ssb.all_vars desc;
      class mrace5c delpayer3c meduc4c mage_cat;
      model smm = first_sickle mrace5c delpayer3c meduc4c mage_cat prehyp predia / link=log dist=poisson;
      estimate 'SMM Indicator at First Birth - sickle' first_sickle 1 -1/exp;
run;

