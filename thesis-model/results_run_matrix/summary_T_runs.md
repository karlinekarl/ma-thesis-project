# Summary of the T runs (labour tax chosen separately for every year, 800 Gt budget)

State: 2026-11-25. All numbers come from the saved results in `thesis-model/results_run_matrix/` (run log: `run_log.md`). Run IDs, settings and figures are listed below.

## What changed compared to the L runs

- **L runs:** the government chooses one labour tax rate that stays the same in all 200 years. This is how the original model works.
- **T runs:** the government chooses a separate labour tax rate for every year (option `--ltax=path`, between 0 and 95%, same for all income groups).
- **Why:** the supervisor expects the carbon tax to deplete over time as emissions fall. With a fixed rate the model cannot react to shrinking carbon revenue. With a yearly rate it can lower the tax while carbon revenue is high and raise it again when the revenue runs out.
- **Everything else is the same as in L01–L12:** spending 10% and 25% of GDP, inequality aversion (iota) 0 and 2, capital tax 0, three scenarios, Euler savings, 200-year horizon, labour supply elasticity 0.5, equal per-person payouts. T01–T04 have no climate policy, T05–T08 have the **800 Gt budget** (20 years of current emissions), T09–T12 have the 800 Gt budget with CDR. Grid order as in L: (iota 0, 10%), (iota 0, 25%), (iota 2, 10%), (iota 2, 25%).
- All 12 runs solved (modelstat 2, solvestat 1, locally optimal). The carbon budget (800 Gt) binds in all 8 policy runs.

## Results per run (T against the matching L run)

"T tax" is the labour tax in percent in year 1 / 50 / 100 / 150. "L tax" is the constant rate of the matching L run. dW is the welfare of the T run minus the L run (welfare is only comparable within the same iota). Max price is the highest carbon price in US$/tCO2.

| ID | Spending / iota / scenario | L tax | T tax (yr 1 / 50 / 100 / 150) | dW | Max price L → T | CDR over 200 y L → T (Gt) |
|---|---|---|---|---|---|---|
| T01 | 10% / 0 / no policy | 15.2 | 15.1 / 15.2 / 15.2 / 15.2 | 0.0000 | 1 → 0 | – |
| T02 | 25% / 0 / no policy | 50.5 | 46.5 / 48.8 / 49.0 / 48.9 | +0.0173 | 81 → 8 | – |
| T03 | 10% / 2 / no policy | 52.6 | 52.5 / 52.5 / 52.5 / 51.9 | +0.0001 | 10 → 10 | – |
| T04 | 25% / 2 / no policy | 49.0 | 46.8 / 48.8 / 49.1 / 49.1 | +0.0002 | 5 → 7 | – |
| T05 | 10% / 0 / 800 Gt | 17.2 | 12.5 / 13.1 / 17.2 / 17.7 | +0.0006 | 500 → 500 | – |
| T06 | 25% / 0 / 800 Gt | 54.7 | 51.4 / 51.7 / 53.4 / 54.6 | +0.0091 | 459 → 385 | – |
| T07 | 10% / 2 / 800 Gt | 53.0 | 52.7 / 52.9 / 52.9 / 52.4 | +0.0005 | 500 → 500 | – |
| T08 | 25% / 2 / 800 Gt | 56.2 | 52.4 / 54.6 / 54.9 / 56.1 | +0.0043 | 465 → 428 | – |
| T09 | 10% / 0 / 800 Gt + CDR | 18.4 | 13.0 / 12.7 / 18.3 / 18.3 | +0.0025 | 500 → 500 | 343 → 404 |
| T10 | 25% / 0 / 800 Gt + CDR | 54.3 | 50.4 / 52.3 / 52.7 / 53.9 | +0.0103 | 374 → 329 | 225 → 257 |
| T11 | 10% / 2 / 800 Gt + CDR | 52.8 | 52.4 / 52.7 / 52.8 / 54.5 | +0.0001 | 389 → 389 | 536 → 534 |
| T12 | 25% / 2 / 800 Gt + CDR | 55.7 | 51.8 / 53.8 / 54.1 / 55.3 | +0.0048 | 395 → 359 | 251 → 276 |

## What the runs show

1. **The supervisor's idea shows up most clearly at 10% spending and iota 0 (T05, T09).**
   - The yearly labour tax is low while carbon revenue is high: 12.5% in year 1 (T05), against 15.2% without climate policy.
   - Carbon revenue is about 2% of GDP until about 2090. Then emissions reach zero (2100 in T05), the carbon price sits at its ceiling of 500 US$/tCO2, and the revenue drops to zero.
   - The labour tax then rises to 17.2% by year 100 and 17.7% by year 150, above the no-policy level. With CDR (T09) the path is 13.0%, 12.7%, 18.3%.
   - Cash transfers are zero throughout in these two runs: the government sets the tax so that it just covers its spending.
2. **This explains the positive transfers in the constant-rate run L05.** The constant tax (17.2%) has to cover spending in the later years when carbon revenue is gone, so in the early years there is a surplus that is paid out as transfers (2.7% of GDP). With a yearly tax the surplus disappears.
3. **At 25% spending and iota 0 (T06, T10) the tax rises over time and is about 5 points above the no-policy path.** Policy: 51.4% rising to 54.6% (T06), no policy: 46.5% rising to 48.9% (T02). Abatement costs grow as the carbon price rises, and emissions never reach zero before the last years of the horizon, so the carbon revenue does not deplete.
4. **At iota 2 and 10% spending (T07, T11) the labour tax is flat at about 52–53%,** the same as without policy (T03). Only T11 rises to 54.5% by year 150. The government keeps the tax high and pays out equal lump sums (19% falling to 13% of GDP), so the carbon revenue does not change the tax.
5. **At iota 2 and 25% spending (T08, T12) the tax rises over time** (52.4% to 56.1% in T08), about 5–7 points above the no-policy path (T04: 46.8–49.1%).
6. **The carbon tax used as a revenue source near the spending limit mostly disappears with a yearly tax.** The constant-rate run L02 (25%, no policy) used a carbon price of about 80, the yearly run T02 only about 8, with a higher welfare (+0.0173). That earlier result was largely caused by the one-fixed-rate rule.
7. **CDR:** 257–534 Gt over 200 years in the T runs. It lowers the maximum carbon price at 25% spending and iota 0 (385 in T06 without CDR, 329 in T10 with CDR) and raises welfare by 0.0042–0.0067 compared with the same runs without CDR (T05–T08).
8. **Welfare:** the yearly tax is at least as good as the constant tax in all 12 pairs (dW from +0.0001 to +0.0173), as it must be, since a yearly tax can copy a constant one. The largest gains are at 25% spending and iota 0 (+0.0091, +0.0103, and +0.0173 without policy).

## What changed compared to the previous conclusions

| Question | Constant tax (L) | Yearly tax (T) |
|---|---|---|
| Does carbon revenue lower the labour tax? | No: the constant tax is higher with the policy in all four grid points | Only temporarily at 10% spending and iota 0 (12.5% against 15.2% early), then it is higher |
| Is the carbon tax used just to raise money? | Yes at 25% spending (price about 80) | No (price about 8) |
| Does the tax rise again when carbon revenue runs out? | Not possible | Yes, in the 10%, iota 0 case |
| Are the cash transfers positive when iota is 0? | Yes in L05 (surplus from early carbon revenue) | No (zero in T05 and T09) |

**Earlier setting (80% cut, 2,738 Gt):** the yearly tax at 10% spending and iota 0 fell from 14.1% to 12.7% over 100 years and then rose to about 18%, and T11 was an unreliable local optimum. With the 800 Gt budget the pattern is similar but starts from a lower tax and rises to a higher one, and T11 is no longer a problem. The data of the old runs is in `results_run_matrix/old_results/T_labour_tax_yearly/budget_cut80/`.

## What to be careful with

- **The last years of the 200-year horizon are erratic.** Over all 200 years the maximum tax is 59–88% (T05: 88%) and the carbon price jumps to 500 in the last years. This is an end-of-horizon effect, not an economic result. Only the period up to about 2175 should be interpreted. Even within the first 175 years there are isolated spikes in some runs (for example T09 up to 74%).
- **Some tax paths are jagged** (for example T05 after about 2090), which suggests a flat optimum and a solver that is not exact.
- **Some differences between T and L are small** (0.0000–0.0006 in six pairs: T01, T03, T04, T05, T07, T11) and may be within solver tolerance. The clear differences are at 25% spending and iota 0, and the temporary tax cut at 10% spending and iota 0.
- **All solutions are only locally optimal.**

## Figures

- One figure per run (100-year window, with the settings in the caption): `results_run_matrix/figures/T_labour_tax_yearly/run_T05_*.png` to `run_T12_*.png` for the 800 Gt runs, and inside the run folder for T01–T04. The data is in `results_run_matrix/old_results/T_labour_tax_yearly/<try>/<ID>/`.
- Panels in `results_run_matrix/figures/T_labour_tax_yearly/` (the four grid points, three scenarios each): `panel_T_tax_rate.png`, `panel_T_carbon_price.png`, `panel_T_carbon_revenue.png`, `panel_T_transfers.png`, `panel_T_cdr.png`, `panel_T_tax_bars.png` (average tax over the first 100 years).
- Direct comparison of the labour tax and the carbon price over the full 200 years: `panel_T_labour_tax_vs_carbon_price.png` (the last 25 years are shaded because of the end-of-horizon effect).

## Open points

1. Redo `panel_T_labour_tax_vs_carbon_price.png` with the window cut at 2175, so the end effects don't dominate the axes.
2. Decide how to handle the end of the horizon (extend it, change the savings rule in the last 25 years, or only report up to about 2175).
3. Check whether the kinks in the 25% runs (around 2072–2090) are numerical artifacts or caused by the transfer floor.
