$eolCom #
* money in bln$ (1e9 $) and emissions in GtCO2 (1e9 tCO2)

*** NUMBER OF DECILES
* Default is 3 households (terciles, 5% / 35% / 60% of income). To run with one household, call GAMS with --ndec=1.
* For more deciles later: raise ndec and add the income shares of the extra deciles in the dec_share block below.
$if not set ndec $set ndec 3

*** PAYOUT OF THE GOVERNMENT BUDGET (two payout parts, each with its own shares)
* The government collects the capital and labour tax (TAX_REV) and the carbon revenue (P_EMI * E_RES) and pays the CDR providers (P_CDR * E_CDR) and the
* non-cash spending (g_noncash) out of it. The costs are charged to BOTH revenue sources in proportion to their size (pro rata, no source pays first).
* What is left, G, is paid out to the deciles as cash transfers in two parts, each with its own shares:
*   TRANSFER_TAX    = the capital and labour tax revenue after its share of the costs = G * TAX_REV / (TAX_REV + carbon revenue)
*   TRANSFER_CARBON = the carbon revenue after its share of the costs = G * carbon revenue / (TAX_REV + carbon revenue)
* Both parts have the same two options (equal = 1 / number of deciles, neutral = in proportion to income, dec_share). Defaults: neutral for the tax part, equal for the carbon part. Call GAMS with:
*   --transfer=equal|neutral   shares h_transfer of TRANSFER_TAX  (default neutral: everyone gets back in proportion to income)
*   --recycle=equal|neutral    shares h_carbon of TRANSFER_CARBON (default equal)
$if not set transfer $set transfer neutral
$if not set recycle $set recycle equal

*** SAVINGS
* Who decides how much is saved? Call GAMS with --savings=<option>:
*   euler (default):   every decile chooses its own savings S_DEC from the Euler equation (given the after-tax return on capital);
*                      in the last euler_end years the savings are set to keep capital growing with the population.
*                      Only in this mode do taxes on capital (and, with --labor_elas, on labour) distort.
*   planner:           one planner chooses total savings S (the earlier default); every decile pays its capital share of it.
*                      The capital tax is then not distortive: it only moves money between deciles. Kept as a control.
$if not set savings $set savings euler

*** SCENARIO SWITCHES (used for the fiscal sanity checks, all defaults = behaviour as before)
* --tau_k=<x>         fixed capital tax rate (0 to 1), used when --ktax=fixed
* --ktax=fixed|free|path   fixed (default): tax rate = tau_k. free: the government chooses ONE constant rate for all periods, between 0 and 1.
*                     path: the government chooses the rate separately for every year (0 to 1), as --ltax=path does for the labour tax
* --ktax_max=<x>     upper limit of the chosen capital tax rate (default 1 = 100 %), used when --ktax=free or path; e.g. --ktax_max=0.5 caps it at 50 %
* --ktax_first=<x>   fix the capital tax of the first year (2026) at x (0 to 1), used when --ktax=path or free; default -1 = not fixed, the government chooses it.
*                     The first-year tax falls on the capital stock that already exists and no household decision depends on it.
* --iota=<x>          inequality aversion WITHIN a period (default 1.45). The curvature ACROSS time is eta_time (in the Euler equation)
* --capskew=<f>       share f (0 to 1) of decile 1's capital ownership is moved to the top decile (capital more concentrated than income).
*                     f = 1: decile 1 owns nothing (can make the Euler mode infeasible: a household without assets cannot borrow)
* --cap_d1=<x>, --cap_d2=<x>, --cap_d3=<x>   capital ownership shares of the three deciles (fractions, e.g. 0, 0.1, 0.9). All three must be given and
*                     must sum to 1. They replace the income shares and --capskew (capskew alone can only move decile 1's share to decile 3).
*                     Default: not set, ownership = income share (5 % / 35 % / 60 %). A share of 0 for decile 1 may make the Euler mode infeasible (see capskew).
* --gfloor=0|1        1 (default): the government balance G (cash transfers) cannot be negative
* --carbon_budget=<x> carbon budget in GtCO2 (default 1000). A very large number (e.g. 1e6) means no climate policy
* --nocarbon=0|1     1: abatement and CDR switched off (MIU = 0, E_CDR = 0, no carbon price). A large carbon budget alone is NOT enough:
*                     the carbon price is also a source of government revenue, so the solver still uses it (MIU > 0) when taxes are needed
* --horizon=<n>       number of model periods (default 100). The world "ends" after the last period, so households (Euler) save as if it
*                     continued while the planner wants to run capital down at the end. This makes the government choose a small
*                     capital tax even with nothing to redistribute. Using a longer model horizon (e.g. 150) moves this end effect
*                     out of the first 100 periods, which are the ones reported (set trep) and used in the summary file.
* --borrow=0|1       1: deciles may borrow (negative savings and negative capital). Default 0. Diagnostic for the no-borrowing corner
* --htm_n=<k>       the k poorest deciles do not choose their savings (Euler equation) but follow a fixed rule of thumb: they save the share s_htm
*                   of their income (default k = 0: off). Only in euler mode. Same idea as the hand-to-mouth deciles of the reference model.
* --htm_kappa=<x>   saving rate of a rule-of-thumb decile = x percent of the balanced-growth saving rate (delta + pop_growth) * K0 / Y0
*                   (default 40, as in the reference model). The same x for every rule-of-thumb decile, unless a decile has its own value:
* --htm_kappa_d1=<x>, --htm_kappa_d2=<x>, --htm_kappa_d3=<x>   own x for decile 1, 2 or 3 (add a line below for more deciles)
* --labor_elas=<x>  labour supply elasticity phi times 100 (default 0 = labour supply fixed, the labour tax is then a lump sum). With x > 0 (at least 10)
*                   households choose their hours: hours = [PASSTHROUGH * (1 - labour tax) / (1 - tau_l0)]^phi, 1 at the baseline tax schedule
*                   (same formula and switch name as in the reference model). Hours enter production and wage income; welfare counts the free
*                   time gained (GHH preferences: consumption minus the change in the effort cost). So a labour tax now distorts.
* --ltax=fixed|free|path   fixed (default): labour tax rate = tau_l, the same for all deciles. free: the government chooses ONE constant rate (0 to 0.95)
*                     path: the government chooses the rate separately for every year (0 to 0.95), the same for all deciles. Lets the labour tax follow
*                     the carbon revenue over time (with free the rate cannot change over time)
* --tau_l=<x>         fixed labour tax rate (0 to 0.95), used when --ltax=fixed (default 0)
* --gshare=<x>      non-cash government spending in percent of a fixed GDP path (default 0 = none). The path is the initial GDP (100 trillion $) times the
*                   population index L(t), so it does not react to the policy. Taken from the capital, labour and carbon revenue together with the CDR payments (G >= 0 must hold if --gfloor=1)
* --cdr=0|1         0: carbon dioxide removal switched off (E_CDR = 0), abatement and the carbon price stay. Default 1 (CDR allowed)
* --netneg=0|1     0 (default): no net negative emissions, E(t) >= 0 in every period, so carbon dioxide removal can only offset the residual emissions of
*                   the same period (once the budget is used up, net emissions stay at zero). 1: E(t) may be negative (CDR can exceed residual emissions).
*                   Results made before this switch existed (until 2026-11-27) correspond to --netneg=1
* --budget_path=0|1 0 (default): the carbon budget limits the total over the whole horizon. With --netneg=1 the cumulative emissions may then overshoot the budget
*                   in between, if later net negative emissions bring the total back. 1: the cumulative emissions up to EVERY period must stay under the budget
*                   (no overshoot). With --netneg=0 both give the same result (cumulative emissions never fall)
* --budget_cut=<x>  carbon budget as a percent cut of the cumulative business-as-usual emissions over the whole horizon (no abatement, no CDR).
*                   E.g. 50 = half of the BAU emissions. Overrides --carbon_budget. Not set by default.
* --budget_years=<n>  carbon budget = n years of current emissions: n times the business-as-usual emissions of the first period (40 GtCO2, so n = 20 gives
*                   800 GtCO2). Overrides --carbon_budget (and --budget_cut). Not set by default.
* --emi_end=<n>     net emissions must be zero (E <= 0) after period n (default 0 = off). With n = 100 the whole carbon budget has to be used inside the reported
*                   window (2026-2125) and cannot be pushed to the end of the horizon (end-of-horizon effect seen in E02 with --cap_d1/2/3 = 0/0.1/0.9: 22 Gt emitted
*                   in period 176, the first period with pinned savings, see euler_end)
* --runid=<name>    name of the output files (default results)
$if not set gshare $set gshare 0
$if not set cdr $set cdr 1
$if not set netneg $set netneg 0
$if not set budget_path $set budget_path 0
$if not set tau_k $set tau_k 0
$if not set ktax_max $set ktax_max 1
$if not set ktax_first $set ktax_first -1
$if not set ktax $set ktax fixed
$if not set iota $set iota 1.45
$if not set capskew $set capskew 0
$if not set gfloor $set gfloor 1
$if not set carbon_budget $set carbon_budget 1000
$if not set euler_end $set euler_end 25
$if not set nocarbon $set nocarbon 0
$if not set borrow $set borrow 0
$if not set htm_n $set htm_n 0
$if not set htm_kappa $set htm_kappa 40
$if not set labor_elas $set labor_elas 0
$if not set ltax $set ltax fixed
$if not set tau_l $set tau_l 0
$if not set emi_end $set emi_end 0
$if not set horizon $set horizon 100
$if not set runid $set runid results

*** SETS
Sets    t 'time' /1*%horizon%/,
        d 'deciles' /d1*d%ndec%/,
        f 'economic flow' /emi, cdr/; #emission reduction/carbon tax, carbon removal

** last period (used for the terminal condition on capital)
Set tlast(t) 'last period';
tlast(t) = yes$(ord(t) = card(t));

** reporting window: the first 100 periods, also when the model horizon is longer (see --horizon)
Set trep(t) 'periods used in the summary file';
trep(t) = yes$(ord(t) <= 100);

** decile alias
Alias   (d,dd);

** time alias (cumulative carbon budget, --budget_path=1)
Alias   (t,tt);

** rule-of-thumb deciles (--htm_n): the htm_n poorest deciles follow a fixed saving rule (set from the switch; empty by default)
Set htm(d) 'deciles that follow the fixed saving rule instead of the Euler equation';
htm(d) = yes$(ord(d) <= %htm_n%);

*** PARAMETERS
Scalars t0 'initial year' /2025/,
        a_cdr 'baseline cost of CDR in $/tCO2' /100/,
        b_cdr 'marginal removal cost in $/tCO2' /100/,
        b_emi 'marginal abatement cost at full abatement (MIU = 1)in $/tCO2' /500/,
        carbon_budget 'carbon budget in GtCO2' /%carbon_budget%/,
        iota 'inequality aversion: curvature of welfare across deciles within a period' /%iota%/,
        eta_time 'curvature of welfare across time (intertemporal; used in the Euler equation)' /1.45/,
        time_pref 'pure rate of social time preference' /0.015/;        #welfare weight on future gen vs current gen

*** GROWTH MODEL PARAMETERS: production Y = A * K^alpha * L^(1-alpha), capital K(t+1) = (1-delta)*K(t) + S(t)
Scalars alpha 'capital share in Cobb-Douglas production' /0.3/,
        delta 'annual depreciation rate of capital' /0.08/,     #share of the capital stock that wears out each year
        k_y0  'initial capital-output ratio K(0)/Y(0)' /2.8/,   #target range 2.5-3.5; 2.8 is close to what the model itself settles at (K/Y about 2.9), so no jump or dip at the start
        pop_growth 'annual growth rate of the population (labour)' /0.005/,     #set to 0 for constant labour
        A     'total factor productivity (calibrated below)',
        K0    'initial capital stock in bln$ (calibrated below)',
        k_term 'minimum capital-output ratio K/Y in every period and after the last period' /2.75/,
        tau_k0 'capital tax rate on the return net of depreciation (input when --ktax=fixed; 0 = no capital tax)' /%tau_k%/,
        ktax_max 'upper limit of the capital tax rate when the government chooses it (--ktax_max, default 1)' /%ktax_max%/,
        ktax_first 'capital tax fixed in the first year (--ktax_first; -1 = not fixed)' /%ktax_first%/,
        sw_ktax_free 'switch set below from --ktax: 1 = the government chooses the capital tax (free or path), 0 = fixed to tau_k0',
        sw_ktax_path 'switch set below from --ktax: 1 = the chosen capital tax may differ between years (path), 0 = one constant rate',
        sw_budget_path 'switch set below from --budget_path: 1 = carbon budget on the cumulative emissions at every period, 0 = one constraint on the total over the horizon',
        sw_logwelf 'switch: 1 if iota = 1 (log aggregation across deciles)',
        c_scale 'unit of consumption used inside the welfare aggregation (numerical scaling only)' /1e4/,
        sw_planner 'switch set below from --savings: 1 = planner chooses savings, 0 = households choose',
        sw_euler   'switch set below from --savings: 1 = households choose savings with the Euler equation, 0 = planner',
        time_pref_hh 'pure rate of time preference of the households (used in the Euler equation)',
        euler_end 'number of years at the end of the horizon in which savings are not chosen but set to keep capital growing with population (--euler_end=<n>)' /%euler_end%/;

Parameters
        year(t) 'calendar year',
        L(t) 'labour = population index, 1 in the first period (exogenous)',
        dec_share(d) 'share of decile d in baseline income and in investment',
        cap_share(d) 'share of decile d in total capital stock in the first period (input data); later the stocks K_DEC evolve on their own',
        lab_share(d) 'share of decile d in total labour, i.e. in wage income (calibrated below)',
        sigma(t) 'carbon intensity of economy in tCO2/$',       #for every dollar of GDP, sigma tCO2 are emitted
        y0(t,d) 'initial income of decile d in year t in billion $',
        eta(f) 'distribution elasticity of flow f',  #how unequally flows are distributed across deciles
        w(t,d,f) 'share of economic flow f accruing to decile d',
        tau_l0(d) 'labour tax rate of decile d (input, fixed for now; 0 = no labour tax)',      
        g_noncash(t) 'non-cash government spending (public services) in bln$, predetermined path (0 for now)',
        h_transfer(d) 'shares of decile d in TRANSFER_TAX, the transfers financed by the capital and labour tax (set by the switch transfer, must sum to 1)',
        h_carbon(d) 'shares of decile d in TRANSFER_CARBON, the carbon payout (set by the switch recycle, must sum to 1)',
        ets(t) 'cap on total emissions in GtCO2';

** define parameters
year(t) = t0 + t.val;  #year 2026-2125 ???
sigma(t) = 4 * 1e-4;
ets(t) = 1e5;

* INCOME SHARES OF HH:
$ifthen %ndec%==1
dec_share('d1') = 1;
$elseif %ndec%==3
dec_share('d1') = 0.05;
dec_share('d2') = 0.35;
dec_share('d3') = 0.60;
$else
$error Add the income shares of the deciles to the dec_share block for this value of ndec
$endif

* CAPITAL OWNERSHIP OF HH: share of the capital stock owned by decile d, must sum to 1.
* In the reference model this is data (decile share of capital income). For now it is set equal to the income share (neutral);
* replace the numbers below with real data later (e.g. capital more concentrated at the top than income).
* With --capskew=1 the lowest decile owns nothing and its share is moved to the top decile (capital more concentrated than income).
$ifthen %ndec%==1
cap_share('d1') = 1;
$elseif %ndec%==3
cap_share(d) = dec_share(d);
cap_share('d3') = cap_share('d3') + %capskew% * cap_share('d1');
cap_share('d1') = (1 - %capskew%) * cap_share('d1');
* --cap_d1/--cap_d2/--cap_d3: ownership shares given directly (override income share and capskew); the check below aborts if they do not sum to 1
$if set cap_d1 cap_share('d1') = %cap_d1%;
$if set cap_d2 cap_share('d2') = %cap_d2%;
$if set cap_d3 cap_share('d3') = %cap_d3%;
$else
$error Add the capital ownership shares of the deciles to the cap_share block for this value of ndec
$endif
y0(t,d) = dec_share(d) * 100 * 1e3; # 100 trillion $ GDP (100 bln * 1e3 = 100 trillion $), split by decile. Now only used for calibration and for the shares w

** labour: exogenous population path, an index that is 1 in the first period and grows by pop_growth per year.
** Kept on its own line so that it can later be replaced by an endogenous labour variable.
L(t) = (1 + pop_growth)**(t.val - 1);   #L=1 in first period (L is whole workforce, not one person as unit -> WAGE is per workforce)

** carbon budget as a percent cut of the business-as-usual emissions (--budget_cut): BAU emissions = sigma * (fixed GDP path) summed over all periods,
** with the fixed GDP path = initial GDP * L(t), the same path that --gshare uses. Overrides --carbon_budget.
Scalar bau_emissions 'cumulative business-as-usual emissions over the horizon in GtCO2 (fixed GDP path, no abatement)';
bau_emissions = sum(t, sigma(t) * sum(d, y0('1',d)) * L(t));
$if set budget_cut carbon_budget = (1 - %budget_cut% / 100) * bau_emissions;
$if set budget_years carbon_budget = %budget_years% * sigma('1') * sum(d, y0('1',d)) * L('1');

** calibration of production: A and initial capital K0
** K0 follows from the capital-output ratio; A is chosen so that output in period 1 equals the old exogenous income (100 trillion $)
K0 = k_y0 * sum(d, y0('1',d));
A  = sum(d, y0('1',d)) / (K0**alpha * L('1')**(1 - alpha));

** factor ownership: who supplies the labour and who owns the capital
** The labour share of each decile is what is left once its capital ownership is taken into account, such that
** alpha * cap_share(d) + (1 - alpha) * lab_share(d) = dec_share(d). Then wage income plus capital income of decile d
** add up to exactly dec_share(d) times output.
abort$(abs(sum(d, cap_share(d)) - 1) > 1e-9) "cap_share must sum to 1";
lab_share(d) = (dec_share(d) - alpha * cap_share(d)) / (1 - alpha);
abort$(smin(d, lab_share(d)) < 0) "cap_share is too large for some decile: its labour share would be negative";

** terminal condition on capital (equations eq_k_floor and eq_terminal below). A finite horizon tempts the agent to eat up the
** capital stock in the last decades (capital has no value after period T). So capital must stay at least k_term * output,
** also for the stock left after the last period. k_term = 2.75 is just below the initial ratio (2.8) and below the ratio the model
** chooses by itself (K/Y of about 2.8-3.0), so the floor does not bind in the middle of the horizon, only at the end.
** Reference: steady-state ratio of a Ramsey model without productivity growth is alpha/(delta+time_pref) = 3.16.
** A target above the path the model chooses forces a sudden saving spike in the last period (tested with 3.16: sav. rate 42% in the last year).

** DISTRIBUTION OF ECONOMIC FLOWS:
eta("emi") = 0.8;       #regressive distribution of abatement costs (poor bear larger share than income share)
eta('cdr') = 2;         #distribution of carbon removal (CDR profits go disproportionately to rich)

** SHARE OF ECONMIC FLOW ACCRUING TO DECILE:
w(t,d,'emi') = y0(t,d)**eta('emi') / sum(dd,(y0(t,dd)**eta('emi')));
w(t,d,'cdr') = y0(t,d)**eta('cdr') / sum(dd,(y0(t,dd)**eta('cdr')));

$if set neutral_cdr w(t,d,'cdr') = y0(t,d) / sum(dd,y0(t,dd)); w(t,d,'emi') = y0(t,d) / sum(dd, y0(t,dd)); #sets distribution of CDR revenues and abatement costs to be proportional to income (neutral distribution)

** GOVERNMENT: taxes, non-cash spending and payout shares
* currently, taxes start at zero, so the model behaves as before. Later the capital tax can be chosen by the government.
tau_l0(d) = 0;
g_noncash(t) = %gshare% / 100 * sum(d, y0('1',d)) * L(t);       #--gshare percent of the fixed GDP path (initial GDP * L(t)); with 0, all revenue is paid out as cash transfers

* SHARES OF THE TWO CASH TRANSFERS (see the top of the file). In the reference model these are measured shares (more to the poorer deciles): replace with such data later.
* neutral = in proportion to income, equal = the same amount for every decile. Both must sum to 1.
$ifthen "%transfer%"=="equal"
h_transfer(d) = 1 / card(d);
$elseif "%transfer%"=="neutral"
h_transfer(d) = dec_share(d);
$else
$error Unknown value for --transfer. Use equal or neutral.
$endif
$ifthen "%recycle%"=="equal"
h_carbon(d) = 1 / card(d);
$elseif "%recycle%"=="neutral"
h_carbon(d) = dec_share(d);
$else
$error Unknown value for --recycle. Use equal or neutral.
$endif
abort$(abs(sum(d, h_transfer(d)) - 1) > 1e-9) "h_transfer must sum to 1";
abort$(abs(sum(d, h_carbon(d)) - 1) > 1e-9) "h_carbon must sum to 1";

* capital tax: fixed to tau_k0 or chosen by the government (see top of the file)
sw_ktax_path = 0;
$ifthen "%ktax%"=="fixed"
sw_ktax_free = 0;
$elseif "%ktax%"=="free"
sw_ktax_free = 1;
$elseif "%ktax%"=="path"
sw_ktax_free = 1;
sw_ktax_path = 1;
$else
$error Unknown value for --ktax. Use fixed, free or path.
$endif

* inequality aversion of exactly 1 means log utility across deciles (the power formula divides by 1 - iota)
sw_logwelf = 1$(abs(iota - 1) < 1e-9);

* savings switch (see top of the file)
$ifthen "%savings%"=="planner"
sw_planner = 1;
sw_euler   = 0;
$elseif "%savings%"=="euler"
sw_planner = 0;
sw_euler   = 1;
$else
$error Unknown value for --savings. Use planner or euler.
$endif

* carbon budget over the whole horizon or at every period (see top of the file)
$ifthen "%budget_path%"=="0"
sw_budget_path = 0;
$elseif "%budget_path%"=="1"
sw_budget_path = 1;
$else
$error Unknown value for --budget_path. Use 0 or 1.
$endif
$if not "%netneg%"=="0" $if not "%netneg%"=="1" $error Unknown value for --netneg. Use 0 or 1.

* saving rate of every rule-of-thumb decile: htm_kappa(d) percent of the saving rate on a balanced growth path (K/Y = k_y0).
* htm_kappa(d) is --htm_kappa for all deciles; a decile can get its own value with --htm_kappa_d<k>. Only used for deciles in htm.
Parameters htm_kappa(d) 'saving rate of a rule-of-thumb decile in percent of the balanced-growth saving rate',
           s_htm(d)     'saving rate (share of income) of decile d if it follows the rule of thumb';
htm_kappa(d) = %htm_kappa%;
$if set htm_kappa_d1 htm_kappa(d)$(ord(d) = 1) = %htm_kappa_d1%;
$if set htm_kappa_d2 htm_kappa(d)$(ord(d) = 2) = %htm_kappa_d2%;
$if set htm_kappa_d3 htm_kappa(d)$(ord(d) = 3) = %htm_kappa_d3%;
s_htm(d) = htm_kappa(d) / 100 * (delta + pop_growth) * K0 / sum(dd, y0('1',dd));
abort$(card(htm) > 0 and not sw_euler) "--htm_n needs --savings=euler (in planner mode the planner chooses the savings)";

* labour supply (--labor_elas) and labour tax (--ltax, --tau_l)
* tau_l0(d) (above) is the BASELINE labour tax schedule: hours are 1 when the tax equals it, and the effort cost is measured against it.
* The tax actually applied is tau_l_fixed (--ltax=fixed) or chosen by the government (--ltax=free: one constant rate, --ltax=path: one rate per year).
Scalars labor_phi    'elasticity of hours with respect to the net wage (Frisch, no income effect): --labor_elas / 100' /0/,
        sw_labor     'switch: 1 = households choose their hours (labor_phi > 0), 0 = hours fixed at 1',
        sw_ltax_free 'switch set below from --ltax: 1 = the government chooses the labour tax (free or path), 0 = fixed to tau_l_fixed',
        sw_ltax_path 'switch set below from --ltax: 1 = the chosen labour tax may differ between years (path), 0 = one constant rate',
        tau_l_fixed  'labour tax rate used when --ltax=fixed (same for all deciles)' /%tau_l%/,
        eps_transfer 'in bln$, added to the total revenue in eq_transfer_tax so that the division is defined when the revenue is zero (G is zero then as well)' /1/;
labor_phi = %labor_elas% / 100;
sw_labor  = 1$(labor_phi > 0);
abort$(labor_phi > 0 and labor_phi < 0.1) "--labor_elas must be 0 (off) or at least 10 (phi >= 0.1): the leisure term has the exponent 1 + 1/phi";
sw_ltax_path = 0;
$ifthen "%ltax%"=="fixed"
sw_ltax_free = 0;
$elseif "%ltax%"=="free"
sw_ltax_free = 1;
$elseif "%ltax%"=="path"
sw_ltax_free = 1;
sw_ltax_path = 1;
$else
$error Unknown value for --ltax. Use fixed, free or path.
$endif

* households are as patient as the planner (same rate as in the welfare function); can be set to a different value later
time_pref_hh = time_pref;

***VARIABLES
Variables
        MC_EMI(t) 'marginal costs of abatement',
        MC_CDR(t) 'marginal costs of carbon removal',
        P_EMI(t) 'carbon price on residual emissions',
        P_CDR(t) 'price of carbon removal',
        E_RES(t) 'residual emissions in GtCO2',
        E_CDR(t) 'carbon dioxide removal in GtCO2',
        COST_EMI(t) 'cost of emission reduction in bln$',
        COST_CDR(t) 'cost of carbon removal in bln$',
        E(t) 'total net emissions in GtCO2',
        
        Y_PROD(t) 'gross output from Cobb-Douglas production in bln$, before climate policy',
        PASSTHROUGH(t) 'share of gross output left for wages and capital after the carbon cost (1 = no carbon cost)',     
        WAGE(t) 'wage per unit of labour (per hour worked, in efficiency units) in bln$',
        HOURS(t,d) 'hours worked by decile d, relative to the baseline tax schedule (1 if labour supply is fixed)',
        RK(t) 'return on capital per bln$ of capital (rental rate)',
        Y(t,d) 'final income of decile d in bln$ (share of gross output plus policy terms)',
        C(t,d) 'consumption of decile d in bln$ (income minus its savings)',      #the Euler equation and welfare use X (= C if labour supply is fixed)
        X(t,d) 'consumption of decile d plus the free time it gains, in bln$ (GHH composite; welfare and Euler equation)',
        G(t) 'governmental fiscal balance in bln$',     #cash transfers = tax revenue + carbon revenue - CDR payments - non-cash spending
        TRANSFER_TAX(t) 'part of the cash transfers that comes from the capital and labour tax revenue, after its share of the CDR payments and the non-cash spending, in bln$',
        TRANSFER_CARBON(t) 'part of the cash transfers that comes from the carbon revenue (carbon payout), after its share of the CDR payments and the non-cash spending, in bln$',
        CAGG(t) 'consumption aggregated over the deciles (inequality aversion iota) in bln$',
        TAU_K(t) 'capital tax rate',        #fixed to tau_k0 for now
        TAU_L(t,d) 'labour tax rate of decile d',       #fixed to tau_l_fixed, or one rate chosen by the government (--ltax=free)
        TAX_REV(t) 'revenue from capital and labour taxes in bln$',
        GDP(t) 'total income of economy in bln$ = sum of decile incomes',       # 100 trillion $
        K(t) 'capital stock at the start of period t in bln$ (sum of the capital stocks of the deciles)',      #state variable
        S(t) 'savings = investment in bln$ (sum of the savings of the deciles)',      #in planner mode the planner chooses it
        K_DEC(t,d) 'capital stock owned by decile d at the start of period t in bln$',      #state variable
        S_DEC(t,d) 'savings = investment of decile d in bln$',      #in planner mode: capital share of d times S
        MIU(t) 'controlled fraction of emissions (abatement rate)',     #decision variable
        WELFARE 'objective variable';

** BOUND variables
C.lo(t,d) = 1e-6;       #consumption stays positive (it enters a fractional power in welfare)
X.lo(t,d) = 1e-6;       #same for the composite X that is used in welfare and the Euler equation
K.lo(t) = 1e-6;     #strictly positive, since K enters a fractional power
Y_PROD.lo(t) = 1;   #gross output is about 1e5 bln$ at a solution; the bound only keeps the solver away from Y_PROD = 0, where eq_passthrough divides by it
RK.lo(t) = 0;       #marginal product of capital is never negative at a solution; keeps the log of the gross return in eq_euler defined during the search
K.fx('1') = K0;     #initial capital stock is given
S.lo(t) = 0;        #upper bound S <= GDP is the equation eq_invest_cap
K_DEC.lo(t,d) = 0;       #can be zero (with --capskew=1 decile 1 owns no capital). Total K stays strictly positive
CAGG.lo(t) = 1e-6;
CAGG.l(t) = sum(d, y0('1',d)) / card(d);
G.lo(t)$(%gfloor% = 1) = 0;       #cash transfers cannot be negative
K_DEC.fx('1',d) = cap_share(d) * K0;        #initial capital stock of every decile is given by its ownership share
S_DEC.lo(t,d) = 0;
* --borrow=1: a decile may save less than zero (and hold negative capital = debt). Only used to check whether a result is just the no-borrowing corner
S_DEC.lo(t,d)$(%borrow% = 1) = -inf;
K_DEC.lo(t,d)$(%borrow% = 1) = -inf;

** starting values for the solver (a decent guess: replace depreciation, no growth)
K.l(t) = K0;
S.l(t) = delta * K0;
K_DEC.l(t,d) = cap_share(d) * K0;
S_DEC.l(t,d) = delta * cap_share(d) * K0;
* the Euler equation contains log(C): start from sensible incomes and consumption (only in euler mode, so planner mode is unchanged)
Y.l(t,d)$(sw_euler or %nocarbon% = 1) = y0('1',d);
C.l(t,d)$(sw_euler or %nocarbon% = 1) = y0('1',d) - delta * cap_share(d) * K0;
X.l(t,d)$(sw_euler or %nocarbon% = 1) = C.l(t,d);
HOURS.l(t,d) = 1;
*
Y_PROD.l(t) = sum(d, y0('1',d));
GDP.l(t) = sum(d, y0('1',d));
PASSTHROUGH.l(t) = 1;       #no carbon cost as a first guess
WAGE.l(t) = (1 - alpha) * sum(d, y0('1',d)) / L('1');
RK.l(t) = alpha * sum(d, y0('1',d)) / K0;
E_CDR.lo(t) = 0;
E_CDR.up(t) = 10; #in GtCO2
E_RES.lo(t) = 0;        
MIU.lo(t) = 0;
MIU.up(t) = 1;
MIU.fx(t)$(%nocarbon% = 1) = 0;        #fiscal sanity checks without any climate policy
E_CDR.fx(t)$(%nocarbon% = 1) = 0;
E_CDR.fx(t)$(%cdr% = 0) = 0;        #--cdr=0: no carbon removal, abatement and carbon price stay
E.lo(t)$(%netneg% = 0) = 0;         #--netneg=0: no net negative emissions (E = E_RES - E_CDR >= 0), CDR only offsets residual emissions of the same period
E.up(t)$(%emi_end% > 0 and ord(t) > %emi_end%) = 0;         #--emi_end=<n>: no positive net emissions after period n (budget cannot be pushed to the end of the horizon)
* capital tax: fixed to tau_k0, or (--ktax=free) chosen by the government between 0 and ktax_max (default 1; one constant rate, see eq_tau_const), or (--ktax=path) one rate per year
TAU_K.fx(t)$(not sw_ktax_free) = tau_k0;
TAU_K.lo(t)$(sw_ktax_free) = 0;
TAU_K.up(t)$(sw_ktax_free) = ktax_max;
TAU_K.fx('1')$(sw_ktax_free and ktax_first >= 0) = ktax_first;        #--ktax_first: the rate of the first year is an input
TAU_K.l(t) = tau_k0;
* labour tax: fixed to tau_l_fixed, or (--ltax=free) chosen by the government (one constant rate for all deciles and periods, see eq_tau_l_const).
* Without labour supply (--labor_elas=0) it is a lump sum and a free rate would run to its upper bound; the bound 0.95 keeps the net wage positive.
TAU_L.fx(t,d)$(not sw_ltax_free) = tau_l_fixed;
TAU_L.lo(t,d)$(sw_ltax_free) = 0;
TAU_L.up(t,d)$(sw_ltax_free) = 0.95;
TAU_L.l(t,d) = tau_l_fixed;
* hours: fixed to 1 without labour supply; otherwise bounds as in the reference model (PASSTHROUGH enters a fractional power, so it needs a floor)
HOURS.fx(t,d)$(not sw_labor) = 1;
HOURS.lo(t,d)$(sw_labor) = 1e-3;
HOURS.up(t,d)$(sw_labor) = 3;
PASSTHROUGH.lo(t)$(sw_labor) = 1e-3;

Equations
        eq_capital_dec 'capital accumulation of decile d',
        eq_k_pool 'total capital = sum of the capital of the deciles',
        eq_s_pool 'total savings = sum of the savings of the deciles',
        eq_s_split 'planner mode: savings of decile d = capital share of d times total savings',
        eq_euler 'euler mode: Euler equation of decile d (consumption growth follows the after-tax return on capital)',
        eq_s_pin 'euler mode: savings of decile d in the last years of the horizon',
        eq_s_htm 'euler mode: rule-of-thumb deciles save a fixed share of their income',
        eq_invest_cap 'investment cannot exceed output',
        eq_terminal 'terminal condition on capital',
        eq_k_floor 'minimum capital-output ratio in every period',
        eq_production 'Cobb-Douglas production',
        eq_passthrough 'share of output left after the carbon cost',
        eq_wage 'wage = marginal product of labour',
        eq_return_capital 'return on capital = marginal product of capital',
        eq_decile_income 'decile income',
        eq_consumption 'decile consumption',
        eq_tax_revenue 'revenue from capital and labour taxes',
        eq_tau_const 'free capital tax: same rate in every period',
        eq_tau_l_const 'free labour tax: same rate in every period and for every decile',
        eq_tau_l_dec 'labour tax path: same rate for every decile within a period',
        eq_hours 'hours worked by decile d (labour supply decision, only if labor_elas > 0)',
        eq_x 'composite of consumption and free time (only if labor_elas > 0)',
        eq_x_off 'composite = consumption if labour supply is fixed',
        eq_cagg 'aggregation of the decile consumption within a period (power mean with exponent 1 - iota)',
        eq_cagg_log 'same for iota = 1 (geometric mean)',
        eq_gov_balance 'governmental balance',
        eq_transfer_tax 'part of the cash transfers from the capital and labour tax revenue (pro rata)',
        eq_transfer_carbon 'carbon payout = rest of the cash transfers',
        eq_total_income 'total income',
        eq_res_emissions 'residual emissions',
        eq_total_emissions 'total emissions',
        eq_carbon_budget 'carbon budget over the whole horizon',
        eq_carbon_budget_path 'carbon budget on the cumulative emissions up to every period',
        eq_cap_and_trade 'cap and trade',
        eq_cdr_cost 'cost of carbon removal',
        eq_emi_cost 'cost of emission reduction',
        eq_cdr_marg_cost 'marginal costs of carbon removal',
        eq_emi_marg_cost 'marginal costs of abatement',
        eq_price_emi 'price on residual emissions',
        eq_price_cdr 'price of carbon removal',
        eq_welfare 'objective function';
        
*** ECONOMY equations
* capital and investment (new): every decile has its own capital stock; the total is the sum. Adding the equations below over the deciles gives
* the old equation for K, so nothing changes in the aggregate.
eq_capital_dec(t,d)$(ord(t) < card(t)).. K_DEC(t+1,d) =E= (1 - delta) * K_DEC(t,d) + S_DEC(t,d);        #part of the stock depreciates, savings add new capital
eq_k_pool(t)..          K(t) =E= sum(d, K_DEC(t,d));
eq_s_pool(t)..          S(t) =E= sum(d, S_DEC(t,d));

* planner mode (--savings=planner): the planner chooses total savings S; the owners of the capital pay for it in proportion to their capital share.
* With cap_share = dec_share (the default) this is the same split as before (dec_share * S).
eq_s_split(t,d)$(sw_planner).. S_DEC(t,d) =E= cap_share(d) * S(t);

* euler mode (--savings=euler): every decile chooses its own savings S_DEC. A household that saves one unit in t gets back, in t+1, the
* undepreciated unit plus the return on capital after tax: R(t+1) = 1 - delta + (1 - TAU_K) * RK + TAU_K * delta (the capital tax is
* paid on the return net of depreciation, as in eq_decile_income). It saves until giving up one unit of consumption today is worth exactly
* what R(t+1) units of consumption tomorrow are worth, discounted at time_pref_hh. For utility X^(1-eta_time)/(1-eta_time)
* (as in eq_welfare) this gives, in logs: log X(t+1) - log X(t) = (log R(t+1) - log(1 + time_pref_hh)) / eta_time.
* X is consumption plus the free time gained (X = C if labour supply is fixed; with GHH preferences the Euler equation holds for X).
* The household takes prices, taxes and transfers as given. X is the total of the decile (not per person), as in eq_welfare.
* The equation links t to t+1, so it is imposed up to the period euler_end years before the end; after that eq_s_pin applies.
eq_euler(t,d)$(sw_euler and ord(t) <= card(t) - euler_end and not htm(d))..
        log(X(t+1,d)) - log(X(t,d)) =E= (log(1 - delta + (1 - TAU_K(t+1)) * RK(t+1) + TAU_K(t+1) * delta) - log(1 + time_pref_hh)) / eta_time;

* in the last euler_end years (no future to plan for) every decile saves just enough to keep its capital growing with the population
* (K_DEC(t+1) = (1 + pop_growth) * K_DEC(t), i.e. savings = (delta + pop_growth) * capital). Same idea as in the reference model,
* where the saving rate is pinned to a long-run rate in the last 25 years. Replaces eq_k_floor and eq_terminal of the planner.
eq_s_pin(t,d)$(sw_euler and ord(t) > card(t) - euler_end and not htm(d)).. S_DEC(t,d) =E= (delta + pop_growth) * K_DEC(t,d);

* rule-of-thumb deciles (--htm_n): they do not follow the Euler equation or the end-of-horizon rule, they save a fixed share of their income
* in every period (S_DEC is in bln$, so this is an equation; in the reference model the saving rate S is fixed). The capital they build with
* it follows eq_capital_dec as for everybody else.
eq_s_htm(t,d)$(sw_euler and htm(d)).. S_DEC(t,d) =E= s_htm(d) * Y(t,d);

eq_invest_cap(t)$(sw_planner)..      S(t) =L= GDP(t);        #0 <= S <= Y (in euler mode C > 0 does this for every decile)

* capital floor in every period (see terminal condition remarks above): prevents running capital down towards the end
eq_k_floor(t)$(sw_planner)..         K(t) =G= k_term * Y_PROD(t);      #gross output, not GDP: otherwise the agent could lower the floor by spending more on abatement

* terminal condition: the stock left after the last period, K(T+1) = (1-delta)*K(T) + S(T), must be at least k_term * Y_PROD(T)
eq_terminal$(sw_planner)..           sum(tlast, (1 - delta) * K(tlast) + S(tlast)) =G= k_term * sum(tlast, Y_PROD(tlast));

** LABOUR SUPPLY (--labor_elas): hours of decile d. GHH preferences (no income effect) with elasticity labor_phi give hours = [net wage / baseline net
* wage]^phi. Hours react to the policy wedges only (the labour tax and the carbon cost through PASSTHROUGH), not to wage growth, and are 1 at the
* baseline schedule tau_l0 without carbon cost. Same equation as in the reference model (there hours act only on the budget; here also on production).
eq_hours(t,d)$(sw_labor)..  HOURS(t,d) =E= (PASSTHROUGH(t) * (1 - TAU_L(t,d)) / (1 - tau_l0(d)))**labor_phi;

* Composite for welfare and Euler: consumption plus the free time gained. The effort cost of hours h is psi * h^(1+1/phi) / (1+1/phi); it is measured
* against the baseline hours (h = 1), so X = C at the baseline schedule (the welfare level and the weights between deciles do not change with phi).
* psi = (1 - tau_l0) * (pre-tax wage bill of decile d at one hour) makes h = 1 optimal at the baseline schedule. WAGE/PASSTHROUGH * L = (1 - alpha) * Y_PROD / Hbar.
eq_x(t,d)$(sw_labor)..      X(t,d) =E= C(t,d) - (1 - tau_l0(d)) * (1 - alpha) * Y_PROD(t) * lab_share(d) / sum(dd, lab_share(dd) * HOURS(t,dd))
                                               * (HOURS(t,d)**(1 + 1/labor_phi) - 1) / (1 + 1/labor_phi);
eq_x_off(t,d)$(not sw_labor)..  X(t,d) =E= C(t,d);

** production (new): gross output from capital and labour. Labour is measured in efficiency units: hours of decile d times its labour share
* (at hours = 1 this is L, as before).
eq_production(t)..      Y_PROD(t) =E= A * K(t)**alpha * (L(t) * sum(d, lab_share(d) * HOURS(t,d)))**(1 - alpha);

** FIRM: wage and return on capital
* Firms pay labour and capital their marginal products. The carbon cost (abatement cost plus the carbon payments on residual
* emissions) is paid out of output first, so only the share PASSTHROUGH of output is left for wages and capital.
* Zero profit: WAGE * L * Hbar + RK * K = PASSTHROUGH * Y_PROD = Y_PROD - carbon cost (checked in the report at the end), Hbar = sum(d, lab_share * HOURS).
eq_passthrough(t)..     PASSTHROUGH(t) =E= 1 - (P_EMI(t) * E_RES(t) + COST_EMI(t)) / Y_PROD(t);
eq_wage(t)..            WAGE(t) =E= (1 - alpha) * Y_PROD(t) * PASSTHROUGH(t) / (L(t) * sum(d, lab_share(d) * HOURS(t,d)));        #marginal product of labour, times pass-through
eq_return_capital(t)..  RK(t)   =E= alpha * Y_PROD(t) * PASSTHROUGH(t) / K(t);              #marginal product of capital, times pass-through


** HH INCOME: decile income = wage income + capital income + CDR profits + the two cash transfers.
* The factor incomes are paid after the carbon cost, so decile d already carries dec_share(d) of it. The correction term
* gives decile d exactly w(t,d,'emi') of the carbon cost (regressive) (it sums to zero over deciles: both shares sum to 1).
* Capital income from the capital stock K_DEC owned by decile d itself.
* The government budget is paid out in two parts: TRANSFER_TAX with the shares h_transfer and TRANSFER_CARBON with the shares h_carbon.
* The CDR payments and the non-cash spending are already taken out of the revenue in G, so they do not appear here. The taxes appear only inside the two transfers
* (the factor incomes above are already after tax), so nothing is paid out twice.
eq_decile_income(t,d).. Y(t,d) =E= (1 - TAU_L(t,d)) * WAGE(t) * L(t) * lab_share(d) * HOURS(t,d)             #wage income after labour tax (hours worked times the wage per hour)
                                   + ((1 - TAU_K(t)) * RK(t) + TAU_K(t) * delta) * K_DEC(t,d)       #capital income after capital tax (net of depreciation allowance)
                                   - (P_EMI(t) * E_RES(t) + COST_EMI(t)) * (w(t,d,'emi') - dec_share(d))        #correction: carbon cost incidence differs from income share
                                   + (P_CDR(t) * E_CDR(t) - COST_CDR(t)) * w(t,d,'cdr')         #CDR profits are distributed to households
                                   + TRANSFER_TAX(t) * h_transfer(d)                            #cash transfers from the capital and labour tax revenue
                                   + TRANSFER_CARBON(t) * h_carbon(d);                          #carbon payout

** HH CONSUMPTION: income minus the decile's own savings, so that sum over deciles of C = GDP - S
eq_consumption(t,d)..   C(t,d) =E= Y(t,d) - S_DEC(t,d);


*** GOVERNMENT budget: tax revenue, plus carbon revenue, minus CDR payments, minus non-cash spending = cash transfers to households
eq_tax_revenue(t)..     TAX_REV(t) =E= TAU_K(t) * (RK(t) - delta) * K(t) + sum(d, TAU_L(t,d) * WAGE(t) * L(t) * lab_share(d) * HOURS(t,d));
* free capital tax: the government chooses one rate that holds in all periods (as in the reference model, ktax_path = const)
eq_tau_const(t)$(sw_ktax_free and not sw_ktax_path and ord(t) > 1)..  TAU_K(t) =E= TAU_K('1');      # --ktax=path: no such equation, one rate per year
* free labour tax: one flat rate for all deciles and periods (a rate that differs by decile, e.g. the measured progressive schedule, can later be
* a multiplier on the tau_l0(d) shape, as in the reference model)
eq_tau_l_const(t,d)$(sw_ltax_free and not sw_ltax_path and (ord(t) > 1 or ord(d) > 1))..  TAU_L(t,d) =E= TAU_L('1','d1');
* labour tax path (--ltax=path): the rate may differ between years but not between deciles
eq_tau_l_dec(t,d)$(sw_ltax_path and ord(d) > 1)..  TAU_L(t,d) =E= TAU_L(t,'d1');
eq_gov_balance(t)..     G(t) =E= TAX_REV(t) + P_EMI(t) * E_RES(t) - P_CDR(t) * E_CDR(t) - g_noncash(t);     #government collects taxes and carbon payments, pays CDR providers and non-cash spending, the rest is transferred
* payout of G in two parts, pro rata: the CDR payments and the non-cash spending are charged to the tax revenue and the carbon revenue in proportion to their size,
* so each part is its revenue times G / total revenue (G = total revenue - costs). TRANSFER_TAX goes out with h_transfer, TRANSFER_CARBON with h_carbon.
* The effective share of a decile is therefore a blend of h_transfer and h_carbon, weighted by the two revenues (the weights change with the policy).
* eps_transfer only keeps the division defined at zero revenue. TRANSFER_CARBON is G minus the tax part, so the two parts always add up to G.
eq_transfer_tax(t)..    TRANSFER_TAX(t) =E= G(t) * TAX_REV(t) / (TAX_REV(t) + P_EMI(t) * E_RES(t) + eps_transfer);
eq_transfer_carbon(t).. TRANSFER_CARBON(t) =E= G(t) - TRANSFER_TAX(t);
eq_total_income(t)..    GDP(t) =E= sum(d, Y(t,d));      #Y = sum of the decile incomes


*** EMISSION equations
eq_res_emissions(t)..   E_RES(t) =E= sigma(t) * GDP(t) * (1 - MIU(t));  #baseline emissions times unabated share (baseline - abated)
eq_total_emissions(t).. E(t) =E= E_RES(t) - E_CDR(t);


*** CLIMATE policy CONSTRAINTS
* --budget_path=0: the total over the horizon stays under the budget (with --netneg=1 cumulative emissions may overshoot in between)
eq_carbon_budget$(not sw_budget_path)..  sum(t,E(t)) =L= carbon_budget;
* --budget_path=1: the cumulative emissions up to every period stay under the budget
eq_carbon_budget_path(t)$(sw_budget_path)..  sum(tt$(ord(tt) le ord(t)), E(tt)) =L= carbon_budget;
eq_cap_and_trade(t)..   E(t) =L= ets(t);


*** COST equations
eq_emi_cost(t)..        COST_EMI(t) =E= sigma(t) * GDP(t) * (b_emi * power(MIU(t), 3)) / 3;     #integral of MC_EMI over abated tons (sigma(t) * GDP(t) * MIU(t))
eq_cdr_cost(t)..        COST_CDR(t) =E= a_cdr * E_CDR(t) + (b_cdr * power(E_CDR(t), 3)) / 3;

eq_emi_marg_cost(t)..   MC_EMI(t) =E= b_emi * power(MIU(t), 2);
eq_cdr_marg_cost(t)..   MC_CDR(t) =E= a_cdr + b_cdr * power(E_CDR(t), 2);

eq_price_emi(t)..       P_EMI(t) =E= MC_EMI(t);   
eq_price_cdr(t)..       P_CDR(t) =E= MC_CDR(t);


*** OBJECTIVE function
* Two curvatures (as in the reference model): iota = inequality aversion between deciles within a period, eta_time = curvature across time.
* Step 1: consumption of the deciles is aggregated with equal weights, CAGG = (mean over d of X^(1-iota))^(1/(1-iota)) (c_scale only for numerical scaling).
*         X is consumption plus the free time gained (X = C if labour supply is fixed, i.e. --labor_elas=0).
*         iota = 0: plain sum (no concern for who consumes), iota = 1: geometric mean, iota -> infinity: the poorest decile counts only.
* Step 2: the aggregate is discounted over time with curvature eta_time. For iota = eta_time this is the same as the old welfare (a CRRA sum over t and d, up to a constant).
eq_cagg(t)$(not sw_logwelf)..   CAGG(t) =E= c_scale * (sum(d, (X(t,d) / c_scale)**(1-iota)) / card(d))**(1 / (1-iota));
eq_cagg_log(t)$(sw_logwelf)..   CAGG(t) =E= c_scale * exp(sum(d, log(X(t,d) / c_scale)) / card(d));
eq_welfare..            WELFARE =E= sum(t, (CAGG(t)**(1-eta_time) / (1-eta_time) - 1) * (1 / ((1 + time_pref)**(year(t) - t0))));


*** MODEL
Model   cdr_inequality /all/;
solve cdr_inequality maximising WELFARE using NLP;


****************************************************

*** REPORT: paths of the main growth variables
Parameters rep(t,*) 'growth paths (money in bln$)';
rep(t,'K')        = K.l(t);
rep(t,'Y_PROD')   = Y_PROD.l(t);
rep(t,'GDP')      = GDP.l(t);
rep(t,'S')        = S.l(t);
rep(t,'sav_rate') = S.l(t) / GDP.l(t);
rep(t,'C_total')  = sum(d, C.l(t,d));
rep(t,'K/Y')      = K.l(t) / GDP.l(t);
rep(t,'MIU')      = MIU.l(t);
rep(t,'WAGE')        = WAGE.l(t);        #new (step 1)
rep(t,'RK')          = RK.l(t);
rep(t,'PASSTHROUGH') = PASSTHROUGH.l(t);
* checks (new, step 1): both should be zero (up to solver tolerance) in every period
rep(t,'profit')    = Y_PROD.l(t) - WAGE.l(t) * L(t) * sum(d, lab_share(d) * HOURS.l(t,d)) - RK.l(t) * K.l(t) - (P_EMI.l(t) * E_RES.l(t) + COST_EMI.l(t));      #zero-profit condition of the firm
rep(t,'TAX_REV')   = TAX_REV.l(t);
rep(t,'G')         = G.l(t);
rep(t,'gdp_check') = GDP.l(t) - (Y_PROD.l(t) - (P_EMI.l(t) * E_RES.l(t) + COST_EMI.l(t)) - TAX_REV.l(t) + (P_CDR.l(t) * E_CDR.l(t) - COST_CDR.l(t)) + G.l(t));       #sum of decile incomes = output - carbon cost - taxes + CDR profit + transfer
* resource identity: what households receive in total is output minus abatement and removal costs minus non-cash spending (carbon payments and taxes are only moved around)
rep(t,'resource_check') = GDP.l(t) - (Y_PROD.l(t) - COST_EMI.l(t) - COST_CDR.l(t) - g_noncash(t));
rep(t,'payout_check')   = sum(d, TRANSFER_TAX.l(t) * h_transfer(d) + TRANSFER_CARBON.l(t) * h_carbon(d)) - G.l(t);      #the two payouts add up to G: nothing paid out twice or lost
rep(t,'TRANSFER_TAX')    = TRANSFER_TAX.l(t);
rep(t,'TRANSFER_CARBON') = TRANSFER_CARBON.l(t);
rep(t,'tax_weight')      = TAX_REV.l(t) / (TAX_REV.l(t) + P_EMI.l(t) * E_RES.l(t) + eps_transfer);      #share of the tax revenue in the total revenue (weight of h_transfer in the payout)
* checks (new, step 3): total capital and total savings are the sums over the deciles, both differences should be zero
rep(t,'k_check')   = K.l(t) - sum(d, K_DEC.l(t,d));
rep(t,'s_check')   = S.l(t) - sum(d, S_DEC.l(t,d));
display rep;

Parameter rep_dec(t,d,*) 'capital, savings and saving rate by decile (money in bln$)';
rep_dec(t,d,'K_DEC')    = K_DEC.l(t,d);
rep_dec(t,d,'S_DEC')    = S_DEC.l(t,d);
rep_dec(t,d,'sav_rate') = S_DEC.l(t,d) / Y.l(t,d);
rep_dec(t,d,'HOURS')    = HOURS.l(t,d);
rep_dec(t,d,'X')        = X.l(t,d);
* residual of the Euler equation (zero where the equation is imposed, i.e. in euler mode up to euler_end years before the end)
rep_dec(t,d,'euler_resid')$(sw_euler and ord(t) <= card(t) - euler_end and not htm(d))
        = log(X.l(t+1,d)) - log(X.l(t,d))
          - (log(1 - delta + (1 - TAU_K.l(t+1)) * RK.l(t+1) + TAU_K.l(t+1) * delta) - log(1 + time_pref_hh)) / eta_time;
display rep_dec;

* saving rate of an economy on a balanced growth path (capital grows with population, no taxes, no carbon cost), for comparison with sav_rate
Scalar sav_rate_ss 'saving rate of the balanced growth path (reference value)';
sav_rate_ss = (delta + pop_growth) * alpha / (delta + eta_time * pop_growth + time_pref_hh);
display sav_rate_ss;

Parameter rep_c(t,d) 'consumption by decile in bln$';
rep_c(t,d) = C.l(t,d);
display rep_c;


*** SUMMARY of the run in one line (csv), used by the scenario driver run_scenarios.sh
Scalars  sm_mod 'model status', sm_sol 'solver status',
         sm_yr1 'period for the early GDP snapshot' /26/,
         sm_yr2 'period for the late GDP snapshot' /75/;
sm_mod = cdr_inequality.modelstat;
sm_sol = cdr_inequality.solvestat;
Set smk 'names of the summary numbers' / modelstat, solvestat, welfare, iota, eta_time, tau_k, tau_k_max, tau_k_min,
        K_1, K_26, K_75, K_100, GDP_1, GDP_26, GDP_75, GDP_100, growth_gdp, growth_pc, KY_26, KY_75, savrate_26, savrate_75, sav_avg,
        RK_26, G_sum, G_min, TAXREV_26, C_d1_26, C_d2_26, C_d3_26, C_d1_75, C_d2_75, C_d3_75, Sdec_min, Sd1_min, Sd2_min, htm_n, s_htm_d1, tau_l, labor_phi, H_d1_75, H_d3_75, Hbar_75,
        E_total, MIU_max, PEMI_max, chk_profit, chk_gdp, chk_resource, chk_payout, chk_euler,
        gshare, budget, bau_emi, cdr_on, netneg, budget_path, carbrev_sum, cdrpay_sum, taxrev_sum, Ecdr_sum, tau_l_min, tau_l_max /;
Parameters sm(smk) 'summary numbers of the run (decile columns assume ndec = 3)';
sm('modelstat')   = sm_mod;
sm('solvestat')   = sm_sol;
sm('welfare')     = WELFARE.l;
sm('iota')        = iota;
sm('eta_time')    = eta_time;
sm('tau_k')       = TAU_K.l('1');
sm('tau_k_max')   = smax(trep, TAU_K.l(trep));
sm('tau_k_min')   = smin(trep, TAU_K.l(trep));
sm('K_1')         = K.l('1');
sm('K_26')        = K.l('26');
sm('K_75')        = K.l('75');
sm('K_100')       = K.l('100');
sm('GDP_1')       = GDP.l('1');
sm('GDP_26')      = GDP.l('26');
sm('GDP_75')      = GDP.l('75');
sm('GDP_100')     = GDP.l('100');
sm('growth_gdp')  = 100 * ((GDP.l('75') / GDP.l('26'))**(1 / 49) - 1);        #average annual growth between periods 26 and 75, in %
sm('growth_pc')   = 100 * ((GDP.l('75') / L('75') / (GDP.l('26') / L('26')))**(1 / 49) - 1);    #same per unit of labour
sm('KY_26')       = K.l('26') / GDP.l('26');
sm('KY_75')       = K.l('75') / GDP.l('75');
sm('savrate_26')  = S.l('26') / GDP.l('26');
sm('savrate_75')  = S.l('75') / GDP.l('75');
sm('sav_avg')     = sum(trep, S.l(trep)) / sum(trep, GDP.l(trep));
sm('RK_26')       = RK.l('26');
sm('G_sum')       = sum(trep, G.l(trep));
sm('G_min')       = smin(trep, G.l(trep));
sm('TAXREV_26')   = TAX_REV.l('26');
sm('C_d1_26')     = sum(d$(ord(d) = 1), C.l('26',d));
sm('C_d2_26')     = sum(d$(ord(d) = 2), C.l('26',d));
sm('C_d3_26')     = sum(d$(ord(d) = 3), C.l('26',d));
sm('C_d1_75')     = sum(d$(ord(d) = 1), C.l('75',d));
sm('C_d2_75')     = sum(d$(ord(d) = 2), C.l('75',d));
sm('C_d3_75')     = sum(d$(ord(d) = 3), C.l('75',d));
sm('Sdec_min')    = smin((t,d), S_DEC.l(t,d) / Y.l(t,d));      #lowest saving rate of any decile in any period: close to 0 means the no-borrowing bound S_DEC >= 0 binds
sm('Sd1_min')     = smin(t, sum(d$(ord(d) = 1), S_DEC.l(t,d) / Y.l(t,d)));      #same for decile 1 and 2 separately: which group sits at the zero-saving bound?
sm('Sd2_min')     = smin(t, sum(d$(ord(d) = 2), S_DEC.l(t,d) / Y.l(t,d)));
sm('htm_n')       = card(htm);
sm('s_htm_d1')    = sum(d$(ord(d) = 1), s_htm(d));      #saving rate of decile 1 under the rule (also shown if the rule is off)
sm('tau_l')       = sum(d$(ord(d) = 1), TAU_L.l('1',d));      #labour tax (the same for all deciles)
sm('labor_phi')   = labor_phi;
sm('H_d1_75')     = sum(d$(ord(d) = 1), HOURS.l('75',d));      #hours of decile 1 and 3 in period 75 (1 = baseline)
sm('H_d3_75')     = sum(d$(ord(d) = 3), HOURS.l('75',d));
sm('Hbar_75')     = sum(d, lab_share(d) * HOURS.l('75',d));      #labour in efficiency units relative to L
sm('E_total')     = sum(trep, E.l(trep));
sm('MIU_max')     = smax(trep, MIU.l(trep));
sm('PEMI_max')    = smax(trep, P_EMI.l(trep));
sm('chk_profit')  = smax(t, abs(rep(t,'profit')));
sm('chk_gdp')     = smax(t, abs(rep(t,'gdp_check')));
sm('chk_resource')= smax(t, abs(rep(t,'resource_check')));
sm('chk_payout')  = smax(t, abs(rep(t,'payout_check')));
sm('chk_euler')   = smax((t,d), abs(rep_dec(t,d,'euler_resid')));
sm('gshare')      = %gshare%;      #non-cash spending in percent of the fixed GDP path
sm('budget')      = carbon_budget;
sm('bau_emi')     = bau_emissions;
sm('cdr_on')      = %cdr%;
sm('netneg')      = %netneg%;
sm('budget_path') = %budget_path%;
sm('carbrev_sum') = sum(trep, P_EMI.l(trep) * E_RES.l(trep));     #carbon revenue, summed over the reported periods
sm('cdrpay_sum')  = sum(trep, P_CDR.l(trep) * E_CDR.l(trep));
sm('taxrev_sum')  = sum(trep, TAX_REV.l(trep));
sm('Ecdr_sum')    = sum(trep, E_CDR.l(trep));
sm('tau_l_min')   = smin(trep, sum(d$(ord(d) = 1), TAU_L.l(trep,d)));      #labour tax over the reported periods (differs from tau_l only with --ltax=path)
sm('tau_l_max')   = smax(trep, sum(d$(ord(d) = 1), TAU_L.l(trep,d)));

File fsum / "summary_%runid%.csv" /;
fsum.pc = 5;        #csv output
fsum.nd = 6;
fsum.nw = 0;
put fsum;
put 'runid';
loop(smk, put smk.tl);
put /;
put '%runid%';
loop(smk, put sm(smk));
putclose;


*** TIME SERIES of the run (one row per period, csv), used for the figures (plot_matrix.R). Money in bln$, emissions in GtCO2.
Set tsk 'columns of the time series file' / GDP, Y_PROD, K, MIU, P_EMI, E_RES, E_CDR, P_CDR, carbon_rev, cdr_pay, tax_rev, tau_k, tau_l, g_noncash, G, transfer_tax, transfer_carbon, tax_weight, hours, gdp_ref /;
Parameter ts(t,tsk) 'time series of the run';
ts(t,'GDP')        = GDP.l(t);
ts(t,'Y_PROD')     = Y_PROD.l(t);
ts(t,'K')          = K.l(t);
ts(t,'MIU')        = MIU.l(t);
ts(t,'P_EMI')      = P_EMI.l(t);
ts(t,'E_RES')      = E_RES.l(t);
ts(t,'E_CDR')      = E_CDR.l(t);
ts(t,'P_CDR')      = P_CDR.l(t);
ts(t,'carbon_rev') = P_EMI.l(t) * E_RES.l(t);
ts(t,'cdr_pay')    = P_CDR.l(t) * E_CDR.l(t);
ts(t,'tax_rev')    = TAX_REV.l(t);
ts(t,'transfer_tax')    = TRANSFER_TAX.l(t);
ts(t,'transfer_carbon') = TRANSFER_CARBON.l(t);
ts(t,'tax_weight')      = rep(t,'tax_weight');
ts(t,'tau_k')      = TAU_K.l(t);
ts(t,'tau_l')      = sum(d$(ord(d) = 1), TAU_L.l(t,d));      #the same for all deciles
ts(t,'g_noncash')  = g_noncash(t);
ts(t,'G')          = G.l(t);
ts(t,'hours')      = sum(d, lab_share(d) * HOURS.l(t,d));      #labour in efficiency units relative to L
ts(t,'gdp_ref')    = sum(d, y0('1',d)) * L(t);      #the fixed GDP path that --gshare and --budget_cut refer to

File fts / "ts_%runid%.csv" /;
fts.pc = 5;
fts.nd = 6;
fts.nw = 0;
put fts;
put 'year';
loop(tsk, put tsk.tl);
put /;
loop(t,
  put year(t);
  loop(tsk, put ts(t,tsk));
  put /;
);
putclose;

execute_unload "%runid%.gdx";


