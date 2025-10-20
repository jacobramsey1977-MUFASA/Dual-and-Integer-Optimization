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
        s2 200/
* "Integer" variables free within 0 to 1 bounds. Same as "Binary Variables" statement below
* Leave values as is
   IntUpBnd(src) Upper bound on integer variables (#)
          /hrs 1,
          lrs 0,
          pp 1/
   IntLowBnd(src) Lower bound on integer variables (#)
        /hrs 0,
         lrs 0,
         pp 0/;

* 3. DEFINE the variables
VARIABLES I(src) binary decision to build or do prject from source src (1=yes 0=no)
          X(src,season) volume of water provided by source src (ac-ft per year)and season
          A         Acres irrigated
          PROFIT Net annual profit ($);

BINARY VARIABLES I;
* Non-negativity constraints
POSITIVE VARIABLES X, A;

* 4. COMBINE variables and data in equations

Equations
    VPROFIT    Objective: maximize net profit
    DEMAND(season) Satisfy irrigation demand each season
    CapLimit(src,season) Capacity constraint for each source
    DAMCHOICE   Only one reservoir can be built
    INFLOWLIMITL(season)  Reservoir inflow with Low Dam
    INFLOWLIMITH(season)  Reservoir inflow with High Dam
    PUMPINFLOW(season) Flow coming from the pump;

*Revenue minus capital and operating costs
VPROFIT..   PROFIT =E= 300 * A - SUM(src,CapCost(src)*I(src))-SUM((src,season), OpCost(src)*X(src,season));

*Each season's total water must meet irrigation demand
DEMAND(season)..    SUM(src, X(src,season)) =G= IrrigDemand(season) * A;

*Source capacity limits
CapLimit(src,season)..  X(src,season) =L= MaxCapacity(src) * I(src);

*Only one reservoir can be chosen
DAMCHOICE..     I('hrs') + I('lrs') =L= 1;

* Water use each season cannot exceed inflow + possible pump gain
INFLOWLIMITL(season)..    X('lrs',season) =L= RiverInflow(season) * I('lrs');

INFLOWLIMITH(season)..   X('hrs',season) =L= RiverInflow(season) * I('hrs');

PUMPINFLOW(season).. X('pp',season) =L= 365*I('pp')
* 2 ac-ft/day * 182.5 days (6 months) = 365 additional ac-ft seasonal inflow

* 5. DEFINE the MODEL from the EQUATIONS
MODEL IrrigationPlan /ALL/;

* 6. Solve the Model as an LP (relaxed IP)
SOLVE IrrigationPlan USING MIP MAXIMIZING PROFIT;

* 7. Display Results
DISPLAY A.L, I.L, X.L, PROFIT.L;


