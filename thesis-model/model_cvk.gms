$eolCom #
* money in bln$ (1e9 $) and emissions in GtCO2 (1e9 tCO2)

*** NUMBER OF DECILES (compile-time switch)
* Default is 3 households (terciles, 5% / 35% / 60% of income). To run with one household, call GAMS with --ndec=1.
* For more deciles later: raise ndec and add the income shares of the extra deciles in the dec_share block below.
$if not set ndec $set ndec 3

*** RECYCLING OF CARBON REVENUE
* Who receives the carbon revenue P_EMI * E_RES? Call GAMS with --recycle=<option>:
*   existing (default): in the shares of the existing government transfers h0 (the same shares as all other transfers)
*   equal:              an equal amount to every decile (1 / number of deciles)
*   income:             in proportion to income (dec_share)
* All other government revenue (taxes, minus CDR payments and non-cash spending) always follows the existing transfer shares h0.
$if not set recycle $set recycle existing

*** SAVINGS (step 3)
* Who decides how much is saved? Call GAMS with --savings=<option>:
*   planner (default): one planner chooses total savings S (as before); every decile pays its capital share of it
*   euler:             every decile chooses its own savings S_DEC from the Euler equation (given the after-tax return on capital);
*                      in the last euler_end years the savings are set to keep capital growing with the population
$if not set savings $set savings planner

*** SETS
Sets    t 'time' /1*100/,
        d 'deciles' /d1*d%ndec%/,  #change number of sets to 10 deciles later
        f 'economic flow' /emi, cdr, gov/; #emission reduction/carbon tax, carbon removal, governmental redistribution

** last period (used for the terminal condition on capital)
Set tlast(t) 'last period';
tlast(t) = yes$(ord(t) = card(t));

** decile alias
Alias   (d,dd);

*** PARAMETERS
Scalars t0 'initial year' /2025/,
        a_cdr 'baseline cost of CDR in $/tCO2' /100/,
        b_cdr 'marginal removal cost in $/tCO2' /100/,
        b_emi 'marginal abatement cost at full abatement (MIU = 1)in $/tCO2' /500/,
        carbon_budget 'carbon budget in GtCO2' /1000/,
        ineq_aversion 'inequality aversion' /1.45/,     #curvature of welfare function
        time_pref 'pure rate of social time preference' /0.015/;        #welfare weight on future gen vs current gen

*** GROWTH MODEL PARAMETERS (new): production Y = A * K^alpha * L^(1-alpha), capital K(t+1) = (1-delta)*K(t) + I(t)
Scalars alpha 'capital share in Cobb-Douglas production' /0.3/,
        delta 'annual depreciation rate of capital' /0.08/,     #share of the capital stock that wears out each year
        k_y0  'initial capital-output ratio K(0)/Y(0)' /2.8/,   #target range 2.5-3.5; 2.8 is close to what the model itself settles at (K/Y about 2.9), so no jump or dip at the start
        pop_growth 'annual growth rate of the population (labour)' /0.005/,     #set to 0 for constant labour
        A     'total factor productivity (calibrated below)',
        K0    'initial capital stock in bln$ (calibrated below)',
        k_term 'minimum capital-output ratio K/Y in every period and after the last period' /2.75/,
        tau_k0 'capital tax rate on the return net of depreciation (input, fixed for now; 0 = no capital tax)' /0/,
        sw_planner 'switch set below from --savings: 1 = planner chooses savings, 0 = households choose',
        sw_euler   'switch set below from --savings: 1 = households choose savings with the Euler equation, 0 = planner',
        time_pref_hh 'pure rate of time preference of the households (used in the Euler equation)',
        euler_end 'number of years at the end of the horizon in which savings are not chosen but set to keep capital growing with population' /25/;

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
        h0(d) 'shares of decile d in the existing government transfers (input data)',
        h_carbon(d) 'shares of decile d in the carbon revenue, set by the switch recycle',
        ets(t) 'cap on total emissions in GtCO2';

** define parameters
year(t) = t0 + t.val;  #year 2026-2125 ???
sigma(t) = 4 * 1e-4;
ets(t) = 1e5;

* income shares of the households: with one household it gets everything; with 3 the old 5% / 35% / 60% split
$ifthen %ndec%==1
dec_share('d1') = 1;
$elseif %ndec%==3
dec_share('d1') = 0.05;
dec_share('d2') = 0.35;
dec_share('d3') = 0.60;
$else
$error Add the income shares of the deciles to the dec_share block for this value of ndec
$endif

* capital ownership of the households: share of the capital stock owned by decile d, must sum to 1.
* In the reference model this is data (decile share of capital income). For now it is set equal to the income share (neutral);
* replace the numbers below with real data later (e.g. capital more concentrated at the top than income).
$ifthen %ndec%==1
cap_share('d1') = 1;
$elseif %ndec%==3
cap_share(d) = dec_share(d);
$else
$error Add the capital ownership shares of the deciles to the cap_share block for this value of ndec
$endif
y0(t,d) = dec_share(d) * 100 * 1e3; # 100 trillion $ GDP (100 bln * 1e3 = 100 trillion $), split by decile. Now only used for calibration and for the shares w

** labour: exogenous population path, an index that is 1 in the first period and grows by pop_growth per year.
** Kept on its own line so that it can later be replaced by an endogenous labour variable.
L(t) = (1 + pop_growth)**(t.val - 1);   #L=1 in first period (L is whole workforce, not one person as unit -> WAGE is per workforce)

** calibration of production: A and initial capital K0
** K0 follows from the capital-output ratio; A is chosen so that output in period 1 equals the old exogenous income (100 trillion $)
K0 = k_y0 * sum(d, y0('1',d));
A  = sum(d, y0('1',d)) / (K0**alpha * L('1')**(1 - alpha));

** factor ownership: who supplies the labour and who owns the capital
** The labour share of each decile is what is left once its capital ownership is taken into account, such that
** alpha * cap_share(d) + (1 - alpha) * lab_share(d) = dec_share(d). Then wage income plus capital income of decile d
** add up to exactly dec_share(d) times output, as in the old model (see eq_decile_income).
abort$(abs(sum(d, cap_share(d)) - 1) > 1e-9) "cap_share must sum to 1";
lab_share(d) = (dec_share(d) - alpha * cap_share(d)) / (1 - alpha);
abort$(smin(d, lab_share(d)) < 0) "cap_share is too large for some decile: its labour share would be negative";

** terminal condition on capital (equations eq_k_floor and eq_terminal below). A finite horizon tempts the agent to eat up the
** capital stock in the last decades (capital has no value after period T). So capital must stay at least k_term * output,
** also for the stock left after the last period. k_term = 2.75 is just below the initial ratio (2.8) and below the ratio the model
** chooses by itself (K/Y of about 2.8-3.0), so the floor does not bind in the middle of the horizon, only at the end.
** Reference: steady-state ratio of a Ramsey model without productivity growth is alpha/(delta+time_pref) = 3.16.
** A target above the path the model chooses forces a sudden saving spike in the last period (tested with 3.16: sav. rate 42% in the last year).

eta("emi") = 0.8;       #regressive distribution of abatement costs (poor bear larger share than income share)
eta('cdr') = 2;         #distribution of carbon removal (CDR profits go disproportionately to rich)
eta("gov") = 1;         #proportional distribution of governmental redistribution (since step 2 only used to set the default h0 below)

w(t,d,'emi') = y0(t,d)**eta('emi') / sum(dd,(y0(t,dd)**eta('emi')));
w(t,d,'cdr') = y0(t,d)**eta('cdr') / sum(dd,(y0(t,dd)**eta('cdr')));
w(t,d,'gov') = y0(t,d)**eta('gov') / sum(dd,(y0(t,dd)**eta('gov')));

$if set neutral_cdr w(t,d,'cdr') = y0(t,d) / sum(dd,y0(t,dd)); w(t,d,'emi') = y0(t,d) / sum(dd, y0(t,dd)); #sets distribution of CDR revenues and abatement costs to be proportional to income (neutral distribution)

** government: taxes, non-cash spending and payout shares
* Taxes start at zero, so the model behaves as before. Later the capital tax can be chosen by the government.
tau_l0(d) = 0;
g_noncash(t) = 0;       #with 0, all revenue is paid out as cash transfers

* shares of the existing government transfers. Neutral default: the same income-proportional shares that were used before (w(t,d,'gov')).
* In the reference model these are measured shares (more to the poorer deciles): replace with such data later. Must sum to 1.
h0(d) = w('1',d,'gov');
abort$(abs(sum(d, h0(d)) - 1) > 1e-9) "h0 must sum to 1";

* shares of the carbon revenue, chosen with the switch recycle (see top of the file)
$ifthen "%recycle%"=="existing"
h_carbon(d) = h0(d);
$elseif "%recycle%"=="equal"
h_carbon(d) = 1 / card(d);
$elseif "%recycle%"=="income"
h_carbon(d) = dec_share(d);
$else
$error Unknown value for --recycle. Use existing, equal or income.
$endif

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
        WAGE(t) 'wage per unit of labour in bln$',
        RK(t) 'return on capital per bln$ of capital (rental rate)',     
        Y(t,d) 'final income of decile d in bln$ (share of gross output plus policy terms)',
        C(t,d) 'consumption of decile d in bln$ (income minus its savings)',      #only consumption enters welfare
        G(t) 'governmental fiscal balance in bln$',     #cash transfers = tax revenue + carbon revenue - CDR payments - non-cash spending
        TAU_K(t) 'capital tax rate',        #fixed to tau_k0 for now
        TAU_L(t,d) 'labour tax rate of decile d',       #fixed to tau_l0(d) for now
        TAX_REV(t) 'revenue from capital and labour taxes in bln$',
        GDP(t) 'total income of economy in bln$ = sum of decile incomes',       # 100 trillion $
        K(t) 'capital stock at the start of period t in bln$ (sum of the capital stocks of the deciles)',      #state variable (new)
* OLD (step 3): investment I(t), now called savings S(t)
*        I(t) 'investment in bln$',      #decision variable (new): the agent chooses how much to save
        S(t) 'savings = investment in bln$ (sum of the savings of the deciles)',      #in planner mode the planner chooses it
        K_DEC(t,d) 'capital stock owned by decile d at the start of period t in bln$',      #state variable (new, step 3)
        S_DEC(t,d) 'savings = investment of decile d in bln$',      #in planner mode: capital share of d times S
        MIU(t) 'controlled fraction of emissions (abatement rate)',     #decision variable
        WELFARE 'objective variable';

** bound variables
C.lo(t,d) = 1e-6;       #consumption stays positive (it enters a fractional power in welfare)
K.lo(t) = 1e-6;     #strictly positive, since K enters a fractional power
K.fx('1') = K0;     #initial capital stock is given
* OLD (step 3): bound on investment I
*I.lo(t) = 0;        #upper bound I <= GDP is the equation eq_invest_cap
S.lo(t) = 0;        #upper bound S <= GDP is the equation eq_invest_cap
K_DEC.lo(t,d) = 1e-6;       #strictly positive, as K
K_DEC.fx('1',d) = cap_share(d) * K0;        #initial capital stock of every decile is given by its ownership share
S_DEC.lo(t,d) = 0;
** starting values for the solver (a decent guess: replace depreciation, no growth)
K.l(t) = K0;
* OLD (step 3): starting value for I
*I.l(t) = delta * K0;
S.l(t) = delta * K0;
K_DEC.l(t,d) = cap_share(d) * K0;
S_DEC.l(t,d) = delta * cap_share(d) * K0;
* the Euler equation contains log(C): start from sensible incomes and consumption (only in euler mode, so planner mode is unchanged)
Y.l(t,d)$(sw_euler) = y0('1',d);
C.l(t,d)$(sw_euler) = y0('1',d) - delta * cap_share(d) * K0;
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
TAU_K.fx(t) = tau_k0;       #taxes are fixed for now; to let the government choose the capital tax, replace this by bounds
TAU_L.fx(t,d) = tau_l0(d);

Equations
        eq_capital_dec 'capital accumulation of decile d',
        eq_k_pool 'total capital = sum of the capital of the deciles',
        eq_s_pool 'total savings = sum of the savings of the deciles',
        eq_s_split 'planner mode: savings of decile d = capital share of d times total savings',
        eq_euler 'euler mode: Euler equation of decile d (consumption growth follows the after-tax return on capital)',
        eq_s_pin 'euler mode: savings of decile d in the last years of the horizon',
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
        eq_gov_balance 'governmental balance',
        eq_total_income 'total income',
        eq_res_emissions 'residual emissions',
        eq_total_emissions 'total emissions',
        eq_carbon_budget 'carbon budget',
        eq_cap_and_trade 'cap and trade',
        eq_cdr_cost 'cost of carbon removal',
        eq_emi_cost 'cost of emission reduction',
        eq_cdr_marg_cost 'marginal costs of carbon removal',
        eq_emi_marg_cost 'marginal costs of abatement',
        eq_price_emi 'price on residual emissions',
        eq_price_cdr 'price of carbon removal',
        eq_welfare 'objective function';
        
** economy equations
** capital and investment (new)
* OLD (step 3): one capital stock for the whole economy
*eq_capital(t)$(ord(t) < card(t)).. K(t+1) =E= (1 - delta) * K(t) + I(t);        #part of the stock depreciates, investment adds new capital
* NEW (step 3): every decile has its own capital stock; the total is the sum. Adding the equations below over the deciles gives
* the old equation for K, so nothing changes in the aggregate.
eq_capital_dec(t,d)$(ord(t) < card(t)).. K_DEC(t+1,d) =E= (1 - delta) * K_DEC(t,d) + S_DEC(t,d);        #part of the stock depreciates, savings add new capital
eq_k_pool(t)..          K(t) =E= sum(d, K_DEC(t,d));
eq_s_pool(t)..          S(t) =E= sum(d, S_DEC(t,d));
* planner mode (--savings=planner): the planner chooses total savings S; the owners of the capital pay for it in proportion to their capital share.
* With cap_share = dec_share (the default) this is the same split as before (dec_share * I).
eq_s_split(t,d)$(sw_planner).. S_DEC(t,d) =E= cap_share(d) * S(t);

* euler mode (--savings=euler): every decile chooses its own savings S_DEC. A household that saves one unit in t gets back, in t+1, the
* undepreciated unit plus the return on capital after tax: R(t+1) = 1 - delta + (1 - TAU_K) * RK + TAU_K * delta (the capital tax is
* paid on the return net of depreciation, as in eq_decile_income). It saves until giving up one unit of consumption today is worth exactly
* what R(t+1) units of consumption tomorrow are worth, discounted at time_pref_hh. For utility C^(1-ineq_aversion)/(1-ineq_aversion)
* (as in eq_welfare) this gives, in logs: log C(t+1) - log C(t) = (log R(t+1) - log(1 + time_pref_hh)) / ineq_aversion.
* The household takes prices, taxes and transfers as given. Consumption C is the total of the decile (not per person), as in eq_welfare.
* The equation links t to t+1, so it is imposed up to the period euler_end years before the end; after that eq_s_pin applies.
eq_euler(t,d)$(sw_euler and ord(t) <= card(t) - euler_end)..
        log(C(t+1,d)) - log(C(t,d)) =E= (log(1 - delta + (1 - TAU_K(t+1)) * RK(t+1) + TAU_K(t+1) * delta) - log(1 + time_pref_hh)) / ineq_aversion;

* in the last euler_end years (no future to plan for) every decile saves just enough to keep its capital growing with the population
* (K_DEC(t+1) = (1 + pop_growth) * K_DEC(t), i.e. savings = (delta + pop_growth) * capital). Same idea as in the reference model,
* where the saving rate is pinned to a long-run rate in the last 25 years. Replaces eq_k_floor and eq_terminal of the planner.
eq_s_pin(t,d)$(sw_euler and ord(t) > card(t) - euler_end).. S_DEC(t,d) =E= (delta + pop_growth) * K_DEC(t,d);

* OLD (step 3): investment I
*eq_invest_cap(t)..      I(t) =L= GDP(t);        #0 <= I <= Y
eq_invest_cap(t)$(sw_planner)..      S(t) =L= GDP(t);        #0 <= S <= Y (in euler mode C > 0 does this for every decile)

* capital floor in every period (see terminal condition remarks above): prevents running capital down towards the end
eq_k_floor(t)$(sw_planner)..         K(t) =G= k_term * Y_PROD(t);      #gross output, not GDP: otherwise the agent could lower the floor by spending more on abatement

* terminal condition: the stock left after the last period, K(T+1) = (1-delta)*K(T) + S(T), must be at least k_term * Y_PROD(T)
* OLD (step 3): with investment I
*eq_terminal..           sum(tlast, (1 - delta) * K(tlast) + I(tlast)) =G= k_term * sum(tlast, Y_PROD(tlast));
eq_terminal$(sw_planner)..           sum(tlast, (1 - delta) * K(tlast) + S(tlast)) =G= k_term * sum(tlast, Y_PROD(tlast));

** production (new): gross output from capital and labour
eq_production(t)..      Y_PROD(t) =E= A * K(t)**alpha * L(t)**(1 - alpha);

** FIRM: wage and return on capital
** Firms pay labour and capital their marginal products. The carbon cost (abatement cost plus the carbon payments on residual
** emissions) is paid out of output first, so only the share PASSTHROUGH of output is left for wages and capital.
** Zero profit: WAGE * L + RK * K = PASSTHROUGH * Y_PROD = Y_PROD - carbon cost (checked in the report at the end).
eq_passthrough(t)..     PASSTHROUGH(t) =E= 1 - (P_EMI(t) * E_RES(t) + COST_EMI(t)) / Y_PROD(t);
eq_wage(t)..            WAGE(t) =E= (1 - alpha) * Y_PROD(t) * PASSTHROUGH(t) / L(t);        #marginal product of labour, times pass-through
eq_return_capital(t)..  RK(t)   =E= alpha * Y_PROD(t) * PASSTHROUGH(t) / K(t);              #marginal product of capital, times pass-through


* DECILE INCOME: decile income = wage income + capital income (+ the same CDR and government terms as before).
* The factor incomes are paid after the carbon cost, so decile d already carries dec_share(d) of it. The last correction term
* gives decile d exactly w(t,d,'emi') of the carbon cost (regressive), as before (it sums to zero over deciles: both shares sum to 1).
* OLD (step 2): decile income without taxes, transfer G paid out with the shares w(t,d,'gov')
*eq_decile_income(t,d).. Y(t,d) =E= WAGE(t) * L(t) * lab_share(d)                                #wage income: wage x labour of decile d
*                                   + RK(t) * cap_share(d) * K(t)                                #capital income: return x capital owned by decile d
*                                   - (P_EMI(t) * E_RES(t) + COST_EMI(t)) * (w(t,d,'emi') - dec_share(d))        #correction: carbon cost incidence differs from income share
*                                   + (P_CDR(t) * E_CDR(t) - COST_CDR(t)) * w(t,d,'cdr')         #CDR profits are distributed to households
*                                   + G(t) * w(t,d,'gov');                                       #government transfer
* NEW (step 2): taxes on wages and on capital income (the capital tax is paid on the return net of depreciation, so the household
* gets back TAU_K * delta * K_d), and the transfer is split in two parts: the carbon revenue P_EMI * E_RES is paid out with the
* shares h_carbon(d) (switch recycle), the rest of G with the existing transfer shares h0(d). Both sets of shares sum to 1, so the
* parts add up to G. With zero taxes and the default switch this is the same as before.
* OLD (step 3): capital income from a fixed share of the common capital stock
*eq_decile_income(t,d).. Y(t,d) =E= (1 - TAU_L(t,d)) * WAGE(t) * L(t) * lab_share(d)             #wage income after labour tax
*                                   + ((1 - TAU_K(t)) * RK(t) + TAU_K(t) * delta) * cap_share(d) * K(t)       #capital income after capital tax (net of depreciation allowance)
*                                   - (P_EMI(t) * E_RES(t) + COST_EMI(t)) * (w(t,d,'emi') - dec_share(d))        #correction: carbon cost incidence differs from income share
*                                   + (P_CDR(t) * E_CDR(t) - COST_CDR(t)) * w(t,d,'cdr')         #CDR profits are distributed to households
*                                   + (G(t) - P_EMI(t) * E_RES(t)) * h0(d)                       #government transfers except carbon revenue: existing shares
*                                   + P_EMI(t) * E_RES(t) * h_carbon(d);                         #carbon revenue: shares set by the switch recycle
* NEW (step 3): capital income from the capital stock K_DEC owned by decile d itself
eq_decile_income(t,d).. Y(t,d) =E= (1 - TAU_L(t,d)) * WAGE(t) * L(t) * lab_share(d)             #wage income after labour tax
                                   + ((1 - TAU_K(t)) * RK(t) + TAU_K(t) * delta) * K_DEC(t,d)       #capital income after capital tax (net of depreciation allowance)
                                   - (P_EMI(t) * E_RES(t) + COST_EMI(t)) * (w(t,d,'emi') - dec_share(d))        #correction: carbon cost incidence differs from income share
                                   + (P_CDR(t) * E_CDR(t) - COST_CDR(t)) * w(t,d,'cdr')         #CDR profits are distributed to households
                                   + (G(t) - P_EMI(t) * E_RES(t)) * h0(d)                       #government transfers except carbon revenue: existing shares
                                   + P_EMI(t) * E_RES(t) * h_carbon(d);                         #carbon revenue: shares set by the switch recycle

** consumption (new): income minus the decile's own savings, so that sum over deciles of C = GDP - S
* OLD (step 3): income minus the income share of total investment
*eq_consumption(t,d)..   C(t,d) =E= Y(t,d) - dec_share(d) * I(t);
eq_consumption(t,d)..   C(t,d) =E= Y(t,d) - S_DEC(t,d);

* government budget (step 2): tax revenue, plus carbon revenue, minus CDR payments, minus non-cash spending = cash transfers to households
* OLD (step 2): without taxes and non-cash spending
*eq_gov_balance(t)..     G(t) =E= P_EMI(t) * E_RES(t) - P_CDR(t) * E_CDR(t);     #government collects from emitters and pays CDR providers
* revenue from the capital tax (paid on the return net of depreciation: RK - delta) and from the labour taxes of the deciles
eq_tax_revenue(t)..     TAX_REV(t) =E= TAU_K(t) * (RK(t) - delta) * K(t) + sum(d, TAU_L(t,d) * WAGE(t) * L(t) * lab_share(d));
eq_gov_balance(t)..     G(t) =E= TAX_REV(t) + P_EMI(t) * E_RES(t) - P_CDR(t) * E_CDR(t) - g_noncash(t);     #government collects taxes and carbon payments, pays CDR providers and non-cash spending, the rest is transferred

eq_total_income(t)..    GDP(t) =E= sum(d, Y(t,d));      #Y = sum of the decile incomes (unchanged)


** emission equations
eq_res_emissions(t)..   E_RES(t) =E= sigma(t) * GDP(t) * (1 - MIU(t));  #baseline emissions times unabated share (baseline - abated)

eq_total_emissions(t).. E(t) =E= E_RES(t) - E_CDR(t);


** climate policy constraints
eq_carbon_budget..      sum(t,E(t)) =L= carbon_budget;

eq_cap_and_trade(t)..   E(t) =L= ets(t);


** cost equations
eq_emi_cost(t)..        COST_EMI(t) =E= sigma(t) * GDP(t) * (b_emi * power(MIU(t), 3)) / 3;     #integral of MC_EMI over abated tons (sigma(t) * GDP(t) * MIU(t))
eq_cdr_cost(t)..        COST_CDR(t) =E= a_cdr * E_CDR(t) + (b_cdr * power(E_CDR(t), 3)) / 3;

eq_emi_marg_cost(t)..   MC_EMI(t) =E= b_emi * power(MIU(t), 2);
eq_cdr_marg_cost(t)..   MC_CDR(t) =E= a_cdr + b_cdr * power(E_CDR(t), 2);

eq_price_emi(t)..       P_EMI(t) =E= MC_EMI(t);   
eq_price_cdr(t)..       P_CDR(t) =E= MC_CDR(t);

** objective function
eq_welfare..            WELFARE =E= sum((t,d), (C(t,d)**(1-ineq_aversion) / (1-ineq_aversion) - 1) * (1 / ((1 + time_pref)**(year(t) - t0))));


*** MODEL
Model   cdr_inequality /all/;

solve cdr_inequality maximising WELFARE using NLP;

*** REPORT (new): paths of the main growth variables
Parameters rep(t,*) 'growth paths (money in bln$)';
rep(t,'K')        = K.l(t);
rep(t,'Y_PROD')   = Y_PROD.l(t);
rep(t,'GDP')      = GDP.l(t);
* OLD (step 3): investment I
*rep(t,'I')        = I.l(t);
*rep(t,'sav_rate') = I.l(t) / GDP.l(t);
rep(t,'S')        = S.l(t);
rep(t,'sav_rate') = S.l(t) / GDP.l(t);
rep(t,'C_total')  = sum(d, C.l(t,d));
rep(t,'K/Y')      = K.l(t) / GDP.l(t);
rep(t,'MIU')      = MIU.l(t);
rep(t,'WAGE')        = WAGE.l(t);        #new (step 1)
rep(t,'RK')          = RK.l(t);
rep(t,'PASSTHROUGH') = PASSTHROUGH.l(t);
* checks (new, step 1): both should be zero (up to solver tolerance) in every period
rep(t,'profit')    = Y_PROD.l(t) - WAGE.l(t) * L(t) - RK.l(t) * K.l(t) - (P_EMI.l(t) * E_RES.l(t) + COST_EMI.l(t));      #zero-profit condition of the firm
* OLD (step 2): version without taxes
*rep(t,'gdp_check') = GDP.l(t) - (Y_PROD.l(t) - (P_EMI.l(t) * E_RES.l(t) + COST_EMI.l(t)) + (P_CDR.l(t) * E_CDR.l(t) - COST_CDR.l(t)) + G.l(t));       #sum of decile incomes = output - carbon cost + CDR profit + transfer
rep(t,'TAX_REV')   = TAX_REV.l(t);      #new (step 2)
rep(t,'G')         = G.l(t);
rep(t,'gdp_check') = GDP.l(t) - (Y_PROD.l(t) - (P_EMI.l(t) * E_RES.l(t) + COST_EMI.l(t)) - TAX_REV.l(t) + (P_CDR.l(t) * E_CDR.l(t) - COST_CDR.l(t)) + G.l(t));       #sum of decile incomes = output - carbon cost - taxes + CDR profit + transfer
* resource identity: what households receive in total is output minus abatement and removal costs minus non-cash spending (carbon payments and taxes are only moved around)
rep(t,'resource_check') = GDP.l(t) - (Y_PROD.l(t) - COST_EMI.l(t) - COST_CDR.l(t) - g_noncash(t));
* checks (new, step 3): total capital and total savings are the sums over the deciles, both differences should be zero
rep(t,'k_check')   = K.l(t) - sum(d, K_DEC.l(t,d));
rep(t,'s_check')   = S.l(t) - sum(d, S_DEC.l(t,d));
display rep;

Parameter rep_dec(t,d,*) 'capital, savings and saving rate by decile (money in bln$)';
rep_dec(t,d,'K_DEC')    = K_DEC.l(t,d);
rep_dec(t,d,'S_DEC')    = S_DEC.l(t,d);
rep_dec(t,d,'sav_rate') = S_DEC.l(t,d) / Y.l(t,d);
* residual of the Euler equation (zero where the equation is imposed, i.e. in euler mode up to euler_end years before the end)
rep_dec(t,d,'euler_resid')$(sw_euler and ord(t) <= card(t) - euler_end)
        = log(C.l(t+1,d)) - log(C.l(t,d))
          - (log(1 - delta + (1 - TAU_K.l(t+1)) * RK.l(t+1) + TAU_K.l(t+1) * delta) - log(1 + time_pref_hh)) / ineq_aversion;
display rep_dec;

* saving rate of an economy on a balanced growth path (capital grows with population, no taxes, no carbon cost), for comparison with sav_rate
Scalar sav_rate_ss 'saving rate of the balanced growth path (reference value)';
sav_rate_ss = (delta + pop_growth) * alpha / (delta + ineq_aversion * pop_growth + time_pref_hh);
display sav_rate_ss;

Parameter rep_c(t,d) 'consumption by decile in bln$';
rep_c(t,d) = C.l(t,d);
display rep_c;

execute_unload "results.gdx";


