/* mock birth records standing in for the restricted OSHPD birth files (set a1997-a2012 combined into "all") */
data all;
	do _brthidhst = 1 to 25;
		do k = 0 to 2;
			_brthid = _brthidhst*10 + k;
			bthdate = 14000 + _brthidhst*5 + k*600;
			ceb = 1 + k + (mod(_brthidhst, 7) = 0);
			parity = ceb;
			bthorder = k + 1;
			if mod(_brthid, 11) = 0 then do; estgest = .; gest = 39*7; end;
			else do; estgest = 36 + mod(_brthid, 8); gest = .; end;
			if mod(_brthid, 23) = 0 then estgest = 18;
			fdeath = (mod(_brthid, 29) ne 0);
			if mod(_brthid, 31) = 0 then fdeath = .;
			if mod(_brthid, 37) = 0 then _twinB = 'Y'; else _twinB = 'N';
			_twinM = 'N'; _twinI = 'N';
			if mod(_brthid, 13) = 0 then _linkedb = 'N'; else if mod(_brthid, 2) = 0 then _linkedb = 'Y'; else _linkedb = 'M';
			output;
		end;
	end;
	drop k;
run;


proc freq data=all; table parity bthorder ceb; run;

/*1c. fix the parity variable*/

proc sort data = all; by _brthidhst bthdate ceb; run;
 
data first_birth (keep = _brthidhst first_par);
      set all;
      by _brthidhst bthdate;
      if first._brthidhst;
      first_par = ceb;
run;

proc freq data=first_birth; table first_par; run;
 
data all_count (keep = _brthidhst _brthid count ceb);
      set all;
      by _brthidhst bthdate;
      count + 1;
      if first._brthidhst then count = 1;
run;

proc sort data = all_count; by _brthidhst; run;
proc sort data = first_birth; by _brthidhst; run;
 
data new_par;
      merge all_count first_birth;
      by _brthidhst;
run;
 
data new_par (keep = _brthid new_parity match);
      set new_par;
      new_parity = first_par - 1 + count;
      if new_parity = ceb then match = 1; else match = 0;
run;
 
proc freq data=new_par; table match; run;

proc sort data = all; by _brthid; run;
proc sort data = new_par; by _brthid; run;
 
data all2;
      merge all new_par;
      by _brthid;
run;
/*1d. Look at linkage status, only keep records that have linkage betweem vital records and maternal discharge records*/
proc freq data=all2;
table _linkedb;
run;

/*New dataset with Y (all) and M (vital+mother) statis linkage*/
data all3 drop;
 set all2;
 if _linkedb in ('Y', 'M') then output all3;
 else output drop;
run;

/*1e. only keep births with gestational age 20-45 weeks*/
data all4;
set all3;
	if estgest^=. then gestation= estgest*1;
	else gestation=gest/7;
/*Switch a number to numerical by multipling by 1*/
drop estgest gest;
run;

proc univariate data=all4;
	var gestation;
	histogram gestation;
run;

data all5 lt_20 gt_45 miss;
 set all4; 
 if 20 <= gestation <=45 then output all5;
 else if 0 <= gestation <20 then output lt_20;
 else if gestation > 45 then output gt_45;
 else output miss;
run;

/*1f. only keep live and stillbirth (drop missing)*/

data all6 drop; 
set all5;
 if fdeath=. then output drop;
 else output all6;
 run;

/*1g. define multiple births and include keep only singleton*/

data all7;
set all6;
if  _twinB='Y' or _twinM='Y' or _twinI='Y' then twin=1;
else twin=0;
run;

proc freq data=all7; table twin; run;

data all8 drop;
set all7;
if twin=1 then output drop;
else output all8;
run;

/*1h. identify the first and second births or stillbirths, only keep moms who have both left in the cohort*/
data first second;
set all8;
if new_parity=1 then output first;
if new_parity=2 then output second;
run;

proc sort data=first out=mom1 (keep=_brthidhst)nodupkey ; by _brthidhst; run;
proc sort data=second out=mom2 (keep=_brthidhst)nodupkey ; by _brthidhst; run;

data mom12;
	merge mom1 (in=a) mom2 (in=b);
	by _brthidhst;
	if a and b;
run;

proc sort data=mom12; by _brthidhst; run;
proc sort data=first; by _brthidhst; run;
proc sort data=second; by _brthidhst; run;

data first12;
	merge mom12 (in=a) first;	
	by _brthidhst;
	if a;
run;

data second12;
	merge mom12 (in=a) second;	
	by _brthidhst;
	if a;
run;

