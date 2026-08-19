* -----------------------------------------------------------------------
   Adapted from STAT6250-02_s17-team-5_project1_data_preparation.sas
   (team-5_project1, stat6250-s17).

   The original file pulls dropout_dataset_2015_2016.csv (~15MB, the CA
   Dept. of Education dropout-by-school extract referenced in the file's
   own header comment) over HTTP via PROC HTTP + PROC IMPORT. That's not
   reproducible in a standalone bundle, so dropout_raw is built here from
   inline DATALINES sharing the same column layout as the real CSV
   (CDS_CODE, COUNTY, ETHNIC, GENDER, E7-E12/ETOT, D7-D12/DTOT, ...), with
   one deliberate duplicate on the composite key (CDS_CODE, ETHNIC,
   GENDER) added so the duplicate check below has something to catch.

   Everything from the "check raw dropout dataset for duplicates" comment
   onward -- the PROC SORT NODUPKEY duplicate check and the
   dropout_analytic_file build with its RETAIN/KEEP column list and
   PROC PRINT -- follows the original data-prep file, with one small
   correction: the original's RETAIN and KEEP statements list each
   character column as e.g. "COUNTY $", but $ after a name isn't part of
   RETAIN/KEEP syntax (it's only meaningful in INPUT/LENGTH/ATTRIB) --
   real SAS 9.4 rejects it there too, so the $ markers are dropped here
   and the column list is otherwise untouched. (The dead DATA/SET/INPUT
   block that sat between the PROC IMPORT and the duplicate check in the
   original -- itself disconnected from the rest of the file, since it
   wrote to an unnamed dataset nothing downstream read from -- is not
   reproduced here either.)
   ----------------------------------------------------------------------;

data dropout_raw;
    length COUNTY $20 DISTRICT $20 SCHOOL $20 CHARTER_SCHOOL $1
           SOCType $10 EdOpsName $20 EILName $20 STATUS $10
           ETHNIC $2 GENDER $1;
    input CDS_CODE COUNTY $ DISTRICT $ SCHOOL $ CHARTER_SCHOOL $
          SOC SOCType $ EdOpsCode EdOpsName $ EILCode EILName $
          STATUS $ ETHNIC $ GENDER $
          E7 E8 E9 E10 E11 E12 EUS ETOT
          D7 D8 D9 D10 D11 D12 DUS DTOT;
    datalines;
1611190000001 Alpine AlpineUnified AlpineElem N 66 Active 0 Active 1 Elementary Active 2 M 1 1 0 1 0 0 0 1 0 0 0 0 0 0 0 0
1611190000001 Alpine AlpineUnified AlpineElem N 66 Active 0 Active 1 Elementary Active 5 M 1 1 0 1 0 1 0 2 0 0 0 1 0 1 0 2
1611190000001 Alpine AlpineUnified AlpineElem N 66 Active 0 Active 1 Elementary Active 5 F 0 0 1 0 0 0 0 1 0 0 0 0 0 0 0 0
1611190000001 Alpine AlpineUnified AlpineElem N 66 Active 0 Active 1 Elementary Active 5 F 0 0 1 0 0 0 0 1 0 0 0 0 0 0 0 0
1611270000001 Amador AmadorUnified AmadorHigh N 66 Active 0 Active 3 High Active 2 M 0 0 0 1 0 0 0 1 0 0 0 0 0 0 0 0
1611270000001 Amador AmadorUnified AmadorHigh N 66 Active 0 Active 3 High Active 5 M 2 1 1 2 1 1 0 3 0 0 1 0 0 1 0 2
1611270000001 Amador AmadorUnified AmadorHigh N 66 Active 0 Active 3 High Active 7 F 0 0 0 0 0 1 0 1 0 0 0 0 0 0 0 0
1611430000001 Butte ButteUnified ButteMiddle N 66 Active 0 Active 2 Middle Active 0 F 0 0 0 0 1 0 0 1 0 0 0 0 0 0 0 0
1611430000001 Butte ButteUnified ButteMiddle N 66 Active 0 Active 2 Middle Active 2 F 1 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
1611430000001 Butte ButteUnified ButteMiddle N 66 Active 0 Active 2 Middle Active 3 M 0 0 1 0 0 0 0 1 0 0 0 0 0 0 0 0
;
run;


* check raw dropout dataset for duplicates with respect to its composite key;
proc sort
        nodupkey
        data=dropout_raw
        dupout=dropout_raw_dups
        out=_null_
    ;
    by
        CDS_CODE
        Ethnic
		Gender
    ;
run;


* build analytic dataset from dropout dataset with the least number of columns and
minimal cleaning/transformation needed to address research questions in
corresponding data-analysis files
;
data dropout_analytic_file;
    retain
     CDS_CODE
		COUNTY
		DISTRICT
		SCHOOL
		CHARTER_SCHOOL
		SOC
		SOCType
		EdOpsCode
		EdOpsName
		EILCode
		EILName
		STATUS
		ETHNIC
		GENDER
		E7
		E8
		E9
		E10
		E11
		E12
		EUS
		ETOT
		D7
		D8
		D9
		D10
		D11
		D12
		DUS
		DTOT
    ;
     keep
  CDS_CODE
		COUNTY
		DISTRICT
		SCHOOL
		CHARTER_SCHOOL
		SOC
		SOCType
		EdOpsCode
		EdOpsName
		EILCode
		EILName
		STATUS
		ETHNIC
		GENDER
		E7
		E8
		E9
		E10
		E11
		E12
		EUS
		ETOT
		D7
		D8
		D9
		D10
		D11
		D12
		DUS
		DTOT
    ;
    set dropout_raw;
run;

proc print data = dropout_analytic_file(firstobs= 1 obs= 5000);
   title 'Dropouts Statewide (CA) by County/District/School 2015-16';
run;
