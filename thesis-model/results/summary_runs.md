# Summary of all runs (state: 2026-11-24)

All numbers come from the saved results in `thesis-model/results/` (run log: `run_log.md`). Infeasible runs show "–" because their returned values are not valid. "Max price" is the highest carbon price in the run, in US$/tCO2.

**Common setup for all runs:** Euler savings, 200-year horizon, labour supply elasticity 0.5, tax and carbon revenue paid back equally per person, spending as a share of a fixed GDP path, and a model solved locally. "Climate policy" is a carbon budget of 80% below the business-as-usual (BAU) emissions of 13,692 Gt, so 2,738 Gt. "No policy" has no budget, but the carbon tax stays available. Welfare values are only comparable between runs with the same inequality aversion (iota).

## Overview by block

| Block | Runs | Question | Status |
|---|---|---|---|
| A: R, no policy, both taxes free | R01–R04, R06–R09 (R05, R10 skipped) | Does the model use a carbon tax just to raise revenue? | 4 feasible, 4 infeasible |
| B: Feasibility search (extra) | L02_g20, L02_g25, L02_g27.5 (plus archived failed 30% and 50%) | How much spending can the labour tax alone finance? | limit between 25% and 27.5% |
| C: K, capital tax lever | K01 (K02–K12 dropped) | Same grid with the capital tax | infeasible, block dropped |
| D: L, no policy, labour lever | L01–L04 | Baseline for the 2×2 grid | all feasible |
| E: L, 80% cut, no CDR | L05–L08 | Where does carbon revenue go? | all feasible, budget binds |
| F: L, 80% cut, CDR on | L09–L12 | What does CDR change? | all feasible, budget binds |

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

## Block E: L05–L08 (80% cut, labour lever, CDR off)

The budget binds exactly in all four runs (cumulative emissions equal 2,738 Gt), and carbon prices rise to about 140–260 US$/tCO2. Carbon revenue lowers the labour tax only in one of four grid points (25% spending, iota 0, by 1.2 percentage points). In the others the labour tax stays the same or rises. The effect the supervisor expected is therefore weak.

| ID | Spending / iota | Labour tax (change vs no policy) | Max price | What we see | Surprising / open |
|---|---|---|---|---|---|
| L05 | 10% / 0 | 16.3% (+1.1 pp vs L01) | 258 | Carbon revenue 0.6–1.5% of GDP, transfers positive (minimum 1,238) | Tax rises although iota is 0, and transfers stay positive without explanation |
| L06 | 25% / 0 | 49.3% (−1.2 pp vs L02) | 214 | Transfers about 0 | The only case with the expected tax cut |
| L07 | 10% / 2 | 52.7% (+0.1 pp vs L03) | 135 | Transfers 16–19% of GDP, carbon price dips to about 21 around 2040 | Expected pattern: revenue goes to lump-sum transfers, not to a tax cut |
| L08 | 25% / 2 | 50.3% (+1.3 pp vs L04) | 142 | Transfers small | Policy raises the tax |

**Archived 50% cut runs** (`L05_cut50`, `L06_cut50`): the budget of 6,846 Gt did not bind (L06 emitted 5,259 Gt), which is why the cut was raised to 80%.

## Block F: L09–L12 (80% cut, labour lever, CDR on)

CDR is used late and little: 96–255 Gt over 200 years, against a 2,738 Gt budget. It starts between 2059 and 2081, when the carbon price approaches the CDR price of 100 US$/tCO2. It does not change the labour tax, lowers the maximum carbon price by 5–16%, and raises welfare only slightly.

| ID | Spending / iota | Labour tax | Max price (vs no CDR) | CDR total / first year | Welfare gain vs no CDR | Surprising / open |
|---|---|---|---|---|---|---|
| L09 | 10% / 0 | 16.3% | 244 (258) | 175 Gt / 2081 | +0.0004 | CDR starts after the 50-year window first used |
| L10 | 25% / 0 | 49.3% | 182 (214) | 96 Gt / 2059 | +0.0003 | CDR price spike around 2090 and kink around 2100 |
| L11 | 10% / 2 | 52.7% | 116 (135) | 255 Gt / 2081 | +0.0009 | More CDR than at iota 0 |
| L12 | 25% / 2 | 50.1% | 119 (142) | 148 Gt / 2075 | +0.0002 | CDR price jumps from about 150 to about 400 around 2098, when transfers reach 0 |

Correction to an earlier chat message: the welfare gains from CDR range from 0.0002 to 0.0009 (not 0.0002 to 0.0004).

## What might be surprising (across blocks)

1. **No climate target needed for a carbon tax.** The model uses the carbon tax as a revenue source in R06, R07, L02 (25%) and L03, without any budget. At iota 0 and low spending it does not.
2. **Carbon revenue rarely lowers the labour tax.** Only L06 shows the expected tax cut. In three of the four grid points the tax stays level or rises.
3. **CDR works the opposite way to the supervisor's reasoning, as read from the transcript.** He expected less CDR where revenue matters more. Both iota 2 runs use more CDR than their iota 0 counterparts (255 vs 175 Gt, 148 vs 96 Gt). His remark about "abatement raising revenue" may have been general, not specific to iota, so this should be checked against the meeting notes.
4. **Welfare differences are tiny.** Policy and CDR change welfare by 0.001 or less, so they should not be over-interpreted without a check against solver tolerance.
5. **Steep feasibility limit.** The labour tax jumps from 34% to 50% between 20% and 25% spending.

## Open questions

| # | Question | Why it matters |
|---|---|---|
| 1 | Are the infeasible runs (R03, R04, R08, R09, L02 at 27.5%) truly infeasible, or did the solver fail? | Decides whether the 25–27.5% limit is real |
| 2 | What drives the limit: the tax base, the `b_emi` abatement cost (500), or the constant-rate design? | The `b_emi` test was declined for now |
| 3 | The tax rates are constant over time by model design. Should they be allowed to vary? | Carbon revenue grows over time and cannot lower a constant tax, which may explain L05 |
| 4 | Why do transfers stay positive in L05 although iota is 0? | Looks like unnecessary taxation |
| 5 | Are the CDR jumps in L10 and L12 (2090, 2098) numerical artifacts or a second local optimum? | They affect the CDR figures of the 25% runs |
| 6 | Is 80% the right cut? | 50% did not bind. A stricter cut (e.g. 90%) would make the policy contrast clearer |
| 7 | Are the solutions global? | All runs are only locally optimal |
| 8 | Run the 8 skipped "CDR on, no policy" runs as a check? | Expected to equal the no-CDR runs, never verified |
| 9 | Use a 50-year window for interpretation? | The supervisor said "40 or 50 years at most", but CDR only appears after 2059 |

## Plan status

| Block | Status |
|---|---|
| R01–R04, R06–R09 | done (R03, R04, R08, R09 infeasible) |
| R05, R10 | skipped |
| L01–L12 | done, all optimal at 10% and 25% spending |
| K01 | infeasible, K02–K12 dropped |
| Extra: L02_g20, L02_g25, L02_g27.5 | done (27.5% infeasible) |

Panel figures are in `results/` as `panel_R_*.png` and `panel_L_*.png`, single-run figures as `run_<ID>_*.png`.
