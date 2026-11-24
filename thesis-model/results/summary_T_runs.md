# Summary of the T runs (labour tax chosen separately for every year)

State: 2026-11-24. All numbers come from the saved results in `thesis-model/results/` (run log: `run_log.md`). Run IDs, settings and figures are listed below. The runs are not committed to git yet.

## What changed compared to the L runs

- **L runs (before):** the government chooses one labour tax rate that stays the same in all 200 years. This is how the original model works.
- **T runs (new):** the government chooses a separate labour tax rate for every year (new option `--ltax=path`, between 0 and 95%, same for all income groups).
- **Why:** the supervisor expects the carbon tax to deplete over time as emissions fall. With a fixed rate the model cannot react to shrinking carbon revenue. With a yearly rate it can lower the tax while carbon revenue is high and raise it again when the revenue runs out.
- **Everything else is the same as in L01–L12:** spending 10% and 25% of GDP, inequality aversion (iota) 0 and 2, capital tax 0, three scenarios (no climate policy, 80% cut of business-as-usual emissions, 80% cut with CDR), Euler savings, 200-year horizon, labour supply elasticity 0.5, equal per-person payouts. T01–T04 have no climate policy, T05–T08 have the 80% cut, T09–T12 have the 80% cut with CDR. The same grid order is used as in L: (iota 0, 10%), (iota 0, 25%), (iota 2, 10%), (iota 2, 25%).
- All 12 runs solved (modelstat 2, solvestat 1, locally optimal). The carbon budget (2,738 Gt) binds in all 8 policy runs.

## Results per run (T against the matching L run)

"Tax" is the labour tax in percent in year 1 / year 50 / year 100. "L tax" is the constant rate of the matching L run. dW is the welfare of the T run minus the L run (welfare is only comparable within the same iota). Max price is the highest carbon price in US$/tCO2.

| ID | Spending / iota / scenario | L tax | T tax (yr 1 / 50 / 100) | dW | Max price L → T | CDR over 200 y L → T (Gt) |
|---|---|---|---|---|---|---|
| T01 | 10% / 0 / no policy | 15.2 | 15.1 / 15.2 / 15.2 | 0.0000 | 1 → 0 | – |
| T02 | 25% / 0 / no policy | 50.5 | 46.5 / 48.8 / 49.0 | +0.0173 | 81 → 8 | – |
| T03 | 10% / 2 / no policy | 52.6 | 52.5 / 52.5 / 52.5 | +0.0001 | 10 → 10 | – |
| T04 | 25% / 2 / no policy | 49.0 | 46.8 / 48.8 / 49.1 | +0.0002 | 5 → 7 | – |
| T05 | 10% / 0 / 80% cut | 16.3 | 14.1 / 13.2 / 12.7 | +0.0012 | 258 → 240 | – |
| T06 | 25% / 0 / 80% cut | 49.3 | 47.4 / 48.8 / 48.6 | +0.0046 | 214 → 145 | – |
| T07 | 10% / 2 / 80% cut | 52.7 | 52.3 / 52.5 / 52.8 | +0.0004 | 135 → 136 | – |
| T08 | 25% / 2 / 80% cut | 50.3 | 48.4 / 49.7 / 49.5 | +0.0014 | 142 → 115 | – |
| T09 | 10% / 0 / cut + CDR | 16.3 | 14.2 / 13.3 / 12.9 | +0.0015 | 244 → 208 | 175 → 246 |
| T10 | 25% / 0 / cut + CDR | 49.3 | 47.4 / 48.4 / 48.6 | +0.0045 | 182 → 125 | 96 → 94 |
| T11 | 10% / 2 / cut + CDR | 52.7 | 60.9 / 62.2 / 62.5 | **−0.0196** | 116 → 68 | 255 → 318 |
| T12 | 25% / 2 / cut + CDR | 50.1 | 48.4 / 49.6 / 49.5 | +0.0014 | 119 → 103 | 148 → 132 |

## What the runs show

1. **The supervisor's idea shows up in one of the four cases (10% spending, iota 0).**
   - With the yearly tax, the labour tax falls slowly as carbon revenue grows: from about 14.1% to 12.7% over 100 years (T05, T09).
   - Later the carbon price reaches its maximum of 500 US$/tCO2 (full abatement), so there are no emissions left to tax and revenue drops to zero.
   - The labour tax then rises again, to about 18% (T05) and 18–22% (T09) by year 150–200.
   - In the old setup (L05) the tax had gone up with climate policy (15.2% to 16.3%). The yearly tax removes that mismatch.
2. **In the other three cases the labour tax barely reacts to the carbon tax.** At 25% spending it stays at about 47–49%. At iota 2 and 10% spending it stays at about 52–53%. The government needs almost all its revenue anyway, or it uses extra revenue for equal lump sums, so the carbon tax does not replace the labour tax.
3. **A finding from the earlier runs mostly disappears.** At 25% spending and no climate policy, the fixed-rate run L02 used a carbon price of about 80 just to raise money. With a yearly tax (T02) the price is only about 8 and welfare is higher by 0.0173. That earlier result was largely caused by the one-fixed-rate rule.
4. **The effect of climate policy on the tax is small and mixed** (comparison within the T runs):

   | Grid point | No policy | With 80% cut |
   |---|---|---|
   | 10%, iota 0 | 15.1–15.2% (T01) | 14.1% falling to 12.7% (T05) |
   | 25%, iota 0 | 46.5–49.0% (T02) | 47.4–48.8% (T06) |
   | 10%, iota 2 | 52.5% (T03) | 52.3–52.8% (T07) |
   | 25%, iota 2 | 46.8–49.1% (T04) | 48.4–49.7% (T08) |

5. **CDR is still small and late:** 94–318 Gt over 200 years, against a 2,738 Gt budget, with no effect on the tax.
6. **Welfare:** equal or slightly higher than in L in 11 of 12 runs (gains 0.0001–0.0173), lower only in T11.

## What changed compared to the previous conclusions

| Question | Before (L, one fixed tax) | Now (T, yearly tax) |
|---|---|---|
| Does carbon revenue lower the labour tax? | Only at 25% spending, iota 0 | Mainly at 10% spending, iota 0 (gradual fall), little elsewhere |
| Is the carbon tax used just to raise money? | Yes at 25% spending (price about 80) | No (price about 8) |
| Does the tax rise again when carbon revenue runs out? | Not possible | Yes, in the 10%, iota 0 case |

## What to be careful with

- **T11 is not reliable.** Its welfare (−64.8629) is worse than L11 (−64.8433), although a yearly tax can always copy a constant one. The solver found a poor local optimum (tax 61–76%). T11 should be rerun with different starting values before it is used.
- **The last years of the 200-year horizon are erratic.** From about 2195 the tax and the carbon price jump (tax up to 82–95% in some runs, price at 500). This is an end-of-horizon effect, not an economic result. Only the period up to about 2175 should be interpreted.
- **Some tax paths are jagged** (for example T05 after about 2080), which suggests a flat optimum and a solver that is not exact.
- **Most differences between T and L are tiny** (welfare gains of 0.0001–0.005) and may be within solver tolerance. Only T02 and the 10%, iota 0 pattern look clear.
- **All solutions are only locally optimal.**

## Figures

- One figure per run: `run_T01_*.png` to `run_T12_*.png` (100-year window, with the settings in the caption).
- Panels (the four grid points, three scenarios each): `panel_T_tax_rate.png`, `panel_T_carbon_price.png`, `panel_T_carbon_revenue.png`, `panel_T_transfers.png`, `panel_T_cdr.png`, `panel_T_tax_bars.png` (average tax over the first 100 years).
- Direct comparison of the labour tax and the carbon price over the full 200 years: `panel_T_labour_tax_vs_carbon_price.png` (the last 25 years are shaded because of the end-of-horizon effect, and T11 is flagged in the caption).

## Open points

1. Rerun T11 with different starting values.
2. Redo `panel_T_labour_tax_vs_carbon_price.png` with the window cut at 2175, so the end effects don't dominate the axes.
3. Commit the path option (`--ltax=path`, the T block and the new plotting mode), which is still uncommitted.
