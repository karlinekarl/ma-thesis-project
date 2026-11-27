# Summary of all runs (state: 2026-11-25, budget of 800 Gt)

All numbers come from the saved results in `thesis-model/results_run_matrix/` (run log: `run_log.md`). Infeasible runs show "–" because their returned values are not valid. "Max price" is the highest carbon price in the run, in US$/tCO2.

**Common setup for all runs:** Euler savings, 200-year horizon, labour supply elasticity 0.5, tax and carbon revenue paid back equally per person, spending as a share of a fixed GDP path, and a model solved locally. "Climate policy" is a carbon budget of **800 GtCO2 over the 200 years**, which is 20 years of current emissions (20 × 40 Gt in the first period, as suggested by the supervisor). That is about 94% below the business-as-usual (BAU) emissions of 13,692 Gt. "No policy" has no budget, but the carbon tax stays available. Welfare values are only comparable between runs with the same inequality aversion (iota). The figures show the first 100 years (only the labour tax versus carbon price figure shows all 200).

**Earlier budgets:** the first policy runs used a 50% cut (6,846 Gt, did not bind) and then an 80% cut (2,738 Gt, binding but loose). Their results are kept in `results_run_matrix/old_results/*/budget_cut50` and `budget_cut80` and are summarised at the end of this file. They are not part of the comparisons below.

## Changes compared with the original plan (meeting 2026-11-19)

- **Spending levels 10% and 25% of GDP instead of 10% and 50%.** With both taxes free, 30% and 40% have no solution at either iota. With the labour tax alone, 25% is feasible and 27.5% is not (30% and 50% neither). Spending is a share of a fixed GDP path, so it does not react to the policy.
- **Labour tax as the only lever for the 2×2 grid.** The capital tax alone cannot fund even 10% spending (its base is only about 7–8% of GDP), so the capital block was dropped after K01.
- **Carbon budget.** First a 50% cut of the business-as-usual emissions (did not bind), then an 80% cut (binds, but conservative according to the supervisor), now 800 Gt, which is 20 years of current emissions as he suggested.
- **Yearly labour tax added (T runs),** following his point that the carbon tax depletes over time.
- **Other settings:** labour supply elasticity 0.5, tax and carbon revenue paid back equally per person, one constant tax rate over time in the L runs (as in the model) and one rate per year in the T runs.

## Overview by block

| Block | Runs | Question | Status |
|---|---|---|---|
| A: R, no policy, both taxes free | R01–R04, R06–R09 (R05, R10 skipped) | Does the model use a carbon tax just to raise revenue? | 4 feasible, 4 infeasible |
| B: Feasibility search (extra) | L02_g20, L02_g25, L02_g27.5 (plus archived failed 30% and 50%) | How much spending can the labour tax alone finance? | limit between 25% and 27.5% |
| C: K, capital tax lever | K01 (K02–K12 dropped) | Same grid with the capital tax | infeasible, block dropped |
| D: L, no policy, labour lever | L01–L04 | Baseline for the 2×2 grid | all feasible |
| E: L, 800 Gt, no CDR | L05–L08 | Where does carbon revenue go? | all feasible, budget binds |
| F: L, 800 Gt, CDR on | L09–L12 | What does CDR change? | all feasible, budget binds |

The yearly labour tax (T runs, same grid as L) is summarised in `summary_T_runs.md`.

## Block A: R runs (no climate policy, capital and labour tax both free, CDR off)

At 10% and 20% spending the government finances its spending with both taxes, and the carbon tax matters only when it cares about inequality (iota 2). At iota 0 the carbon price stays at about 0. At iota 2 the government raises much more than it needs and pays the rest out as lump-sum transfers, so the tax rates hardly react to the spending level. From 30% upward no solution was found at either iota.

| ID | Spending / iota | Result | What we see | Surprising / open |
|---|---|---|---|---|
| R01 | 10% / 0 | optimal. Capital 8.5%, labour 14.4% | Carbon price about 0, carbon revenue 4 bln$ | Same welfare as L01 (−64.6605), so the capital tax adds nothing when labour is available |
| R02 | 20% / 0 | optimal. Capital 22.9%, labour 32.4% | Carbon price about 0, transfers close to 0 | Both taxes needed, no carbon tax at all |
| R03 | 30% / 0 | infeasible | Returned point has taxes at 56% / 65%, price at 500 (not valid) | Is the limit real or a solver failure? Not tested |
| R04 | 40% / 0 | infeasible | Capital tax 99%, price 500 (not valid) | Clearly beyond the limit |
| R06 | 10% / 2 | optimal. Capital 33.2%, labour 50.0% | Price 36 in year 1, about 0 from 2028. Transfers 16–18% of GDP | The year-1 spike may be a start-of-horizon effect, not checked |
| R07 | 20% / 2 | optimal. Capital 34.1%, labour 45.7% | Price 49 falling to about 8 by year 50, still about 5 at year 100. Carbon revenue 23,454 bln$. Transfers 5–7% | The carbon tax is a lasting revenue source only with iota 2 |
| R08 | 30% / 2 | infeasible | Same failure as R03 | – |
| R09 | 40% / 2 | infeasible | Same failure as R04 | – |

Not run: R05 and R10 (50% spending), skipped as expected failures.

## Block B: feasibility search with the labour tax alone (extra runs, iota 0, no policy)

20% and 25% spending are feasible, 27.5% is not, and 30% and 50% failed earlier. The limit therefore lies between 25% and 27.5%. The labour tax rises steeply near the limit (34% at 20%, 50.5% at 25%), and the carbon tax starts to be used as a revenue source.

| ID | Spending | Result | What we see | Surprising / open |
|---|---|---|---|---|
| L02_g20 | 20% | optimal. Labour 34.4% | Carbon price 0 until about 2048, then up to about 9 | Welfare −64.7913, almost the same as R02 (−64.7907) |
| L02_g25 | 25% | optimal. Labour 50.5% | Price about 80 throughout, carbon revenue 114,573 bln$ | The carbon tax is used right from the start. Cumulative emissions only 3,749 Gt, 73% below BAU, without any policy |
| L02_g27.5 | 27.5% | infeasible | Returned point has labour tax 0%, price 500 (not valid) | The limit may be only slightly above 25%, but "infeasible" only means the solver failed |
| (archived) | 30% and 50% | infeasible | Saved in `L02_gov30_infeasible` and `L02_gov50_infeasible` | – |

The supervisor's high-spending level of 50% is far beyond what the model can finance. The cause is the model's tax bases and abatement cost. By a hand estimate, carbon revenue is at most about 3% of GDP. The `b_emi` test was proposed but declined, so this is untested.

## Block C: K runs (capital tax as the only lever)

| ID | Spending / iota | Result | What we see | Surprising / open |
|---|---|---|---|---|
| K01 | 10% / 0 | infeasible | Capital tax 98%, price 500, transfers 0 (not valid) | Confirms that the capital tax base is only about 7–8% of GDP. K02–K12 were dropped |

## Block D: L01–L04 (no policy, labour lever, CDR off)

Without climate policy the labour tax alone finances the spending. At iota 0 it covers the need and the carbon tax is used only near the feasibility limit. At iota 2 the government taxes heavily at both spending levels, and uses the carbon tax only briefly.

| ID | Spending / iota | Labour tax | Max price | Cum. emissions (200 y) | What we see | Surprising / open |
|---|---|---|---|---|---|---|
| L01 | 10% / 0 | 15.2% | 1 | 11,407 | Tax exactly covers spending, transfers 0 | Almost the same welfare as R01 |
| L02 | 25% / 0 | 50.5% | 81 | 3,749 | Carbon tax used throughout | Strong abatement without any climate policy |
| L03 | 10% / 2 | 52.6% | 10 | 7,826 | Transfers 16–18% of GDP, carbon price about 0 from 2040 | Tax far above what spending needs, by design of iota 2 |
| L04 | 25% / 2 | 49.0% | 5 | 6,058 | Transfers about 0 after 2050 | Lower tax than at 10% spending, because spending uses up the revenue that would be redistributed |

## Block E: L05–L08 (800 Gt budget, labour lever, constant rate, CDR off)

The budget binds exactly in all four runs (cumulative net emissions equal 800 Gt). It is a strict policy: residual emissions start at 10–18 Gt in year 1 (no policy: 13–34 Gt) and carbon prices reach 460–500 US$/tCO2. The constant labour tax is **higher than without policy in all four grid points** (+0.4 to +7.2 percentage points). Carbon revenue (about 1–2% of GDP) does not make up for the cost of abatement, so the carbon tax does not replace the labour tax.

| ID | Spending / iota | Labour tax (change vs no policy) | Max price | What we see | Surprising / open |
|---|---|---|---|---|---|
| L05 | 10% / 0 | 17.2% (+2.0 pp vs L01) | 500 | Emissions 18 Gt in year 1, zero from 2096 (price at its ceiling of 500). Carbon revenue about 2% of GDP, then 0. Transfers 2.7% of GDP, then 0 | Transfers are positive early because the constant tax is set for the later years (see T05) |
| L06 | 25% / 0 | 54.7% (+4.2 pp vs L02) | 459 | Emissions 10.5 Gt in year 1, about 1 Gt by 2072. Transfers 0 from 2072 | Price jumps from about 330 to 460 around 2072 and emissions rise again afterwards (1 to 2.6 Gt). Probably the transfer floor binding, not checked |
| L07 | 10% / 2 | 53.0% (+0.4 pp vs L03) | 500 | Emissions zero from 2112. Transfers 19% falling to 13% of GDP | Revenue goes to lump-sum transfers, not to a tax cut, but transfers fall to 13% of GDP by year 100 (16% without policy) |
| L08 | 25% / 2 | 56.2% (+7.2 pp vs L04) | 465 | Transfers 4.8% falling to 0 by 2107 | Largest tax increase of the grid |

Welfare is lower than without policy in all four runs by 0.028–0.042 (L05 −64.6900 against L01 −64.6605, L06 −64.9572 against L02 −64.9156, L07 −64.8646 against L03 −64.8371, L08 −65.0150 against L04 −64.9800).

## Block F: L09–L12 (800 Gt budget, labour lever, constant rate, CDR on)

CDR now matters: it removes 225–536 Gt over 200 years and starts early (2026–2035), since the CDR price (100 US$/tCO2) is reached soon. It lowers the maximum carbon price at 25% spending and with iota 2 by 15–25%, and raises welfare by 0.0034–0.0070. It does not lower the labour tax. At 10% spending and iota 0 it raises it (the government pays for the removal).

| ID | Spending / iota | Labour tax (vs no CDR) | Max price (vs no CDR) | CDR total / first year | Welfare gain vs no CDR | Surprising / open |
|---|---|---|---|---|---|---|
| L09 | 10% / 0 | 18.4% (17.2%) | 500 (500) | 343 Gt / 2035 | +0.0034 | CDR raises the tax by 1.2 pp |
| L10 | 25% / 0 | 54.3% (54.7%) | 374 (459) | 225 Gt / 2026 | +0.0043 | Kink in the price path around 2076 |
| L11 | 10% / 2 | 52.8% (53.0%) | 389 (500) | 536 Gt / 2033 | +0.0070 | Largest CDR use and largest welfare gain |
| L12 | 25% / 2 | 55.7% (56.2%) | 395 (465) | 251 Gt / 2026 | +0.0036 | CDR deployment jumps around 2088 |

Over 200 years, iota 2 uses more CDR than iota 0 at both spending levels (536 vs 343 Gt, 251 vs 225 Gt). In the first 100 years the amounts are about the same (117–131 Gt in all four runs).

## L against T in one paragraph (constant against yearly labour tax)

The most striking difference is that the carbon tax almost stops being used to raise revenue once the labour tax can change over time. At 25% spending with no climate policy, the constant-rate run L02 charged a carbon price of about 80 US$/tCO2 just to raise money, while the yearly run T02 needs only about 8 and reaches higher welfare (+0.0173). This suggests that the earlier result came from the one-fixed-rate rule, probably because a single rate must cover spending in every year at once and the model fills the gap with the carbon tax (not tested). With the 800 Gt budget the yearly tax shows the expected depletion at 10% spending and iota 0: the labour tax is lower early (12.5% against 15.2% without policy) while carbon revenue lasts, then rises to 17.2% by year 100 once emissions reach zero and the revenue is gone. The constant rate cannot do this: it ends up at 17.2% from the start and pays the early surplus out as transfers. In the other grid points the yearly tax follows the constant one closely (about 52–53% at iota 2 and 10% spending) or rises over time at 25% spending (about 5 points above no policy). Most other differences are small, and the last years of the horizon are unreliable. Details are in `summary_T_runs.md`.

## What might be surprising (across blocks)

1. **No climate target needed for a carbon tax.** The model uses the carbon tax as a revenue source in R06, R07, L02 (25%) and L03, without any budget. At iota 0 and low spending it does not. With a yearly labour tax the L02 case mostly disappears (see `summary_T_runs.md`).
2. **The strict policy raises the constant labour tax everywhere.** Carbon revenue is too small and too short-lived to lower it, and abatement and CDR costs shrink the tax base.
3. **The carbon revenue is temporary.** Where emissions reach zero (L05, L07, L09, L11, between 2096 and 2138) the price sits at its ceiling and the revenue and the transfers fall to zero.
4. **CDR over 200 years works the opposite way to the supervisor's reasoning, as read from the transcript.** He expected less CDR where revenue matters more, but iota 2 uses more CDR than iota 0 at both spending levels over 200 years. The difference is absent in the first 100 years. His remark about "abatement raising revenue" may have been general, not specific to iota, so this should be checked against the meeting notes.
5. **The policy has a visible welfare cost, CDR recovers a small part.** The policy costs 0.028–0.042 in welfare, and CDR gives back 0.0034–0.0070 (roughly 10–25% of it).
6. **The strict budget is still feasible at 25% spending,** with a labour tax of 54–56%.
7. **Steep feasibility limit.** The labour tax jumps from 34% to 50% between 20% and 25% spending (no policy).

## Open questions

| # | Question | Why it matters |
|---|---|---|
| 1 | Are the infeasible runs (R03, R04, R08, R09, L02 at 27.5%) truly infeasible, or did the solver fail? | Decides whether the 25–27.5% limit is real |
| 2 | What drives the limit: the tax base, the `b_emi` abatement cost (500), or the model design? | The `b_emi` test was declined for now |
| 3 | Is "current emissions" meant as the business-as-usual 40 Gt per year (800 Gt for 20 years), or as the roughly 34 Gt the no-policy runs emit in year 1 (about 700 Gt)? | It changes the budget by about 100 Gt |
| 4 | Are the kinks and jumps in the 25% runs (L06 around 2072, L10 around 2076, L12 around 2088) numerical artifacts or a second local optimum? | They affect the 25% figures |
| 5 | How should the end of the horizon be handled? | The last years are unreliable in the yearly-tax runs |
| 6 | Are the solutions global? | All runs are only locally optimal |
| 7 | Run the 8 skipped "CDR on, no policy" runs as a check? | Expected to equal the no-CDR runs, never verified |
| 8 | Are small welfare differences (below about 0.001, for example between T and L at 10% spending) within solver tolerance? | They should not be interpreted without a check |
| 9 | Is the yearly labour tax what the supervisor had in mind for the comparison with the carbon tax over time? | To be confirmed with him |

## Plan status

| Block | Status |
|---|---|
| R01–R04, R06–R09 | done (R03, R04, R08, R09 infeasible) |
| R05, R10 | skipped |
| L01–L04 | done (no policy) |
| L05–L12 | done with the 800 Gt budget (earlier 50% and 80% versions archived) |
| T01–T12 | done (yearly labour tax), see `summary_T_runs.md` |
| K01 | infeasible, K02–K12 dropped |
| Extra: L02_g20, L02_g25, L02_g27.5 | done (27.5% infeasible) |

## Earlier setting: 80% cut (2,738 Gt), for reference

| Spending / iota | No policy | 80% cut, no CDR | 80% cut + CDR | CDR over 200 y |
|---|---|---|---|---|
| 10% / 0 | 15.2% (L01) | 16.3% (L05) | 16.3% (L09) | 175 Gt |
| 25% / 0 | 50.5% (L02) | 49.3% (L06) | 49.3% (L10) | 96 Gt |
| 10% / 2 | 52.6% (L03) | 52.7% (L07) | 52.7% (L11) | 255 Gt |
| 25% / 2 | 49.0% (L04) | 50.3% (L08) | 50.1% (L12) | 148 Gt |

With the 80% budget the labour tax fell with policy in only one of four grid points (25%, iota 0), CDR was small and late (starting 2059–2081) and raised welfare by only 0.0002–0.0009. With the 80% budget the carbon price rose to 135–258 US$/tCO2 and there were CDR price jumps around 2090 and 2098 in L10 and L12. The stricter 800 Gt budget makes the policy bind much harder, which changes the picture: the tax rises in all four grid points and CDR matters. The 50% cut runs (L05_cut50, L06_cut50) did not bind. The data of all of these is in `results_run_matrix/old_results/`.

Figures of the 800 Gt runs and the L and T panels are in `results_run_matrix/figures/<block folder>/`. The figure of every other run is inside its run folder, the R panels are in `results_run_matrix/old_results/R_both_taxes_no_policy/panels/`. The data of each run is in `results_run_matrix/old_results/<block folder>/<try>/<ID>/`.
