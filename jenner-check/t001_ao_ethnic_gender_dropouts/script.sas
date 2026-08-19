* -----------------------------------------------------------------------
   Adapted from STAT6250-02_s17-team-5_project1_data_analysis_by_AO.sas
   (team-5_project1, stat6250-s17).

   The original file %includes a companion data-prep script that pulls
   dropout_dataset_2015_2016.csv (a ~15MB California Dept. of Education
   dropout-by-school extract) over HTTP via PROC HTTP, then builds an
   analytic dataset. That download and the %include of a sibling file by
   relative path aren't reproducible in a standalone bundle, so this
   version inlines a small synthetic sample built from the same column
   layout as the real CSV (CDS_CODE, ETHNIC, GENDER, D7-D12, DTOT, ...)
   directly as project1_analytic_file -- the name the AO analysis file
   itself expects (the original data-prep script actually emits
   dropout_analytic_file, a mismatch between the two files in the
   original repo).

   Everything below this point -- the three research questions, the
   PROC MEANS / PROC SORT / PROC PRINT / PROC FORMAT / PROC FREQ steps --
   is unmodified from the original AO analysis file.
   ----------------------------------------------------------------------;

data project1_analytic_file;
    length COUNTY $20 ETHNIC_DESC $40 GENDER $1;
    input CDS_CODE COUNTY $ ETHNIC ETHNIC_DESC $ GENDER $
          E7 E8 E9 E10 E11 E12 EUS ETOT
          D7 D8 D9 D10 D11 D12 DUS DTOT;
    datalines;
1611190000001 Alpine 2 Asian M 1 1 0 1 0 0 0 1 0 0 0 0 0 0 0 0
1611190000001 Alpine 5 Hispanic_or_Latino M 1 1 0 1 0 1 0 2 0 0 0 1 0 1 0 2
1611190000001 Alpine 5 Hispanic_or_Latino F 0 0 1 0 0 0 0 1 0 0 0 0 0 0 0 0
1611190000001 Alpine 6 African_American M 1 0 0 0 2 0 0 2 0 0 0 0 0 1 0 1
1611190000001 Alpine 6 African_American F 0 1 0 0 1 0 0 1 0 0 0 0 0 0 0 0
1611190000001 Alpine 7 White M 1 0 1 3 1 2 1 8 0 0 0 0 0 1 0 1
1611190000001 Alpine 7 White F 1 0 0 1 0 2 1 4 0 0 0 0 0 0 0 0
1611270000001 Amador 2 Asian M 0 0 0 1 0 0 0 1 0 0 0 0 0 0 0 0
1611270000001 Amador 5 Hispanic_or_Latino M 2 1 1 2 1 1 0 3 0 0 1 0 0 1 0 2
1611270000001 Amador 7 White F 0 0 0 0 0 1 0 1 0 0 0 0 0 0 0 0
1611430000001 Butte 0 Not_Reported F 0 0 0 0 1 0 0 1 0 0 0 0 0 0 0 0
1611430000001 Butte 2 Asian F 1 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
1611430000001 Butte 3 Pacific_Islander M 0 0 1 0 0 0 0 1 0 0 0 0 0 0 0 0
1611430000001 Butte 5 Hispanic_or_Latino M 3 2 2 3 2 2 0 4 0 0 1 1 0 2 0 4
1611430000001 Butte 5 Hispanic_or_Latino F 1 1 1 1 1 1 0 2 0 0 0 0 0 1 0 1
1611590000001 Colusa 5 Hispanic_or_Latino M 4 3 3 4 3 4 1 6 0 1 1 1 1 2 0 6
1611590000001 Colusa 6 African_American M 2 1 1 2 1 1 0 3 0 0 1 0 0 1 0 2
1611590000001 Colusa 7 White M 2 2 1 2 1 1 0 2 0 0 0 0 0 0 0 0
1611590000001 Colusa 7 White F 1 1 0 1 0 1 0 1 0 0 0 0 0 0 0 0
1611590000001 Colusa 9 Two_or_More_Races M 1 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
;
run;

*
Research Question: What are the top three ethnic groups with the highest mean
number of dropouts in California?
Rationale: This should help identify groups of students that are most at risk
of dropping out by ethnicity.
Methodology: Use PROC MEANS to compute the mean of students of a given ethnicity
by total dropout rate of both genders, and output the results to a temportary
dataset. Use PROC SORT to extract and sort just the means of the temporary dataset,
and use PROC PRINT to print just the first three observations from the temporary
dataset.
Limitations: This methodology does not account for districts with missing data,
nor does it attempt to validate data in any way, like filtering for percentages
between 0 and 1.
Possible Follow-up Steps: More carefully clean the values of the variables
DTOT and ETOT so that the means computed do not include any possible
illegal values, and better handle missing data, e.g., by using a previous year's
data or a rolling average of previous years' data as a proxy.
;

proc means mean noprint data=project1_analytic_file;
    class Ethnic;
    var DTOT;
    output out=project1_analytic_file_temp;
run;

proc sort data=project1_analytic_file_temp(where=(_STAT_="MEAN"));
    by descending DTOT;
run;

proc print noobs data=project1_analytic_file_temp(obs=3);
    class Ethnic;
    var DTOT;
run;


*
Research Question: How does the distribution of number of dropouts compare
between male and female students?
Rationale: This would help inform whether outreach should be more focused
on male or female students as being of greatest risk of dropping out.
Methodolody: Compute five-number summaries by Gender variable
Limitations: This methodology does not account for schools with missing data,
nor does it attempt to validate data in any way, like filtering for percentages
between 0 and 1.
Possible Follow-up Steps: More carefully clean the values of the variable
DTOT so that the statistics computed do not include any
possible illegal values, and better handle missing data, e.g., by using a
previous year's data or a rolling average of previous years' data as a proxy.
;
proc means min q1 median q3 max data=project1_analytic_file;
    class Gender;
    var DTOT;
run;


*
Research Question: Can Dropouts in Grade 9 (D9) be used to predict greater
risk of dropping out in 12th grade?
Rationale: This would help determine whether outreach performed more
aggressively among ninth-graders would stem the high school dropout rate.
Methodology: Use proc means to study the five-number summary of each variable,
create formats to bin values of D9 and DTOT
based upon their spread, and use proc freq to cross-tabulate bins.
Limitations: Even though predictive modeling is specified in the research
questions, this methodology solely relies on a crude descriptive technique
by looking at correlations along quartile values, which could be too coarse a
method to find actual association between the variables.
Follow-up Steps: A possible follow-up to this approach could use an inferential
statistical technique like beta regression.
;
proc means min q1 median q3 max data=project1_analytic_file;
    var
        D9
        D12
    ;
run;
proc format;
    value D9_bins
        low-1="Q1 9th grade Dropouts"
        2-5="Q2 9th grade Dropouts"
        6-9="Q3 9th grade Dropouts"
        10-high="Q4 9th grade Dropouts"
    ;
    value DTOT_bins
        low-<1="Q1 12th grade Dropouts"
        2-<5="Q2 12th grade Dropouts"
        6-<9="Q3 12th grade Dropouts"
        10-high="Q4 12th grade Dropouts"
    ;
run;
proc freq data=project1_analytic_file;
    table D9*D12
        / missing norow nocol nopercent
    ;
    format
        D9 D9_bins.
        DTOT DTOT_bins.
    ;
run;
