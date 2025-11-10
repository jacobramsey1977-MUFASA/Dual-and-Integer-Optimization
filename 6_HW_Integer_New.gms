$ontext
CEE 6410 Fall 2025

A farmer needs to decide how to supply water for irrigation using two possible sources:
a reservoir built on the river or a lower river diversion with a pump.
The farmer can choose between two reservoir sizes — a high dam with 700 acre-feet capacity
or a low dam with 300 acre-feet

The pump adds an additional capital and operating cost but provides extra flow due to
groundwater seepage that increases the river flow by 2 acre-feet per day between the
reservoir and the pump site. Irrigation demand and river inflows vary across two
six-month seasons, and water stored in the reservoir must balance inflows and releases
between these periods.

Season,t        River Inflow, Qt (acft)         Irrigation Demand (acft/acre)
    1                    600                                    1.0
    2                    200                                    3.0

Integer version using INTEGER VARIABLES statement and SOLVE as MIP.

$offtext

* 1. DEFINE the SETS
SETS src water supply sources /hrs "HighDamReservoir", lrs "LowDamReservoir", pp "Pump"/
    season Season of the year / s1 "Season1", s2 "Season2"/;

* 2. DEFINE input data
PARAMETERS
   CapCost(src) capital cost ($ to build)
         /hrs 10000,
          lrs 6000,
          pp 8000/
   OpCost(src) operating cost ($ per ac-ft)
         /hrs 0,
          lrs 0,
          pp 20/
   MaxCapacity(src) Maximum capacity of source when built (ac-ft per year)
          /hrs 700,
          lrs 300,
          pp 401.5/
   IrrigDemand(season)  Irrigation Demand (ac-ft per year)
        /s1 1.0,
        s2 3.0/
    RiverInflow(season) River Inflow in acft
        /s1 600,
        s2 200/;

* 3. DEFINE the variables
VARIABLES 
          X(src,season) volume of water provided by source src (ac-ft per year)and season
          A         Acres irrigated
          S(season) storage per season
          R(season) The reservoir release downstream
          PROFIT Net annual profit ($)
          VREZ Integer Variable expressing whether the reservoir is built or not;

*Integer Variable expressing whether the reservoir is built or not (VREZ)
*I(src)is the binary decision to build or do prject from source src (1=yes 0=no)
BINARY VARIABLES I(src), VREZ;

* Non-negativity constraints
POSITIVE VARIABLES X, A, S, R;

* 4. COMBINE variables and data in equations
Equations
    VPROFIT    Objective: maximize net profit
    DEMAND(season) Satisfy irrigation demand each season
    CAPACITY(season) Pumping capacity per season.
    REZ Equation that determines whether the reservoir exists (1=yes 0=no)
    DAMCHOICE   Only one reservoir can be built
    SEASON1S    Calculates season 1 storage assuming initial storage is 0
    SEASON2S    Calculates season 2 storage assuming initial storage is 0
    STORAGE(season) Constraint on Storage
    AVAILABLEPUMPWATER(season) Flow available for the pump if there is a reservoir
    NONNEGATIVES(season) Enforce positive storage
    RCONSTRAINT1 Constrains R to prevent it from creating flow that doesn't exist
    RCONSTRAINT2 Constrains R to prevent it from creating flow that doesn't exist;

*Revenue minus capital and operating costs
VPROFIT..   PROFIT =E= 300 * A - SUM(src,CapCost(src)*I(src))-SUM((src,season), OpCost(src)*X(src,season));

* Seasonal irrigation demand requirements
DEMAND(season)..    SUM(src, X(src,season)) =E= IrrigDemand(season) * A;

* Pumping capacity limit ONLY (reservoirs unconstrained)
CAPACITY(season).. X('pp',season) =L= MaxCapacity('pp') * I('pp'); 

* Reservoir existence indicator
REZ..   VREZ =E= I('hrs') + I('lrs');

*Only one reservoir can be chosen
DAMCHOICE..     I('hrs') + I('lrs') =L= 1;

* Reservoir mass balances for each season
SEASON1S..  S('s1') =E= RiverInflow('s1')*(I('hrs') + I('lrs')) - X('hrs','s1') - X('lrs','s1') - R('s1');
SEASON2S..  S('s2') =E= S('s1') + RiverInflow('s2')*(I('hrs') + I('lrs')) - X('hrs','s2') - X('lrs','s2') - R('s2');


* Reservoir storage capacity limit (depends on selected reservoir)
STORAGE(season)..   S(season) =L= 700*I('hrs') + 300*I('lrs');

* Pump availability:
* 2 ac-ft/day * 182.5 days (6 months) = 365 additional ac-ft seasonal inflow
AVAILABLEPUMPWATER(season)..   X('pp',season) =L= R(season) + 365 + RiverInflow(season)*(1-VREZ);


* Minimum storage must remain nonnegative
NONNEGATIVES(season)..  S(season) =G= 0;

* Physical upper bound on reservoir releases each season
RCONSTRAINT1..  R('s1') =L= RiverInflow('s1') * VREZ;
RCONSTRAINT2..  R('s2') =L= S('s1') + RiverInflow('s2') * VREZ;

* 5. DEFINE the MODEL from the EQUATIONS
MODEL IrrigationPlan /ALL/;

* 6. Solve the Model as an LP (relaxed IP)
SOLVE IrrigationPlan USING MIP MAXIMIZING PROFIT;

* 7. Display Results
DISPLAY A.L, I.L, X.L, PROFIT.L;


