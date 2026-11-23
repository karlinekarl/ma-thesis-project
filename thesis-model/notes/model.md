# Mathematical documentation of `model_cvk.gms`

Source: `thesis-model/model_cvk.gms` (683 lines, single self-contained file; model name `cdr_inequality`).
Line numbers in the form *(l. 431)* refer to that file. This document describes the **model logic only**; the report section (`rep`, `rep_dec`, `rep_c`, `sav_rate_ss`), the summary block (`sm`, `smk`, `File fsum`, `put`), `display` and `execute_unload` are not part of the model and are left out. Starting values (`.l`) are solver hints and are also left out.

Conventions: money in **bln$** (10⁹ $), emissions in **GtCO₂**, one period = one year, period $t=1$ is the year 2026 (see Open questions). A symbol marked **(?)** is unclear and is listed in §7.

---

## 1. Overview

### 1.1 Model type, objective, solve statement

| | |
|---|---|
| Model class | **NLP** (nonlinear program, non-convex: Cobb-Douglas production, power and log functions, cubic cost functions, `exp`) |
| Objective | **maximise** social welfare $\mathcal W$ (eq. `eq_welfare`) |
| GAMS statement | `Model cdr_inequality /all/;` `solve cdr_inequality maximising WELFARE using NLP;` (l. 554–555). No solver option is set, so the default GAMS NLP solver is used. |
| Files | One file. There is no `$include` / `$batinclude`. The only "external" inputs are command-line switches (`--name=value`, read with `$if not set … $set …`). |
| Dimensions (default) | 100 periods, 3 deciles (income shares 5 % / 35 % / 60 %) |

Related but **out of scope** files in the repository: `run_scenarios.sh` and `plot_scenarios.R` (scenario driver / plots), `*.gdx`, `scenario_runs/`, `draft_model_pa.gms` (a separate, older draft).

### 1.2 Structure in words

The model is a **Ramsey-type growth model with heterogeneous households and a climate-policy block**.

* **Input data.** Economy: capital share $\alpha$, depreciation $\delta$, population growth $n$, initial capital–output ratio; decile income shares $\theta_d$ and capital-ownership shares $\chi_d$ (from which labour shares $\lambda_d$ are calibrated); cost parameters of abatement and carbon dioxide removal (CDR); carbon budget; distribution weights of the flows (abatement costs, CDR profits, government transfers); preference parameters ($\iota$, $\eta_T$, $\rho$). The model is calibrated so that period-1 output is 100 trillion $ (10⁵ bln$).
* **Decisions** (solved for simultaneously, all periods at once):
  * climate: abatement rate $\mu_t$ and CDR $E^{\rm cdr}_t$;
  * savings (investment): either one planner (total $S_t$, `--savings=planner`) or each decile on its own via an Euler equation (`--savings=euler`, the default);
  * optionally, the government's constant tax rates $\tau^K$ (`--ktax=free`) and $\tau^L$ (`--ltax=free`);
  * optionally, hours worked $H_{t,d}$ (`--labor_elas>0`, otherwise fixed to 1).
* **Constraints.** Production and factor prices (zero-profit firm with a carbon cost wedge $\pi_t$); household income and budget (income = taxed wage and capital income + distributed carbon/CDR/tax flows; consumption = income − own savings); capital accumulation per decile; government budget; emission accounting; carbon budget and cap; cost and price functions; terminal conditions on capital.
* **Welfare.** Consumption of the deciles is first aggregated within each period with inequality aversion $\iota$ (power mean), then discounted over time with curvature $\eta_T$ and pure time preference $\rho$.

### 1.3 Compile-time switches (command-line options)

| Option | Default | Effect | Symbol / equations affected |
|---|---|---|---|
| `--ndec=<k>` | 3 | Number of deciles; only 1 and 3 are implemented (otherwise `$error`) | $\mathcal D$, $\theta_d$, $\chi_d$ |
| `--horizon=<n>` | 100 | Number of periods $\bar T$ | $\mathcal T$ |
| `--savings=euler\|planner` | euler | Who chooses savings | $\mathbb 1^{\rm eul},\mathbb 1^{\rm plan}$; planner: `eq_s_split`, `eq_invest_cap`, `eq_k_floor`, `eq_terminal`; Euler: `eq_euler`, `eq_s_pin`, `eq_s_htm` |
| `--euler_end=<n>` | 25 | Last $n$ periods: savings pinned instead of Euler | $\bar n_E$ in `eq_euler`, `eq_s_pin` |
| `--htm_n=<k>` | 0 | The $k$ poorest deciles use a rule-of-thumb saving rate (Euler mode only, else `abort`) | set $\mathcal R$; `eq_s_htm` |
| `--htm_kappa=<x>`, `--htm_kappa_d1/2/3=<x>` | 40 | Saving rate of rule-of-thumb deciles, in % of the balanced-growth rate | $\kappa^{\rm htm}_d$, $s^{\rm htm}_d$ |
| `--recycle=existing\|equal\|income` | existing | Shares of carbon revenue | $\gamma^C_d$ in `eq_decile_income` |
| `--taxrec=existing\|equal\|neutral` | existing | Shares of tax revenue (neutral: everyone gets back own tax) | $\gamma^\tau_d$, $\mathbb 1^{\rm tn}$ in `eq_decile_income` |
| `--ktax=fixed\|free`, `--tau_k=<x>` | fixed, 0 | Capital tax fixed at $\tau^{K,0}$ or chosen (one constant rate) | $\mathbb 1^{\rm kfree}$; bounds of $\tau^K$; `eq_tau_const` |
| `--ltax=fixed\|free`, `--tau_l=<x>` | fixed, 0 | Labour tax fixed at $\tau^{L,\rm fix}$ or chosen (one constant rate) | $\mathbb 1^{\rm lfree}$; bounds of $\tau^L$; `eq_tau_l_const` |
| `--labor_elas=<x>` | 0 | Labour supply elasticity $\varphi=x/100$; 0 = hours fixed at 1; else $x\ge 10$ | $\mathbb 1^{\rm lab}$; `eq_hours`, `eq_x` (else `eq_x_off`); bounds of $H$, $\pi$ |
| `--iota=<x>` | 1.45 | Inequality aversion $\iota$ ($\iota=1$ → log aggregation) | $\mathbb 1^{\rm log}$; `eq_cagg` / `eq_cagg_log` |
| `--capskew=<s>` | 0 | Share $s$ of decile 1's capital moved to decile 3 (only for 3 deciles) | $\chi_d$ |
| `--carbon_budget=<x>` | 1000 | Carbon budget $B$ (GtCO₂) | `eq_carbon_budget` |
| `--nocarbon=0\|1` | 0 | 1: abatement and CDR fixed to 0 | bounds of $\mu$, $E^{\rm cdr}$ |
| `--gfloor=0\|1` | 1 | 1: government cash balance $G_t\ge 0$ | bound of $G$ |
| `--borrow=0\|1` | 0 | 1: deciles may have negative savings and capital | bounds of $S_{t,d}$, $K_{t,d}$ |
| `--neutral_cdr` (any value) | off | Abatement-cost and CDR shares proportional to income (not documented in the file header) | $\omega_{t,d,f}$ |
| `--runid=<name>` | results | Name of output files | not model logic |

### 1.4 Default configuration (what is actually active if no switch is set)

Euler savings, 3 deciles, 100 periods, $\bar n_E=25$, no rule-of-thumb deciles, $\tau^K=0$ and $\tau^L=0$ fixed, hours fixed at 1, carbon revenue and tax revenue paid out in the shares $\gamma^0$, $\iota=1.45$, carbon budget 1000 Gt, $G_t\ge0$, no borrowing.
Active equations: `eq_capital_dec`, `eq_k_pool`, `eq_s_pool`, `eq_euler` ($t\le 75$), `eq_s_pin` ($t>75$), `eq_production`, `eq_passthrough`, `eq_wage`, `eq_return_capital`, `eq_x_off`, `eq_decile_income`, `eq_consumption`, `eq_tax_revenue`, `eq_tax_paid`, `eq_gov_balance`, `eq_total_income`, all emission/cost/price equations, `eq_carbon_budget`, `eq_cap_and_trade`, `eq_cagg`, `eq_welfare`. Inactive: `eq_s_split`, `eq_invest_cap`, `eq_k_floor`, `eq_terminal`, `eq_s_htm`, `eq_hours`, `eq_x`, `eq_tau_const`, `eq_tau_l_const`, `eq_cagg_log`.

---

## 2. Sets and indices

Notation: $T$ is written $\bar T$ (= `%horizon%`, default 100); $N=|\mathcal D|$ (= `%ndec%`, default 3).

| Symbol (math) | GAMS name | Type | Indices / domain | Unit | Meaning |
|---|---|---|---|---|---|
| $t\in\mathcal T=\{1,\dots,\bar T\}$ | `t` | Set | — | years | Time periods (l. 76). $\bar T=$ `card(t)` |
| $d,d'\in\mathcal D=\{d_1,\dots,d_N\}$ | `d`, `dd` (alias, l. 89) | Set / alias | — | — | Household groups ("deciles"; with $N=3$ they are terciles 5 % / 35 % / 60 % of income). `dd` is a second copy of $d$ used inside sums |
| $f\in\mathcal F=\{\text{emi},\text{cdr},\text{gov}\}$ | `f` | Set | — | — | Economic flows whose incidence is distributed over deciles: abatement cost, CDR profit, government transfers |
| $\{\bar T\}\subseteq\mathcal T$ | `tlast` | Dynamic subset | `tlast(t) = yes$(ord(t)=card(t))` (l. 82) | — | Last period; only used in `eq_terminal` |
| $\mathcal T^{\rm rep}=\{t\le 100\}$ | `trep` | Dynamic subset | `trep(t) = yes$(ord(t)<=100)` (l. 86) | — | Reporting window. **Not used in any equation** (summary file only) |
| $\mathcal R\subseteq\mathcal D$ | `htm` | Dynamic subset | `htm(d) = yes$(ord(d) <= htm_n)` (l. 93) | — | Rule-of-thumb ("hand-to-mouth") deciles = the `htm_n` poorest. Empty by default |
| $t$ (position) | `ord(t)` | Function | — | — | Equals $t$ here, because the labels are 1…T. $\texttt{ord}(t)<\texttt{card}(t)\Leftrightarrow t<\bar T$ |
| $\bar T$ | `card(t)` | Function | — | — | Number of periods |
| $N$ | `card(d)` | Function | — | — | Number of deciles |
| $d_1$ | `'d1'` | Set element | — | — | Poorest decile (first element) |

---

## 3. Parameters

### 3.1 Scalars (inputs and constants)

| Symbol (math) | GAMS name | Type | Indices | Unit | Meaning |
|---|---|---|---|---|---|
| $t_0=2025$ | `t0` | Scalar (data) | — | year | Initial year; $y_t=t_0+t$ |
| $a_{\rm cdr}=100$ | `a_cdr` | Scalar (data) | — | $/tCO₂ | Fixed part of the CDR marginal cost |
| $b_{\rm cdr}=100$ | `b_cdr` | Scalar (data) | — | $/tCO₂ per Gt² (?) | Curvature of CDR marginal cost, $MC=a+bE^2$. The GAMS label says "$/tCO2" but $E$ is in Gt (?) |
| $b_{\rm emi}=500$ | `b_emi` | Scalar (data) | — | $/tCO₂ | Marginal abatement cost at full abatement ($\mu=1$) |
| $B$ | `carbon_budget` | Scalar (switch) | — | GtCO₂ | Cumulative net emission budget (default 1000) |
| $\iota$ | `iota` | Scalar (switch) | — | — | Inequality aversion within a period (default 1.45) |
| $\eta_T=1.45$ | `eta_time` | Scalar (data) | — | — | Curvature of welfare across time; also in the Euler equation |
| $\rho=0.015$ | `time_pref` | Scalar (data) | — | 1/yr | Pure rate of social time preference |
| $\rho_{hh}$ | `time_pref_hh` | Scalar (calc.) | — | 1/yr | Households' time preference; $\rho_{hh}=\rho$ (l. 294) |
| $\alpha=0.3$ | `alpha` | Scalar (data) | — | — | Capital share in Cobb-Douglas production |
| $\delta=0.08$ | `delta` | Scalar (data) | — | 1/yr | Depreciation rate of capital |
| $\kappa_Y=2.8$ | `k_y0` | Scalar (data) | — | yr | Initial capital–output ratio $K_1/Y_1$ |
| $n=0.005$ | `pop_growth` | Scalar (data) | — | 1/yr | Population (labour) growth rate |
| $A$ | `A` | Scalar (calib.) | — | — | Total factor productivity, §3.4 |
| $K_0$ | `K0` | Scalar (calib.) | — | bln$ | Initial capital stock (= $K_1$), §3.4 |
| $\underline\kappa=2.75$ | `k_term` | Scalar (data) | — | yr | Minimum capital–output ratio (planner mode only) |
| $\tau^{K,0}$ | `tau_k0` | Scalar (switch) | — | — | Fixed capital tax rate (`--tau_k`, default 0) |
| $\tau^{L,\rm fix}$ | `tau_l_fixed` | Scalar (switch) | — | — | Fixed labour tax rate (`--tau_l`, default 0) |
| $c^s=10^4$ | `c_scale` | Scalar (data) | — | bln$ | Scaling of consumption inside the aggregation (numerical only; it cancels out of $\bar C_t$ algebraically, see §7) |
| $\bar n_E$ | `euler_end` | Scalar (switch) | — | periods | Number of final periods where savings are pinned (default 25) |
| $\varphi$ | `labor_phi` | Scalar (calc.) | — | — | Frisch elasticity of hours w.r.t. the net wage $=$ `labor_elas`/100 |
| $\mathbb 1^{\rm plan}$ | `sw_planner` | Switch (0/1) | — | — | 1 if `--savings=planner` |
| $\mathbb 1^{\rm eul}$ | `sw_euler` | Switch (0/1) | — | — | 1 if `--savings=euler` ($=1-\mathbb 1^{\rm plan}$) |
| $\mathbb 1^{\rm kfree}$ | `sw_ktax_free` | Switch (0/1) | — | — | 1 if `--ktax=free` |
| $\mathbb 1^{\rm lfree}$ | `sw_ltax_free` | Switch (0/1) | — | — | 1 if `--ltax=free` |
| $\mathbb 1^{\rm tn}$ | `sw_taxneutral` | Switch (0/1) | — | — | 1 if `--taxrec=neutral` |
| $\mathbb 1^{\rm log}$ | `sw_logwelf` | Switch (0/1) | — | — | $=1$ if $\lvert\iota-1\rvert<10^{-9}$ |
| $\mathbb 1^{\rm lab}$ | `sw_labor` | Switch (0/1) | — | — | $=1$ if $\varphi>0$ |

### 3.2 Parameters indexed over time and/or deciles

| Symbol (math) | GAMS name | Type | Indices | Unit | Meaning |
|---|---|---|---|---|---|
| $y_t=t_0+t$ | `year(t)` | Parameter (calc.) | $t$ | year | Calendar year (2026…2125 for $\bar T=100$) |
| $L_t$ | `L(t)` | Parameter (calc.) | $t$ | index (1 at $t=1$) | Labour = population index, $L_t=(1+n)^{t-1}$ |
| $\sigma_t=4\cdot10^{-4}$ | `sigma(t)` | Parameter (data) | $t$ | tCO₂/$ ≡ GtCO₂/bln$ | Baseline carbon intensity of GDP |
| $\bar E_t=10^5$ | `ets(t)` | Parameter (data) | $t$ | GtCO₂ | Cap on net emissions per period (non-binding by default) |
| $\bar g_t=0$ | `g_noncash(t)` | Parameter (data) | $t$ | bln$ | Non-cash government spending (public services) |
| $\theta_d$ | `dec_share(d)` | Parameter (data) | $d$ | — | Income share of decile $d$ in baseline income |
| $\chi_d$ | `cap_share(d)` | Parameter (data/calc.) | $d$ | — | Share of decile $d$ in initial capital stock; $\sum_d\chi_d=1$ |
| $\lambda_d$ | `lab_share(d)` | Parameter (calc.) | $d$ | — | Share of decile $d$ in labour (wage income); $\sum_d\lambda_d=1$ |
| $y^0_{t,d}$ | `y0(t,d)` | Parameter (calc.) | $t,d$ | bln$ | Baseline income of decile $d$ ($=\theta_d\cdot10^5$); used for calibration and for $\omega$ |
| $\varepsilon_f$ | `eta(f)` | Parameter (data) | $f$ | — | Distribution elasticity of flow $f$: $\varepsilon_{\rm emi}=0.8$, $\varepsilon_{\rm cdr}=2$, $\varepsilon_{\rm gov}=1$ |
| $\omega_{t,d,f}$ | `w(t,d,f)` | Parameter (calc.) | $t,d,f$ | — | Share of flow $f$ accruing to decile $d$ |
| $\tau^{L,0}_d=0$ | `tau_l0(d)` | Parameter (data) | $d$ | — | Baseline labour tax schedule (hours $=1$ at this tax) |
| $\gamma^0_d$ | `h0(d)` | Parameter (calc.) | $d$ | — | Shares of decile $d$ in existing government transfers; $\sum_d\gamma^0_d=1$ |
| $\gamma^C_d$ | `h_carbon(d)` | Parameter (calc.) | $d$ | — | Shares of decile $d$ in carbon revenue (`--recycle`) |
| $\gamma^\tau_d$ | `h_tax(d)` | Parameter (calc.) | $d$ | — | Shares of decile $d$ in tax revenue (`--taxrec`; unused if neutral) |
| $\kappa^{\rm htm}_d$ | `htm_kappa(d)` | Parameter (switch) | $d$ | % | Saving rate of a rule-of-thumb decile in % of the balanced-growth saving rate |
| $s^{\rm htm}_d$ | `s_htm(d)` | Parameter (calc.) | $d$ | — | Saving rate (share of income) of a rule-of-thumb decile |

### 3.3 Not parameters of the equations (for completeness)

`rep`, `rep_dec`, `rep_c`, `sav_rate_ss`, `sm`, `smk`, `sm_mod`, `sm_sol`, `sm_yr1`, `sm_yr2`, `fsum`: report/summary only (omitted).

### 3.4 Definitions and calibration (in the order of the code)

**Population index** (l. 173): $L_t=(1+n)^{t-1}$.

**Income shares** (l. 146–154): $N=1$: $\theta_{d_1}=1$. $N=3$: $(\theta_{d_1},\theta_{d_2},\theta_{d_3})=(0.05,\,0.35,\,0.60)$. Otherwise `$error`.

**Capital shares** (l. 160–168), with $s=$ `capskew`:
$$N=1:\ \chi_{d_1}=1;\qquad N=3:\ \chi_d=\theta_d,\ \ \chi_{d_3}\leftarrow\chi_{d_3}+s\,\chi_{d_1},\ \ \chi_{d_1}\leftarrow(1-s)\,\chi_{d_1}.$$

**Baseline income** (l. 169): $y^0_{t,d}=\theta_d\cdot 100\cdot10^{3}=\theta_d\cdot10^5$ bln$ (100 trillion $ in total).

**Calibration of production** (l. 177–178):
$$K_0=\kappa_Y\sum_{d}y^0_{1,d},\qquad A=\frac{\sum_d y^0_{1,d}}{K_0^{\alpha}\,L_1^{1-\alpha}}.$$

**Labour shares** (l. 185): $\displaystyle \lambda_d=\frac{\theta_d-\alpha\chi_d}{1-\alpha}$, so that $\alpha\chi_d+(1-\alpha)\lambda_d=\theta_d$. Checks (`abort`): $\sum_d\chi_d=1$ and $\lambda_d\ge0$.

**Distribution shares** (l. 201–203):
$$\omega_{t,d,f}=\frac{(y^0_{t,d})^{\varepsilon_f}}{\sum_{d'}(y^0_{t,d'})^{\varepsilon_f}}\qquad\forall t,d,f.$$
With `--neutral_cdr` set (l. 205), $\omega_{t,d,\rm cdr}=\omega_{t,d,\rm emi}=y^0_{t,d}/\sum_{d'}y^0_{t,d'}=\theta_d$.
Since $\varepsilon_{\rm gov}=1$, $\omega_{t,d,\rm gov}=\theta_d$.

**Transfer shares** (l. 214): $\gamma^0_d=\omega_{1,d,\rm gov}\ (=\theta_d)$; check $\sum_d\gamma^0_d=1$.

**Carbon revenue shares** (l. 218–226) / **tax revenue shares** (l. 229–239):
$$\gamma^C_d=\begin{cases}\gamma^0_d&\text{recycle = existing}\\ 1/N&\text{equal}\\ \theta_d&\text{income}\end{cases}\qquad
\gamma^\tau_d=\begin{cases}\gamma^0_d&\text{taxrec = existing (and neutral, not used)}\\ 1/N&\text{equal}\end{cases}$$
and $\mathbb 1^{\rm tn}=1$ iff taxrec = neutral.

**Switches** (l. 243–262, 283): $\mathbb 1^{\rm kfree}=1$ iff `ktax=free`; $\mathbb 1^{\rm lfree}=1$ iff `ltax=free`; $\mathbb 1^{\rm plan}=1,\mathbb 1^{\rm eul}=0$ iff `savings=planner` (otherwise reversed); $\mathbb 1^{\rm log}=\mathbb 1[\lvert\iota-1\rvert<10^{-9}]$; $\varphi=\texttt{labor\_elas}/100$, $\mathbb 1^{\rm lab}=\mathbb 1[\varphi>0]$.

**Rule-of-thumb saving rate** (l. 268–272):
$$\kappa^{\rm htm}_d=\texttt{htm\_kappa}\ (\text{or the decile-specific override}),\qquad s^{\rm htm}_d=\frac{\kappa^{\rm htm}_d}{100}\cdot\frac{(\delta+n)\,K_0}{\sum_{d'}y^0_{1,d'}}=\frac{\kappa^{\rm htm}_d}{100}(\delta+n)\,\kappa_Y .$$

**Rule-of-thumb set** (l. 93): $\mathcal R=\{d_k: k\le\texttt{htm\_n}\}$.

**Other hard-coded values:** $\sigma_t=4\cdot10^{-4}$, $\bar E_t=10^5$, $\bar g_t=0$, $\tau^{L,0}_d=0$.

**Integrity checks (`abort`)**: $\sum_d\chi_d=1$; $\lambda_d\ge0$; $\sum_d\gamma^0_d=1$; $\mathcal R\neq\emptyset\Rightarrow\mathbb 1^{\rm eul}=1$; $\varphi=0$ or $\varphi\ge0.1$.

---

## 4. Variables

All variables are declared in a `Variables` block, i.e. they are **free** (type `free`, continuous); restrictions come only from the bounds in the last column. No `positive`, `binary` or `integer` variables exist. The bounds are collected again in §6.8. $\mathcal W$ (WELFARE) is the objective variable.

Shorthand used below: $\mathrm{CC}_t:=p^E_tE^{\rm res}_t+\Gamma^E_t$ (carbon cost of firms), and $\bar H_t:=\sum_{d}\lambda_dH_{t,d}$ (labour in efficiency units relative to $L_t$).

| Symbol (math) | GAMS name | Type | Indices | Unit | Meaning | Bounds (see §6.8) |
|---|---|---|---|---|---|---|
| $\mathcal W$ | `WELFARE` | free | — | utility | Objective: discounted aggregate welfare | — |
| $\bar C_t$ | `CAGG(t)` | free | $t$ | bln$ | Consumption of deciles aggregated within period $t$ (inequality aversion $\iota$) | $\ge10^{-6}$ |
| $C_{t,d}$ | `C(t,d)` | free | $t,d$ | bln$ | Consumption of decile $d$ (income − own savings) | $\ge10^{-6}$ |
| $X_{t,d}$ | `X(t,d)` | free | $t,d$ | bln$ | Consumption plus free time gained (GHH composite); equals $C_{t,d}$ if hours fixed | $\ge10^{-6}$ |
| $Y_{t,d}$ | `Y(t,d)` | free | $t,d$ | bln$ | Final (disposable) income of decile $d$ | — |
| $S_{t,d}$ | `S_DEC(t,d)` | free | $t,d$ | bln$ | Savings = investment of decile $d$ | $\ge0$ ($-\infty$ if borrow) |
| $S_t$ | `S(t)` | free | $t$ | bln$ | Total savings = investment | $\ge0$ |
| $K_{t,d}$ | `K_DEC(t,d)` | free | $t,d$ | bln$ | Capital owned by decile $d$ at the start of period $t$ (state) | $\ge0$ ($-\infty$ if borrow); $K_{1,d}=\chi_dK_0$ fixed |
| $K_t$ | `K(t)` | free | $t$ | bln$ | Total capital stock at start of period $t$ | $\ge10^{-6}$; $K_1=K_0$ fixed |
| $Y^{\rm P}_t$ | `Y_PROD(t)` | free | $t$ | bln$ | Gross output from production, before carbon cost | $\ge1$ |
| $\pi_t$ | `PASSTHROUGH(t)` | free | $t$ | — | Share of gross output left for wages and capital after carbon cost | $\ge10^{-3}$ if $\mathbb 1^{\rm lab}$ |
| $W_t$ | `WAGE(t)` | free | $t$ | bln$ per unit of efficiency labour | Wage per unit of labour | — |
| $r_t$ | `RK(t)` | free | $t$ | 1/yr (bln$ per bln$ of capital) | Return (rental rate) on capital | $\ge0$ |
| $H_{t,d}$ | `HOURS(t,d)` | free | $t,d$ | index (1 = baseline) | Hours worked by decile $d$ | $=1$ if not labour; $[10^{-3},3]$ if labour |
| $\mathrm{GDP}_t$ | `GDP(t)` | free | $t$ | bln$ | Total income $=\sum_dY_{t,d}$ | — |
| $G_t$ | `G(t)` | free | $t$ | bln$ | Government balance (cash transfers) | $\ge0$ if gfloor |
| $\mathrm{TR}_t$ | `TAX_REV(t)` | free | $t$ | bln$ | Revenue from capital and labour taxes | — |
| $\Theta_{t,d}$ | `TAX_PAID(t,d)` | free | $t,d$ | bln$ | Capital and labour tax paid by decile $d$ | — |
| $\tau^K_t$ | `TAU_K(t)` | free | $t$ | — | Capital tax rate | fixed $=\tau^{K,0}$ or $[0,1]$ |
| $\tau^L_{t,d}$ | `TAU_L(t,d)` | free | $t,d$ | — | Labour tax rate of decile $d$ | fixed $=\tau^{L,\rm fix}$ or $[0,0.95]$ |
| $\mu_t$ | `MIU(t)` | free | $t$ | — (share) | Abatement rate (controlled fraction of emissions) | $[0,1]$; $=0$ if nocarbon |
| $E^{\rm res}_t$ | `E_RES(t)` | free | $t$ | GtCO₂ | Residual (unabated) emissions | $\ge0$ |
| $E^{\rm cdr}_t$ | `E_CDR(t)` | free | $t$ | GtCO₂ | Carbon dioxide removal | $[0,10]$; $=0$ if nocarbon |
| $E_t$ | `E(t)` | free | $t$ | GtCO₂ | Net emissions | — |
| $\Gamma^E_t$ | `COST_EMI(t)` | free | $t$ | bln$ | Total abatement cost | — |
| $\Gamma^R_t$ | `COST_CDR(t)` | free | $t$ | bln$ | Total CDR cost | — |
| $m^E_t$ | `MC_EMI(t)` | free | $t$ | $/tCO₂ | Marginal abatement cost | — |
| $m^R_t$ | `MC_CDR(t)` | free | $t$ | $/tCO₂ | Marginal CDR cost | — |
| $p^E_t$ | `P_EMI(t)` | free | $t$ | $/tCO₂ ≡ bln$/GtCO₂ | Carbon price on residual emissions | — |
| $p^R_t$ | `P_CDR(t)` | free | $t$ | $/tCO₂ ≡ bln$/GtCO₂ | Price paid for CDR | — |

(30 variables.)

---

## 5. Objective function

The objective is built in three steps: aggregate over deciles (`eq_cagg` / `eq_cagg_log`), then discount over time (`eq_welfare`).

### 5.1 Aggregation of decile consumption within a period — `eq_cagg`, `eq_cagg_log` *(l. 548–549)*

If $\iota\neq1$ (`eq_cagg`, active if $\mathbb 1^{\rm log}=0$):
$$\bar C_t \;=\; c^s\left(\frac1N\sum_{d\in\mathcal D}\left(\frac{X_{t,d}}{c^s}\right)^{1-\iota}\right)^{\frac1{1-\iota}}\qquad\forall\,t\in\mathcal T.$$

If $\iota=1$ (`eq_cagg_log`, active if $\mathbb 1^{\rm log}=1$):
$$\bar C_t \;=\; c^s\exp\!\left(\frac1N\sum_{d\in\mathcal D}\ln\frac{X_{t,d}}{c^s}\right)\qquad\forall\,t\in\mathcal T.$$

*Meaning.* The aggregate is an equal-weight power mean of the deciles' consumption $X$ with exponent $1-\iota$. $\iota=0$: plain average; $\iota=1$: geometric mean; $\iota\to\infty$: only the poorest decile counts. $c^s$ only rescales numbers.

### 5.2 Social welfare — `eq_welfare` *(l. 550)*

$$\mathcal W\;=\;\sum_{t\in\mathcal T}\frac{1}{(1+\rho)^{\,y_t-t_0}}\left(\frac{\bar C_t^{\,1-\eta_T}}{1-\eta_T}-1\right),\qquad y_t-t_0=t .$$

*Meaning.* Welfare is the discounted sum over periods of a CRRA utility (curvature $\eta_T$) of the aggregate consumption. The "$-1$" is a constant that does not change the optimal decisions.

### 5.3 Optimisation problem

$$\max_{\{\text{all variables}\}}\ \mathcal W\quad\text{s.t. the constraints of §6 and the bounds of §6.8.}$$

---

## 6. Constraints

Throughout, $\forall t$ means $\forall t\in\mathcal T$ and $\forall d$ means $\forall d\in\mathcal D$. "Active if" gives the GAMS `$`-condition.

### 6.1 Production and factor prices

**Production** — `eq_production` *(l. 482)*
$$Y^{\rm P}_t=A\,K_t^{\alpha}\Big(L_t\,\bar H_t\Big)^{1-\alpha},\qquad \bar H_t=\sum_{d}\lambda_dH_{t,d}\qquad\forall t.$$
*Meaning.* Gross output is Cobb-Douglas in capital and labour in efficiency units. With fixed hours ($H=1$), $\bar H_t=1$ since $\sum_d\lambda_d=1$ and output is $AK^\alpha L^{1-\alpha}$.

**Pass-through of output after the carbon cost** — `eq_passthrough` *(l. 488)*
$$\pi_t=1-\frac{p^E_tE^{\rm res}_t+\Gamma^E_t}{Y^{\rm P}_t}\qquad\forall t.$$
*Meaning.* Firms first pay the carbon cost (carbon payments on residual emissions plus abatement cost) out of output; $\pi_t$ is the share of gross output that remains for wages and capital income ($\pi=1$: no carbon cost).

**Wage = marginal product of labour** — `eq_wage` *(l. 489)*
$$W_t=\frac{(1-\alpha)\,Y^{\rm P}_t\,\pi_t}{L_t\,\bar H_t}\qquad\forall t.$$
*Meaning.* The wage per unit of efficiency labour equals the marginal product of labour, scaled by the pass-through share.

**Return on capital = marginal product of capital** — `eq_return_capital` *(l. 490)*
$$r_t=\frac{\alpha\,Y^{\rm P}_t\,\pi_t}{K_t}\qquad\forall t.$$
*Meaning.* The rental rate of capital is its marginal product times $\pi_t$. Together with `eq_wage`, factor payments exhaust $\pi_tY^{\rm P}_t$: $W_tL_t\bar H_t+r_tK_t=\pi_tY^{\rm P}_t$ (zero profit).

### 6.2 Labour supply

**Hours worked** — `eq_hours` *(l. 471)*, active if $\mathbb 1^{\rm lab}=1$
$$H_{t,d}=\left(\frac{\pi_t\,(1-\tau^L_{t,d})}{1-\tau^{L,0}_d}\right)^{\varphi}\qquad\forall t,d.$$
*Meaning.* Hours follow the net wage relative to the baseline tax schedule with elasticity $\varphi$ (no income effect). Hours are 1 at the baseline tax and without carbon cost. If $\mathbb 1^{\rm lab}=0$, $H_{t,d}=1$ is fixed by the bounds.

**Consumption-plus-free-time composite** — `eq_x` *(l. 476–477)*, active if $\mathbb 1^{\rm lab}=1$
$$X_{t,d}=C_{t,d}-(1-\tau^{L,0}_d)(1-\alpha)\,Y^{\rm P}_t\,\frac{\lambda_d}{\bar H_t}\cdot\frac{H_{t,d}^{\,1+1/\varphi}-1}{1+1/\varphi}\qquad\forall t,d.$$
*Meaning.* GHH preferences: welfare counts consumption minus the change in the effort cost of working, measured against baseline hours ($H=1$). The effort-cost scale is chosen so that $H=1$ is optimal at the baseline tax.

**Composite = consumption if hours are fixed** — `eq_x_off` *(l. 478)*, active if $\mathbb 1^{\rm lab}=0$
$$X_{t,d}=C_{t,d}\qquad\forall t,d.$$
*Meaning.* Without labour supply choice there is no leisure term.

### 6.3 Household income and consumption

**Decile income** — `eq_decile_income` *(l. 497–503)*
$$\begin{aligned}
Y_{t,d}={}&(1-\tau^L_{t,d})\,W_t\,L_t\,\lambda_d\,H_{t,d}
+\big((1-\tau^K_t)\,r_t+\tau^K_t\,\delta\big)K_{t,d}\\
&-\mathrm{CC}_t\,\big(\omega_{t,d,\rm emi}-\theta_d\big)
+\big(p^R_tE^{\rm cdr}_t-\Gamma^R_t\big)\,\omega_{t,d,\rm cdr}\\
&+(1-\mathbb 1^{\rm tn})\,\mathrm{TR}_t\,\gamma^\tau_d+\mathbb 1^{\rm tn}\,\Theta_{t,d}\\
&+\big(-p^R_tE^{\rm cdr}_t-\bar g_t\big)\,\gamma^0_d
+p^E_tE^{\rm res}_t\,\gamma^C_d\qquad\forall t,d,
\end{aligned}$$
with $\mathrm{CC}_t=p^E_tE^{\rm res}_t+\Gamma^E_t$.
*Meaning.* Income of a decile = wage income after labour tax + capital income after capital tax (the tax is on the return net of depreciation) − the correction that makes the decile bear exactly the share $\omega_{\cdot,\cdot,\rm emi}$ of the carbon cost instead of its income share $\theta_d$ + its share of CDR profits + its share of tax revenue (or its own tax back if neutral) + its share of carbon revenue, minus the CDR payments and non-cash spending carried by the existing transfer shares $\gamma^0$.

**Consumption** — `eq_consumption` *(l. 506)*
$$C_{t,d}=Y_{t,d}-S_{t,d}\qquad\forall t,d.$$
*Meaning.* Households consume what they do not save.

*Derived identity (not an equation of the model; follows from §6.1, 6.3, 6.5 and used in the GAMS checks `resource_check`, `gdp_check`):*
$$\mathrm{GDP}_t=Y^{\rm P}_t-\Gamma^E_t-\Gamma^R_t-\bar g_t .$$
*(Carbon payments and taxes are only redistributed.)*

### 6.4 Capital and savings

**Capital accumulation per decile** — `eq_capital_dec` *(l. 431)*, for $t<\bar T$ (`ord(t)<card(t)`)
$$K_{t+1,d}=(1-\delta)\,K_{t,d}+S_{t,d}\qquad\forall t\in\{1,\dots,\bar T-1\},\ d.$$
*Meaning.* Next period's capital is the undepreciated stock plus savings. There is no equation for $K_{\bar T+1}$.

**Capital pool** — `eq_k_pool` *(l. 432)*
$$K_t=\sum_{d}K_{t,d}\qquad\forall t.$$
*Meaning.* The total capital stock (used in production) is the sum over deciles.

**Savings pool** — `eq_s_pool` *(l. 433)*
$$S_t=\sum_{d}S_{t,d}\qquad\forall t.$$
*Meaning.* Total savings is the sum over deciles.

#### Planner mode (`--savings=planner`, active if $\mathbb 1^{\rm plan}=1$)

**Savings split** — `eq_s_split` *(l. 437)*
$$S_{t,d}=\chi_d\,S_t\qquad\forall t,d.$$
*Meaning.* The planner chooses $S_t$; each decile pays its capital-ownership share.

**Investment cap** — `eq_invest_cap` *(l. 460)*
$$S_t\le\mathrm{GDP}_t\qquad\forall t.$$
*Meaning.* Investment cannot exceed total income (with $S_t\ge0$ from the bounds).

**Capital floor** — `eq_k_floor` *(l. 463)*
$$K_t\ge\underline\kappa\,Y^{\rm P}_t\qquad\forall t.$$
*Meaning.* Capital must be at least $\underline\kappa$ times gross output in every period (avoids running capital down at the end of the horizon).

**Terminal condition** — `eq_terminal` *(l. 466)*
$$(1-\delta)K_{\bar T}+S_{\bar T}\ \ge\ \underline\kappa\,Y^{\rm P}_{\bar T}.$$
*Meaning.* The capital stock left after the last period must also satisfy the minimum capital–output ratio (written with `sum(tlast, …)` over the single last period).

#### Euler mode (`--savings=euler`, active if $\mathbb 1^{\rm eul}=1$)

**Euler equation** — `eq_euler` *(l. 447–448)*, for $t\le\bar T-\bar n_E$ (`ord(t) <= card(t)-euler_end`) and $d\notin\mathcal R$
$$\ln X_{t+1,d}-\ln X_{t,d}=\frac{\ln\!\big(1-\delta+(1-\tau^K_{t+1})\,r_{t+1}+\tau^K_{t+1}\,\delta\big)-\ln(1+\rho_{hh})}{\eta_T}\qquad\forall t\le\bar T-\bar n_E,\ d\in\mathcal D\setminus\mathcal R.$$
*Meaning.* Each decile saves until the marginal utility of consuming one unit today equals the discounted marginal utility of the after-tax gross return on capital tomorrow. Households take prices, taxes and transfers as given; the equation holds for the composite $X$ (decile total, not per person).

**Pinned savings at the end of the horizon** — `eq_s_pin` *(l. 453)*, for $t>\bar T-\bar n_E$ and $d\notin\mathcal R$
$$S_{t,d}=(\delta+n)\,K_{t,d}\qquad\forall t>\bar T-\bar n_E,\ d\in\mathcal D\setminus\mathcal R.$$
*Meaning.* In the last $\bar n_E$ periods each decile saves just enough for its capital to grow with the population ($K_{t+1,d}=(1+n)K_{t,d}$). Replaces the terminal conditions of the planner.

**Rule-of-thumb saving** — `eq_s_htm` *(l. 458)*, for $d\in\mathcal R$ (all periods)
$$S_{t,d}=s^{\rm htm}_d\,Y_{t,d}\qquad\forall t,\ d\in\mathcal R.$$
*Meaning.* The $\texttt{htm\_n}$ poorest deciles do not optimise; they save a fixed share of income. Empty by default.

### 6.5 Government and taxes

**Tax revenue** — `eq_tax_revenue` *(l. 510)*
$$\mathrm{TR}_t=\tau^K_t\,(r_t-\delta)\,K_t+\sum_{d}\tau^L_{t,d}\,W_t\,L_t\,\lambda_d\,H_{t,d}\qquad\forall t.$$
*Meaning.* Revenue from the capital tax (on the return net of depreciation) plus the labour tax on wage income.

**Tax paid by a decile** — `eq_tax_paid` *(l. 511)*
$$\Theta_{t,d}=\tau^K_t\,(r_t-\delta)\,K_{t,d}+\tau^L_{t,d}\,W_t\,L_t\,\lambda_d\,H_{t,d}\qquad\forall t,d.$$
*Meaning.* The capital and labour tax paid by decile $d$; $\sum_d\Theta_{t,d}=\mathrm{TR}_t$. It is paid back in `eq_decile_income` if `taxrec=neutral`.

**Free capital tax: constant over time** — `eq_tau_const` *(l. 513)*, active if $\mathbb 1^{\rm kfree}=1$
$$\tau^K_t=\tau^K_1\qquad\forall t\in\mathcal T,\ t>1.$$
*Meaning.* If the government chooses the capital tax, it chooses one rate (in $[0,1]$) for all periods.

**Free labour tax: constant over time and deciles** — `eq_tau_l_const` *(l. 516)*, active if $\mathbb 1^{\rm lfree}=1$
$$\tau^L_{t,d}=\tau^L_{1,d_1}\qquad\forall t,d\ \text{with}\ (t>1\ \text{or}\ d\neq d_1).$$
*Meaning.* If the government chooses the labour tax, it chooses one flat rate (in $[0,0.95]$) for all periods and all deciles.

**Government balance** — `eq_gov_balance` *(l. 517)*
$$G_t=\mathrm{TR}_t+p^E_tE^{\rm res}_t-p^R_tE^{\rm cdr}_t-\bar g_t\qquad\forall t.$$
*Meaning.* Cash transfers = tax revenue + carbon revenue − payments to CDR providers − non-cash spending. $G_t$ appears in no other equation; its only role is the bound $G_t\ge0$ (if `gfloor=1`), see §7.

**Total income** — `eq_total_income` *(l. 518)*
$$\mathrm{GDP}_t=\sum_dY_{t,d}\qquad\forall t.$$
*Meaning.* Total income is the sum of the decile incomes.

### 6.6 Emissions and climate policy

**Residual emissions** — `eq_res_emissions` *(l. 522)*
$$E^{\rm res}_t=\sigma_t\,\mathrm{GDP}_t\,(1-\mu_t)\qquad\forall t.$$
*Meaning.* Baseline emissions (carbon intensity × income) times the share that is not abated.

**Net emissions** — `eq_total_emissions` *(l. 523)*
$$E_t=E^{\rm res}_t-E^{\rm cdr}_t\qquad\forall t.$$
*Meaning.* Net emissions are residual emissions minus removals.

**Carbon budget** — `eq_carbon_budget` *(l. 527)*
$$\sum_{t\in\mathcal T}E_t\le B .$$
*Meaning.* Cumulative net emissions over the whole horizon cannot exceed the carbon budget.

**Cap on emissions per period** — `eq_cap_and_trade` *(l. 528)*
$$E_t\le\bar E_t\qquad\forall t.$$
*Meaning.* Per-period emission cap (with $\bar E_t=10^5$ effectively not binding).

### 6.7 Costs and prices of climate policy

**Abatement cost** — `eq_emi_cost` *(l. 532)*
$$\Gamma^E_t=\sigma_t\,\mathrm{GDP}_t\,\frac{b_{\rm emi}\,\mu_t^{3}}{3}\qquad\forall t.$$
*Meaning.* Integral of the marginal abatement cost $b_{\rm emi}\mu^2$ over the abated tons $\sigma_t\mathrm{GDP}_t\mu_t$.

**CDR cost** — `eq_cdr_cost` *(l. 533)*
$$\Gamma^R_t=a_{\rm cdr}\,E^{\rm cdr}_t+\frac{b_{\rm cdr}\,(E^{\rm cdr}_t)^3}{3}\qquad\forall t.$$
*Meaning.* Integral of the marginal removal cost $a_{\rm cdr}+b_{\rm cdr}E^2$ over the removed amount.

**Marginal abatement cost** — `eq_emi_marg_cost` *(l. 535)*
$$m^E_t=b_{\rm emi}\,\mu_t^{2}\qquad\forall t.$$
*Meaning.* Marginal abatement cost rises quadratically in the abatement rate.

**Marginal CDR cost** — `eq_cdr_marg_cost` *(l. 536)*
$$m^R_t=a_{\rm cdr}+b_{\rm cdr}\,(E^{\rm cdr}_t)^2\qquad\forall t.$$
*Meaning.* Marginal CDR cost has a fixed part and a quadratic part.

**Carbon price** — `eq_price_emi` *(l. 538)*
$$p^E_t=m^E_t\qquad\forall t.$$
*Meaning.* The carbon price on residual emissions equals the marginal abatement cost (cost-effective abatement).

**CDR price** — `eq_price_cdr` *(l. 539)*
$$p^R_t=m^R_t\qquad\forall t.$$
*Meaning.* CDR providers are paid their marginal cost (so they earn the profit $p^RE^{\rm cdr}-\Gamma^R$, distributed with weights $\omega_{\cdot,\cdot,\rm cdr}$).

### 6.8 Variable bounds, fixings and conditional restrictions (part of the model)

All hold $\forall t\in\mathcal T,\ d\in\mathcal D$ unless stated otherwise.

| Variable | Bound / fixing | Condition | GAMS (l.) | Purpose |
|---|---|---|---|---|
| $C_{t,d}$ | $\ge10^{-6}$ | always | 331 | Consumption positive (enters fractional power/log) |
| $X_{t,d}$ | $\ge10^{-6}$ | always | 332 | Same |
| $K_t$ | $\ge10^{-6}$ | always | 333 | Strictly positive (fractional power) |
| $Y^{\rm P}_t$ | $\ge1$ | always | 334 | Avoid division by zero in `eq_passthrough` |
| $r_t$ | $\ge0$ | always | 335 | Keeps $\ln(\cdot)$ in `eq_euler` defined (solver safeguard) |
| $K_1$ | $=K_0$ | $t=1$ | 336 | Initial capital |
| $S_t$ | $\ge0$ | always | 337 | No disinvestment (upper bound via `eq_invest_cap`) |
| $K_{t,d}$ | $\ge0$ | always | 338 | Capital can be zero (e.g. capskew=1) |
| $\bar C_t$ | $\ge10^{-6}$ | always | 339 | Positive aggregate |
| $G_t$ | $\ge0$ | gfloor $=1$ | 341 | Cash transfers cannot be negative |
| $K_{1,d}$ | $=\chi_dK_0$ | $t=1$ | 342 | Initial capital by decile |
| $S_{t,d}$ | $\ge0$ | always | 343 | No borrowing |
| $S_{t,d}$ | $\ge-\infty$ (lower bound removed) | borrow $=1$ | 345 | Allow debt |
| $K_{t,d}$ | $\ge-\infty$ (lower bound removed) | borrow $=1$ | 346 | Allow negative capital (also removes the lower bound at $t=1$; since $K_1=K_0$ and $K_{1,d}\le\chi_dK_0$, $K_{1,d}=\chi_dK_0$ still holds) |
| $E^{\rm cdr}_t$ | $[0,10]$ | always | 364–365 | CDR between 0 and 10 GtCO₂ per period |
| $E^{\rm res}_t$ | $\ge0$ | always | 366 | Residual emissions non-negative |
| $\mu_t$ | $[0,1]$ | always | 367–368 | Abatement rate |
| $\mu_t$ | $=0$ | nocarbon $=1$ | 369 | No abatement |
| $E^{\rm cdr}_t$ | $=0$ | nocarbon $=1$ | 370 | No CDR |
| $\tau^K_t$ | $=\tau^{K,0}$ | $\mathbb 1^{\rm kfree}=0$ | 372 | Fixed capital tax |
| $\tau^K_t$ | $[0,1]$ | $\mathbb 1^{\rm kfree}=1$ | 373–374 | Free capital tax (one rate, via `eq_tau_const`) |
| $\tau^L_{t,d}$ | $=\tau^{L,\rm fix}$ | $\mathbb 1^{\rm lfree}=0$ | 378 | Fixed labour tax |
| $\tau^L_{t,d}$ | $[0,0.95]$ | $\mathbb 1^{\rm lfree}=1$ | 379–380 | Free labour tax (one rate, via `eq_tau_l_const`); 0.95 keeps the net wage positive |
| $H_{t,d}$ | $=1$ | $\mathbb 1^{\rm lab}=0$ | 383 | Fixed hours |
| $H_{t,d}$ | $[10^{-3},3]$ | $\mathbb 1^{\rm lab}=1$ | 384–385 | Hours between 0.001 and 3 (baseline = 1) |
| $\pi_t$ | $\ge10^{-3}$ | $\mathbb 1^{\rm lab}=1$ | 386 | Fractional power in `eq_hours` |

Without any bound (free from $-\infty$ to $+\infty$): $\mathcal W$, $Y_{t,d}$, $W_t$, $\mathrm{GDP}_t$, $\mathrm{TR}_t$, $\Theta_{t,d}$, $E_t$, $\Gamma^E_t$, $\Gamma^R_t$, $m^E_t$, $m^R_t$, $p^E_t$, $p^R_t$; and conditionally $\pi_t$ (if $\mathbb 1^{\rm lab}=0$) and $G_t$ (if gfloor $=0$).

### 6.9 Equation index

| # | GAMS name | Section | Active if | Domain |
|---|---|---|---|---|
| 1 | `eq_cagg` | 5.1 | $\mathbb 1^{\rm log}=0$ | $t$ |
| 2 | `eq_cagg_log` | 5.1 | $\mathbb 1^{\rm log}=1$ | $t$ |
| 3 | `eq_welfare` | 5.2 | always | scalar |
| 4 | `eq_production` | 6.1 | always | $t$ |
| 5 | `eq_passthrough` | 6.1 | always | $t$ |
| 6 | `eq_wage` | 6.1 | always | $t$ |
| 7 | `eq_return_capital` | 6.1 | always | $t$ |
| 8 | `eq_hours` | 6.2 | $\mathbb 1^{\rm lab}=1$ | $t,d$ |
| 9 | `eq_x` | 6.2 | $\mathbb 1^{\rm lab}=1$ | $t,d$ |
| 10 | `eq_x_off` | 6.2 | $\mathbb 1^{\rm lab}=0$ | $t,d$ |
| 11 | `eq_decile_income` | 6.3 | always | $t,d$ |
| 12 | `eq_consumption` | 6.3 | always | $t,d$ |
| 13 | `eq_capital_dec` | 6.4 | $t<\bar T$ | $t,d$ |
| 14 | `eq_k_pool` | 6.4 | always | $t$ |
| 15 | `eq_s_pool` | 6.4 | always | $t$ |
| 16 | `eq_s_split` | 6.4 | $\mathbb 1^{\rm plan}=1$ | $t,d$ |
| 17 | `eq_invest_cap` | 6.4 | $\mathbb 1^{\rm plan}=1$ | $t$ |
| 18 | `eq_k_floor` | 6.4 | $\mathbb 1^{\rm plan}=1$ | $t$ |
| 19 | `eq_terminal` | 6.4 | $\mathbb 1^{\rm plan}=1$ | scalar |
| 20 | `eq_euler` | 6.4 | $\mathbb 1^{\rm eul}=1$, $t\le\bar T-\bar n_E$, $d\notin\mathcal R$ | $t,d$ |
| 21 | `eq_s_pin` | 6.4 | $\mathbb 1^{\rm eul}=1$, $t>\bar T-\bar n_E$, $d\notin\mathcal R$ | $t,d$ |
| 22 | `eq_s_htm` | 6.4 | $\mathbb 1^{\rm eul}=1$, $d\in\mathcal R$ | $t,d$ |
| 23 | `eq_tax_revenue` | 6.5 | always | $t$ |
| 24 | `eq_tax_paid` | 6.5 | always | $t,d$ |
| 25 | `eq_tau_const` | 6.5 | $\mathbb 1^{\rm kfree}=1$, $t>1$ | $t$ |
| 26 | `eq_tau_l_const` | 6.5 | $\mathbb 1^{\rm lfree}=1$, $(t>1$ or $d\ne d_1)$ | $t,d$ |
| 27 | `eq_gov_balance` | 6.5 | always | $t$ |
| 28 | `eq_total_income` | 6.5 | always | $t$ |
| 29 | `eq_res_emissions` | 6.6 | always | $t$ |
| 30 | `eq_total_emissions` | 6.6 | always | $t$ |
| 31 | `eq_carbon_budget` | 6.6 | always | scalar |
| 32 | `eq_cap_and_trade` | 6.6 | always | $t$ |
| 33 | `eq_emi_cost` | 6.7 | always | $t$ |
| 34 | `eq_cdr_cost` | 6.7 | always | $t$ |
| 35 | `eq_emi_marg_cost` | 6.7 | always | $t$ |
| 36 | `eq_cdr_marg_cost` | 6.7 | always | $t$ |
| 37 | `eq_price_emi` | 6.7 | always | $t$ |
| 38 | `eq_price_cdr` | 6.7 | always | $t$ |

All 38 declared equations are listed (l. 388–426) and all are defined.

---

## 7. Open questions and unclear points

Items marked "(?)" in the tables, and observations that may matter for the thesis:

1. **Calendar year.** `year(t)=t0+t.val` gives 2026…2125, and the author's own comment reads "year 2026-2125 ???". The first period is therefore 2026, not 2025. Only $y_t-t_0=t$ enters the model (discount factor).
2. **Discount timing.** Welfare uses $(1+\rho)^{-t}$ (the first period is already discounted by one year), whereas the Euler equation uses $\ln(1+\rho_{hh})$ between $t$ and $t+1$. Equal rates ($\rho_{hh}=\rho$) make them consistent. $\eta_T=1.45$ is hard-coded; `iota` has the same default but is a separate parameter.
3. **Aggregate vs. per-capita.** The Euler equation and welfare use decile totals $X_{t,d}$ (not per capita), while population grows at $n=0.005$. A per-capita Euler equation would differ from the one used here by the population growth rate (?). The author's comment says the totals are used on purpose ("as in eq_welfare"); whether this is the intended modelling choice for the thesis should be confirmed.
4. **Unit of $b_{\rm cdr}$ (?).** Labelled "$/tCO2", but $MC=a+bE^2$ with $E$ in GtCO₂ means $b$ has unit $/tCO₂ per Gt² (at $E=10$ Gt, $MC=10{,}100$ $/t$). Unit of $\sigma_t$: tCO₂/$ ≡ GtCO₂/bln$, consistent with GDP in bln$ ($10^5\cdot4\cdot10^{-4}=40$ Gt in period 1).
5. **Unit of $\mathrm{GDP}_t$.** $\mathrm{GDP}_t=Y^{\rm P}_t-\Gamma^E_t-\Gamma^R_t-\bar g_t$ is *net* of abatement and CDR costs ("total income"), not gross output. Emissions are proportional to this net GDP (`eq_res_emissions`).
6. **$G_t$ is purely accounting.** $G_t$ appears in no income equation (households already receive all flows through the shares $\gamma$, $\omega$). It only carries the bound $G_t\ge0$ (`gfloor=1`), which acts as a constraint "tax + carbon revenue ≥ CDR payments + non-cash spending". Individual deciles may still receive negative transfers if shares differ.
7. **Hard-coded / inactive features.** $\tau^{L,0}_d=0$, $\bar g_t=0$, $\bar E_t=10^5$ (cap never binds), $\varepsilon_f$ values, $\sigma_t$ constant. $\varepsilon_{\rm gov}$ is only used to define $\gamma^0$. $\omega_{t,d,f}$ is time-independent in practice ($y^0_{t,d}$ does not depend on $t$). `eq_cap_and_trade` is inactive in effect.
8. **Undocumented switch.** `--neutral_cdr` (`$if set`, l. 205) is not described in the header comment.
9. **Option dependencies.** `capskew` only for $N=3$; `htm_kappa_d1/2/3` only for the first three deciles; `ndec` only 1 or 3; $\gamma^\tau$ unused when `taxrec=neutral`; `--htm_n` requires Euler mode.
10. **Terminal conditions.** There is no equation for $K_{\bar T+1}$. Planner mode uses `eq_k_floor`/`eq_terminal`; Euler mode uses `eq_s_pin` over the last $\bar n_E$ periods. In Euler mode no lower bound on $K_t/Y^{\rm P}_t$ exists.
11. **Role of $c^s$.** Pure scaling: in both `eq_cagg` and `eq_cagg_log` the factor $c^s$ cancels algebraically (the power mean is homogeneous of degree 1 in $X$), so $\bar C_t$ does not depend on $c^s$; it only improves the numerics.
12. **Constant "−1" in welfare** does not affect optimal decisions (discounted constant).
13. **Bounds as solver safeguards.** $Y^{\rm P}_t\ge1$, $r_t\ge0$, $\pi_t\ge10^{-3}$, $H\in[10^{-3},3]$ are numerical protections, not economic assumptions. $\tau^L\le0.95$ is also a safeguard (net wage positive).
14. **Free labour tax without labour supply.** If $\varphi=0$ the labour tax is a lump-sum tax and a free rate runs to its upper bound 0.95 (author's comment l. 377).
15. **No variable/equation for $K_{\bar T+1}$ and no $t=0$ period.** Initial capital $K_1=K_0$ is the capital at the *start* of period 1 (period 1 = the first model year).
16. **Scale of the effort-cost term (?).** In `eq_x` the factor $(1-\tau^{L,0}_d)(1-\alpha)Y^{\rm P}_t\lambda_d/\bar H_t$ uses $Y^{\rm P}_t$ (gross output, which varies with $K_t$ and $\bar H_t$), not $\pi_tY^{\rm P}_t$. The author's comment gives the definition $\psi=(1-\tau^{L,0})\cdot$ (pre-tax wage bill of decile $d$ at one hour) with "WAGE/PASSTHROUGH · L = (1−α)·Y_PROD/Hbar", so it is intentional; the dependence of $\psi$ on endogenous $Y^{\rm P}_t$ and $\bar H_t$ is a modelling choice to be aware of (?).
17. **Reference model.** Several comments refer to a "reference model" (hand-to-mouth deciles, hours formula, `ktax_path = const`) that is not part of this repository; assumed to be RICE50x-gov (?).
