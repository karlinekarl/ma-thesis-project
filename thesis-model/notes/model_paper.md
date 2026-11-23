# Model Description

*Compact, paper-style statement of the model: definitions, equations, constraints and calibration. Equation numbers refer to this document. Money is measured in billion US dollars (bln\$), emissions in GtCO$_2$, time in years.*

---

## 1. Notation and timing

Time is discrete, $t\in\mathcal T=\{1,\dots,\bar T\}$ with $\bar T=100$ (period $t$ corresponds to the calendar year $t_0+t$, $t_0=2025$). The population is divided into $N=3$ household groups $d\in\mathcal D=\{1,\dots,N\}$ (terciles with income shares $5\,\%$, $35\,\%$, $60\,\%$), indexed by $d$ or $d'$. Flows that are distributed across groups are indexed by $f\in\{\mathrm{emi},\mathrm{cdr},\mathrm{gov}\}$. $\mathcal R\subseteq\mathcal D$ is the (possibly empty) set of rule-of-thumb groups, formed by the poorest groups. Labour (population) is exogenous:

$$L_t=(1+n)^{t-1}.\tag{1}$$

Throughout, "$\forall t$" means $\forall t\in\mathcal T$ and "$\forall d$" means $\forall d\in\mathcal D$. Two auxiliary expressions are used:

$$\mathrm{CC}_t\equiv p^E_tE^{\rm res}_t+\Gamma^E_t\quad\text{(carbon cost of firms)},\qquad \bar H_t\equiv\sum_{d}\lambda_dH_{t,d}\quad\text{(labour in efficiency units per unit of }L_t).$$

---

## 2. Preferences and welfare

Consumption of the groups is aggregated within each period by a power mean with inequality aversion $\iota$,

$$\bar C_t=\Big(\tfrac1N\sum_{d}X_{t,d}^{\,1-\iota}\Big)^{\frac{1}{1-\iota}}\quad(\iota\neq1),\qquad
\bar C_t=\exp\!\Big(\tfrac1N\sum_{d}\ln X_{t,d}\Big)\quad(\iota=1),\qquad\forall t,\tag{2}$$

where $X_{t,d}$ is the consumption composite defined in (10). Social welfare is the discounted sum of a CRRA utility of the aggregate, with curvature $\eta_T$ over time and pure time preference $\rho$:

$$\mathcal W=\sum_{t\in\mathcal T}\frac{1}{(1+\rho)^{t}}\left(\frac{\bar C_t^{\,1-\eta_T}}{1-\eta_T}-1\right).\tag{3}$$

The social planner solves

$$\max\ \mathcal W\quad\text{subject to (5)–(35), with the calibrated parameters (1), (36)–(41).}\tag{4}$$

---

## 3. Production and factor prices

Gross output is Cobb–Douglas in capital and labour in efficiency units:

$$Y^{\rm P}_t=A\,K_t^{\alpha}\big(L_t\bar H_t\big)^{1-\alpha}\qquad\forall t.\tag{5}$$

Firms pay the carbon cost out of output first; the remaining share $\pi_t$ is distributed to the factors:

$$\pi_t=1-\frac{\mathrm{CC}_t}{Y^{\rm P}_t}\qquad\forall t.\tag{6}$$

The wage and the rental rate of capital equal the marginal products times $\pi_t$:

$$W_t=\frac{(1-\alpha)\,\pi_t\,Y^{\rm P}_t}{L_t\bar H_t}\qquad\forall t,\tag{7}$$

$$r_t=\frac{\alpha\,\pi_t\,Y^{\rm P}_t}{K_t}\qquad\forall t.\tag{8}$$

Hence $W_tL_t\bar H_t+r_tK_t=\pi_tY^{\rm P}_t=Y^{\rm P}_t-\mathrm{CC}_t$ (zero profit).

---

## 4. Labour supply and the consumption composite

With endogenous labour supply (Frisch elasticity $\varphi>0$, no income effect), hours respond to the net wage relative to a baseline tax schedule $\tau^{L,0}_d$:

$$H_{t,d}=\left(\frac{\pi_t\,(1-\tau^L_{t,d})}{1-\tau^{L,0}_d}\right)^{\varphi}\qquad\forall t,d.\tag{9}$$

Preferences are of the Greenwood–Hercowitz–Huffman type: the composite $X_{t,d}$ equals consumption minus the change in the effort cost relative to baseline hours ($H=1$),

$$X_{t,d}=C_{t,d}-(1-\tau^{L,0}_d)\,(1-\alpha)\,Y^{\rm P}_t\,\frac{\lambda_d}{\bar H_t}\;\frac{H_{t,d}^{\,1+1/\varphi}-1}{1+1/\varphi}\qquad\forall t,d.\tag{10}$$

If labour supply is exogenous ($\varphi=0$), then $H_{t,d}=1$ for all $t,d$ (so $\bar H_t=1$) and $X_{t,d}=C_{t,d}$.

---

## 5. Climate policy

**Emissions.** Residual and net emissions are

$$E^{\rm res}_t=\sigma_t\,\mathrm{GDP}_t\,(1-\mu_t),\qquad E_t=E^{\rm res}_t-E^{\rm cdr}_t\qquad\forall t,\tag{11}$$

where $\mu_t$ is the abatement rate and $E^{\rm cdr}_t$ the amount of carbon dioxide removal (CDR). Emissions are limited by the cumulative carbon budget $B$ and by a per-period cap $\bar E_t$:

$$\sum_{t\in\mathcal T}E_t\le B,\tag{12}$$

$$E_t\le\bar E_t\qquad\forall t.\tag{13}$$

**Costs.** Marginal costs of abatement and of CDR, and the corresponding total costs (their integrals), are

$$m^E_t=b_{\rm emi}\,\mu_t^{2},\qquad m^R_t=a_{\rm cdr}+b_{\rm cdr}\,(E^{\rm cdr}_t)^2\qquad\forall t,\tag{14}$$

$$\Gamma^E_t=\sigma_t\,\mathrm{GDP}_t\,\frac{b_{\rm emi}\,\mu_t^{3}}{3},\qquad \Gamma^R_t=a_{\rm cdr}E^{\rm cdr}_t+\frac{b_{\rm cdr}\,(E^{\rm cdr}_t)^3}{3}\qquad\forall t.\tag{15}$$

**Prices.** The carbon price on residual emissions and the price paid for CDR equal the respective marginal costs:

$$p^E_t=m^E_t,\qquad p^R_t=m^R_t\qquad\forall t.\tag{16}$$

---

## 6. Government

Tax revenue from the capital tax (levied on the return net of depreciation) and the labour tax, and the tax paid by each group, are

$$\mathrm{TR}_t=\tau^K_t\,(r_t-\delta)\,K_t+\sum_{d}\tau^L_{t,d}\,W_tL_t\lambda_dH_{t,d}\qquad\forall t,\tag{17}$$

$$\Theta_{t,d}=\tau^K_t\,(r_t-\delta)\,K_{t,d}+\tau^L_{t,d}\,W_tL_t\lambda_dH_{t,d}\qquad\forall t,d.\tag{18}$$

The government's cash balance, available for transfers, is tax revenue plus carbon revenue, minus payments to CDR providers and non-cash spending $\bar g_t$:

$$G_t=\mathrm{TR}_t+p^E_tE^{\rm res}_t-p^R_tE^{\rm cdr}_t-\bar g_t\qquad\forall t.\tag{19}$$

**Tax rates.** The tax rates are either fixed, $\tau^K_t=\tau^{K,0}$ and $\tau^L_{t,d}=\tau^{L,\rm fix}$, or chosen by the government. In the latter case one constant rate applies:

$$\tau^K_t=\tau^K_1\quad\forall t>1,\qquad\qquad \tau^L_{t,d}=\tau^L_{1,1}\quad\forall (t,d)\neq(1,1).\tag{20}$$

---

## 7. Household income and consumption

Income of group $d$ consists of wage income after labour tax, capital income after capital tax, a correction for the incidence of the carbon cost, its share of CDR profits, tax revenue, carbon revenue, and the existing transfers net of CDR payments and non-cash spending:

$$\begin{aligned}
Y_{t,d}={}&(1-\tau^L_{t,d})\,W_tL_t\lambda_dH_{t,d}
+\big[(1-\tau^K_t)\,r_t+\tau^K_t\,\delta\big]K_{t,d}\\
&-\mathrm{CC}_t\,\big(\omega_{t,d,\mathrm{emi}}-\theta_d\big)
+\big(p^R_tE^{\rm cdr}_t-\Gamma^R_t\big)\,\omega_{t,d,\mathrm{cdr}}\\
&+\mathrm{TR}_t\,\gamma^\tau_d
+\big(-p^R_tE^{\rm cdr}_t-\bar g_t\big)\,\gamma^0_d
+p^E_tE^{\rm res}_t\,\gamma^C_d\qquad\forall t,d.
\end{aligned}\tag{21}$$

Under the "neutral" tax-recycling variant the term $\mathrm{TR}_t\gamma^\tau_d$ is replaced by $\Theta_{t,d}$, i.e. every group receives back exactly the tax it paid. Consumption and total income are

$$C_{t,d}=Y_{t,d}-S_{t,d}\qquad\forall t,d,\tag{22}$$

$$\mathrm{GDP}_t=\sum_{d}Y_{t,d}\qquad\forall t.\tag{23}$$

(Summing (21) over groups, $\mathrm{GDP}_t=Y^{\rm P}_t-\Gamma^E_t-\Gamma^R_t-\bar g_t$.)

---

## 8. Capital accumulation and savings

Group capital evolves according to

$$K_{t+1,d}=(1-\delta)K_{t,d}+S_{t,d}\qquad\forall t<\bar T,\ d,\tag{24}$$

and aggregates are sums over groups:

$$K_t=\sum_{d}K_{t,d},\qquad S_t=\sum_{d}S_{t,d}\qquad\forall t.\tag{25}$$

Savings are determined in one of two ways.

### 8.1 Decentralised savings (baseline)

Each group $d\notin\mathcal R$ chooses its savings by the Euler equation for the composite $X$, given prices, taxes and transfers. Saving one unit in $t$ yields the gross after-tax return $R_{t+1}=1-\delta+(1-\tau^K_{t+1})r_{t+1}+\tau^K_{t+1}\delta$ in $t+1$:

$$\ln X_{t+1,d}-\ln X_{t,d}=\frac{\ln R_{t+1}-\ln(1+\rho_{hh})}{\eta_T}\qquad\forall t\le\bar T-\bar n_E,\ d\notin\mathcal R,\tag{26}$$

with $\rho_{hh}=\rho$. In the last $\bar n_E=25$ periods, savings are set such that capital grows with the population:

$$S_{t,d}=(\delta+n)\,K_{t,d}\qquad\forall t>\bar T-\bar n_E,\ d\notin\mathcal R.\tag{27}$$

Rule-of-thumb groups $d\in\mathcal R$ save a fixed share of income in every period:

$$S_{t,d}=s^{\rm htm}_d\,Y_{t,d}\qquad\forall t,\ d\in\mathcal R.\tag{28}$$

### 8.2 Planner-chosen savings (control case)

A planner chooses total savings $S_t$; each group contributes according to its capital share, savings may not exceed income, and capital must not fall below a minimum capital–output ratio $\underline\kappa$, also after the last period:

$$S_{t,d}=\chi_d\,S_t\qquad\forall t,d,\tag{29}$$

$$S_t\le\mathrm{GDP}_t\qquad\forall t,\tag{30}$$

$$K_t\ge\underline\kappa\,Y^{\rm P}_t\qquad\forall t,\tag{31}$$

$$(1-\delta)K_{\bar T}+S_{\bar T}\ge\underline\kappa\,Y^{\rm P}_{\bar T}.\tag{32}$$

Equations (26)–(28) apply only under decentralised savings; (29)–(32) only under planner savings.

---

## 9. Initial conditions and bounds

Initial capital is given, in total and by group:

$$K_1=K_0,\qquad K_{1,d}=\chi_dK_0\quad\forall d.\tag{33}$$

Variables are restricted as follows (all $t\in\mathcal T$, $d\in\mathcal D$):

$$\begin{aligned}
&\mu_t\in[0,1],\qquad E^{\rm cdr}_t\in[0,\,10\ \text{Gt}],\qquad E^{\rm res}_t\ge0,\\
&S_{t,d}\ge0,\quad K_{t,d}\ge0,\quad S_t\ge0,\quad G_t\ge0,\\
&\tau^K_t\in[0,1]\ \text{and}\ \tau^L_{t,d}\in[0,0.95]\quad\text{(if chosen by the government)},\\
&H_{t,d}\in[10^{-3},\,3]\quad\text{(if labour supply is endogenous)}.
\end{aligned}\tag{34}$$

The sign restrictions $S_{t,d},K_{t,d}\ge0$ rule out borrowing. In the carbon-free benchmark, $\mu_t=E^{\rm cdr}_t=0$. The following bounds only serve to keep the functions in (2), (3), (6), (9) and (26) well defined and do not bind at the solution:

$$C_{t,d},\,X_{t,d},\,K_t,\,\bar C_t\ge10^{-6},\qquad Y^{\rm P}_t\ge1,\qquad r_t\ge0,\qquad\pi_t\ge10^{-3}\ \text{(if }\varphi>0).\tag{35}$$

---

## 10. Calibration

### 10.1 Distributional parameters

Baseline income of group $d$ is $y^0_d=\theta_d\cdot10^{5}$ bln\$ (total 100 trillion \$), with income shares $\theta=(0.05,\,0.35,\,0.60)$. Capital ownership equals the income share, $\chi_d=\theta_d$, except where a share $s\in[0,1]$ of the poorest group's capital is moved to the richest group:

$$\chi_{N}=\theta_{N}+s\,\theta_1,\qquad\chi_1=(1-s)\,\theta_1,\qquad\chi_d=\theta_d\ \ (1<d<N),\qquad\sum_d\chi_d=1.\tag{36}$$

Labour shares follow from the requirement that wage and capital income of group $d$ add up to its income share, $\alpha\chi_d+(1-\alpha)\lambda_d=\theta_d$:

$$\lambda_d=\frac{\theta_d-\alpha\chi_d}{1-\alpha}\ \ge0,\qquad\sum_d\lambda_d=1.\tag{37}$$

The incidence of abatement costs and of CDR profits, and the existing transfer shares, are

$$\omega_{t,d,f}=\frac{(y^0_d)^{\varepsilon_f}}{\sum_{d'}(y^0_{d'})^{\varepsilon_f}},\qquad
\gamma^0_d=\omega_{\cdot,d,\mathrm{gov}}=\theta_d,\tag{38}$$

with distribution elasticities $\varepsilon_{\rm emi}=0.8$ (regressive), $\varepsilon_{\rm cdr}=2$ and $\varepsilon_{\rm gov}=1$. The shares of carbon revenue and tax revenue are

$$\gamma^C_d=\begin{cases}\gamma^0_d&\text{(existing transfer shares)}\\ 1/N&\text{(equal)}\\ \theta_d&\text{(proportional to income)}\end{cases}\qquad
\gamma^\tau_d=\begin{cases}\gamma^0_d&\text{(existing)}\\ 1/N&\text{(equal)}\end{cases}\tag{39}$$

with the first case as baseline for both.

### 10.2 Production

Initial capital follows from the initial capital–output ratio $\kappa_Y$, and productivity is chosen so that initial output equals baseline income:

$$K_0=\kappa_Y\sum_{d}y^0_d,\qquad A=\frac{\sum_dy^0_d}{K_0^{\alpha}\,L_1^{\,1-\alpha}}.\tag{40}$$

### 10.3 Rule-of-thumb saving rate

The saving rate of a rule-of-thumb group is a fraction $\kappa^{\rm htm}$ of the balanced-growth saving rate $(\delta+n)K_0/\sum_dy^0_d$:

$$s^{\rm htm}_d=\kappa^{\rm htm}\,(\delta+n)\,\kappa_Y,\qquad\kappa^{\rm htm}=0.4.\tag{41}$$

### 10.4 Parameter values

| Parameter | Symbol | Value | Unit |
|---|---|---|---|
| Number of periods | $\bar T$ | 100 | years |
| Number of household groups | $N$ | 3 | — |
| Initial year | $t_0$ | 2025 | year |
| Capital share | $\alpha$ | 0.30 | — |
| Depreciation rate | $\delta$ | 0.08 | 1/yr |
| Initial capital–output ratio | $\kappa_Y$ | 2.8 | yr |
| Minimum capital–output ratio (planner) | $\underline\kappa$ | 2.75 | yr |
| Population growth rate | $n$ | 0.005 | 1/yr |
| Pure rate of time preference | $\rho=\rho_{hh}$ | 0.015 | 1/yr |
| Curvature of welfare across time | $\eta_T$ | 1.45 | — |
| Inequality aversion within a period | $\iota$ | 1.45 | — |
| Carbon intensity of GDP | $\sigma_t$ | $4\cdot10^{-4}$ | tCO$_2$/\$ |
| Carbon budget | $B$ | 1000 | GtCO$_2$ |
| Per-period emission cap | $\bar E_t$ | $10^{5}$ | GtCO$_2$ |
| Marginal abatement cost at $\mu=1$ | $b_{\rm emi}$ | 500 | \$/tCO$_2$ |
| Fixed part of CDR marginal cost | $a_{\rm cdr}$ | 100 | \$/tCO$_2$ |
| Slope of CDR marginal cost | $b_{\rm cdr}$ | 100 | \$/tCO$_2$ per Gt$^2$ |
| Capital tax rate (if fixed) | $\tau^{K,0}$ | 0 | — |
| Labour tax rate (if fixed) | $\tau^{L,\rm fix}$ | 0 | — |
| Baseline labour tax schedule | $\tau^{L,0}_d$ | 0 | — |
| Labour supply elasticity | $\varphi$ | 0 (exogenous hours) | — |
| Non-cash government spending | $\bar g_t$ | 0 | bln\$ |
| Final periods with pinned savings | $\bar n_E$ | 25 | periods |
| Rule-of-thumb groups | $\lvert\mathcal R\rvert$ | 0 | — |
| Rule-of-thumb saving rate | $\kappa^{\rm htm}$ | 0.4 | — |
| Distribution elasticities | $\varepsilon_{\rm emi},\varepsilon_{\rm cdr},\varepsilon_{\rm gov}$ | 0.8, 2, 1 | — |

### 10.5 Notes

* $\varphi$ takes values in $\{0\}\cup[0.1,\infty)$.
* The aggregation (2) is written without a rescaling constant; a constant rescaling of $X$ used for numerical conditioning cancels out of $\bar C_t$.
* The term $-1$ in (3) is a constant and does not affect optimal decisions.
