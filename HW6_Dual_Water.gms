$ontext
CEE 6410 - Water Resources Systems Analysis
Example 2.1 from Bishop Et Al Text (https://digitalcommons.usu.edu/ecstatic_all/76/)
Modifies Example to add a labor constraint

THE PROBLEM:

An aqueduct has excess capacity to supply water to industrial users in the summer months. Available water is:

June: 14,000 acre-feet (acft)

July: 18,000 acft

August: 6,000 acft

A maximum of 10,000 acres of new land can be developed for irrigation. Two crops, hay and grain, are to be grown.
Each crop requires monthly water deliveries (acft/acre) and provides a net return ($/acre) as follows:

Crop    June water (acft/acre)  July water (acft/acre)  August water (acft/acre)    Net return ($/acre)
Hay         2                           1                       1                           100
Grain       1                           2                       0                           120

Objective: determine the optimal acreage of hay and grain to maximize total net return,subject to water availability
constraints and the land limit.
$offtext

* 1. DEFINE the SETS
SETS crop crops growing /Hay, Grain/
     res resources /Land, June, July, August/;

* 2. DEFINE input data
PARAMETERS
   c(crop) Objective function coefficients ($ per plant)
         /Hay 100,
         Grain 120/
   b(res) Right hand constraint values (per resource)
          /Land 10000
          June 14000,
          July  18000,
          August  6000/;

TABLE A(crop,res) Left hand side constraint coefficients
                 Land   June    July   August
 Hay               1      2      1       1
 Grain             1      1      2       0;


* 3. DEFINE the variables
VARIABLES X(crop) crops watered (Number)
          VPROFIT  total profit ($)
          Y(res)  value of resources used (units specific to variable)
          VREDCOST total reduced cost ($);

* Non-negativity constraints
POSITIVE VARIABLES X, Y;

* 4. COMBINE variables and data in equations
EQUATIONS
   PROFIT_PRIMAL Total profit ($) and objective function value
   RES_CONSTRAIN_PRIMAL(res) Resource Constraints
   REDCOST_DUAL Reduced Cost ($) associated with using resources
   RES_CONSTRAIN_DUAL(crop) Profit levels;

*Primal Equations
PROFIT_PRIMAL..                 VPROFIT =E= SUM(crop, c(crop)*X(crop));
RES_CONSTRAIN_PRIMAL(res) ..    SUM(crop, A(crop,res)*X(crop)) =L= b(res);

*Dual Equations
REDCOST_DUAL..                 VREDCOST =E= SUM(res,b(res)*Y(res));
RES_CONSTRAIN_DUAL(crop)..          sum(res,A(crop,res)*Y(res)) =G= c(crop);


*5. DEFINE the MODELS
*PRIMAL model
MODEL CROP_PRIMAL /PROFIT_PRIMAL, RES_CONSTRAIN_PRIMAL/;
*Set the options file to print out range of basis information
CROP_PRIMAL.optfile = 1;

*DUAL model
MODEL CROP_DUAL /REDCOST_DUAL, RES_CONSTRAIN_DUAL/;

* 6. SOLVE the MODELS
* Solve the PLANTING PRIMAL model using a Linear Programming Solver (see File=>Options=>Solvers)
*     to maximize VPROFIT
SOLVE CROP_PRIMAL USING LP MAXIMIZING VPROFIT;

* Solve the PLANTING DUAL model using a Linear Programming Solver (see File=>Options=>Solvers)
*     to maximize VPROFIT
SOLVE CROP_DUAL USING LP MINIMIZING VREDCOST;
*Order does not matter!

* 6. CLick File menu => RUN (F9) or Solve icon and examine solution report in .LST file

* 7 . Dump all data and results to GAMS proprietary file storage .gdx and to Excel
Execute_Unload "HW6_Dual_Water.gdx";
* Dump the gdx file to an Excel workbook
Execute "gdx2xls HW6_Dual_Water.gdx"
* To open the GDX file in the GAMS IDE, select File => Open.
* In the Open window, set Filetype to .gdx and select the file.
