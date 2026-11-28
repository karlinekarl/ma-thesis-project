# Overview of all model runs (blocks A–F)

State: 2026-11-28. One table per block, one row per run, with the settings of the run and its main results. Folders, figures and the solver status of every run are in [../results_run_matrix/run_log.md](../results_run_matrix/run_log.md). More detail on blocks A–D is in [../results_run_matrix/summary_runs.md](../results_run_matrix/summary_runs.md) and [../results_run_matrix/summary_D_runs.md](../results_run_matrix/summary_D_runs.md).

**Blocks (lettered in the order they were run):**

| Block | What differs | Runs |
|---|---|---|
| A | No climate policy, capital and labour tax both free (one constant rate each) | A01–A09 |
| B | Labour tax free as one constant rate, capital tax 0 | B01–B12, B02 feasibility search |
| C | Capital tax as the only lever (dropped, infeasible) | C01 |
| D | Labour tax chosen separately for every year, capital tax 0 | D01–D12 and D09/D11 reruns |
| E | Capital tax as one constant rate, labour tax chosen every year | E01–E04 |
| F | Capital tax and labour tax both chosen every year (F.1 = variants with a cap or a fixed first year) | F01–F04 and variants |

**Settings that are the same in all runs:** Euler savings, 200-year horizon (figures cut at 2100 for E and F), labour supply elasticity 0.5, tax and carbon revenue paid back equally per person, capital ownership proportional to income, cash transfers at least 0, no borrowing, marginal abatement cost 500·μ², marginal CDR cost 100 + 100·E², inequality aversion ι within a period, η = 1.45 across time. The carbon budget is the number of years of current emissions (40 Gt per year) times 40 Gt: 20 years = 800 Gt, 15 years = 600 Gt, 8 years = 320 Gt.

**How to read the tables**
- Welfare is only comparable between runs with the same ι. Its level has no meaning (it is negative by construction), only differences do.
- "Status": all runs are locally optimal (modelstat 2) unless the results say "infeasible". The values of infeasible runs are not valid.
- The last 25 years of the 200-year horizon are an end-of-horizon effect (savings rule), so only the period up to about 2100 (E, F) or 2175 (B, D) should be interpreted.
- Net-zero year = first year in which net emissions (residual emissions minus CDR) are at most 0.1 Gt. It is only given where it was computed.
- "CDR 100 y" is the total removal in the first 100 years, "CDR 200 y" over the whole horizon.

---

## Block A: no climate policy, capital and labour tax free (constant rates), CDR off

| Run | Spending (% GDP) | ι | Climate policy | CDR | Net-neg. emissions | Capital tax | Labour tax | Welfare | Main results |
|---|---|---|---|---|---|---|---|---|---|
| A01 | 10 | 0 | none | off | – | free, constant: 8.5 % | free, constant: 14.4 % | −64.6605 | • Carbon price about 0, carbon revenue only 4 bln$<br>• Same welfare as B01: the capital tax adds nothing when the labour tax is available |
| A02 | 20 | 0 | none | off | – | free, constant: 22.9 % | free, constant: 32.4 % | −64.7907 | • Both taxes are needed, no carbon tax at all<br>• Transfers close to 0 |
| A03 | 30 | 0 | none | off | – | free (returned point 56 %) | free (returned point 65 %) | not valid | • **Infeasible**: price at 500, taxes at the limit<br>• Not tested whether the limit is real or a solver failure |
| A04 | 40 | 0 | none | off | – | free (returned point 99 %) | free (returned point 63 %) | not valid | • **Infeasible**, clearly beyond the limit |
| A06 | 10 | 2 | none | off | – | free, constant: 33.2 % | free, constant: 50.0 % | −64.8343 | • Carbon price 36 in year 1, about 0 from 2028<br>• Government raises much more than it needs: transfers 16–18 % of GDP |
| A07 | 20 | 2 | none | off | – | free, constant: 34.1 % | free, constant: 45.7 % | −64.9234 | • Carbon price 49 falling to about 8 by year 50 and about 5 at year 100, carbon revenue 23,454 bln$<br>• The carbon tax is a lasting revenue source only with ι = 2<br>• Transfers 5–7 % of GDP |
| A08 | 30 | 2 | none | off | – | free (returned point 52 %) | free (returned point 63 %) | not valid | • **Infeasible**, same failure as A03 |
| A09 | 40 | 2 | none | off | – | free (returned point 99 %) | free (returned point 63 %) | not valid | • **Infeasible**, same failure as A04 |

Not run: A05 and A10 (50 % spending, expected to fail). Archived earlier versions: none.

---

## Block B: labour tax as one constant rate, capital tax 0

Without climate policy (B01–B04), feasibility search (B02_g…), with the 800 Gt budget without CDR (B05–B08) and with CDR (B09–B12). The 800 Gt runs were made before the switch that forbids net-negative emissions, so net-negative emissions were allowed.

| Run | Spending (% GDP) | ι | Climate policy | CDR | Net-neg. emissions | Capital tax | Labour tax | Welfare | Main results |
|---|---|---|---|---|---|---|---|---|---|
| B01 | 10 | 0 | none | off | – | fixed 0 | free, constant: 15.2 % | −64.6605 | • Tax exactly covers spending, transfers 0<br>• Carbon price about 1<br>• Same welfare as A01 |
| B02 | 25 | 0 | none | off | – | fixed 0 | free, constant: 50.5 % | −64.9156 | • Carbon tax used throughout (price about 81), cumulative emissions only 3,749 Gt without any climate policy<br>• Mostly an effect of the one-constant-rate rule: with a yearly tax (D02) the price is only about 8 |
| B03 | 10 | 2 | none | off | – | fixed 0 | free, constant: 52.6 % | −64.8371 | • Transfers 16–18 % of GDP, price about 0 from 2040<br>• Tax far above what spending needs, by design of ι = 2 |
| B04 | 25 | 2 | none | off | – | fixed 0 | free, constant: 49.0 % | −64.9800 | • Transfers about 0 after 2050<br>• Lower tax than at 10 % spending, because spending uses up the revenue that would be redistributed |
| B02_g20 | 20 | 0 | none | off | – | fixed 0 | free, constant: 34.4 % | −64.7913 | • Feasibility search: price 0 until about 2048, then up to about 9<br>• Welfare almost the same as A02 |
| B02_g25 | 25 | 0 | none | off | – | fixed 0 | free, constant: 50.5 % | −64.9156 | • Same as B02: price about 80 throughout, carbon revenue 114,573 bln$ |
| B02_g27.5 | 27.5 | 0 | none | off | – | fixed 0 | free (returned point 0 %) | not valid | • **Infeasible**: the limit for labour-tax financing lies between 25 % and 27.5 % of GDP<br>• The labour tax jumps from 34 % to 50 % between 20 % and 25 % |
| B05 | 10 | 0 | 800 Gt | off | allowed | fixed 0 | free, constant: 17.2 % | −64.6900 | • Budget binds. Emissions 18 Gt in year 1, zero from 2096 at the price ceiling of 500<br>• Carbon revenue about 2 % of GDP, then 0; transfers 2.7 % early<br>• Labour tax +2.0 pp against B01 |
| B06 | 25 | 0 | 800 Gt | off | allowed | fixed 0 | free, constant: 54.7 % | −64.9572 | • Max price 459, emissions about 1 Gt by 2072<br>• Labour tax +4.2 pp against B02<br>• Price jump and renewed emissions around 2072, probably the transfer floor (not checked) |
| B07 | 10 | 2 | 800 Gt | off | allowed | fixed 0 | free, constant: 53.0 % | −64.8646 | • Max price 500, emissions zero from 2112<br>• Revenue goes to transfers (19 % falling to 13 % of GDP), not to a tax cut<br>• Labour tax +0.4 pp against B03 |
| B08 | 25 | 2 | 800 Gt | off | allowed | fixed 0 | free, constant: 56.2 % | −65.0150 | • Max price 465, transfers 4.8 % falling to 0 by 2107<br>• Largest tax increase of the grid (+7.2 pp against B04) |
| B09 | 10 | 0 | 800 Gt | on | allowed | fixed 0 | free, constant: 18.4 % | −64.6866 | • CDR 343 Gt over 200 y, from 2035; max price 500<br>• Welfare +0.0034 against B05, labour tax +1.2 pp (the government pays for the removal) |
| B10 | 25 | 0 | 800 Gt | on | allowed | fixed 0 | free, constant: 54.3 % | −64.9529 | • CDR 225 Gt from 2026; max price 374 (459 without CDR)<br>• Welfare +0.0043 against B06; kink in the price path around 2076 |
| B11 | 10 | 2 | 800 Gt | on | allowed | fixed 0 | free, constant: 52.8 % | −64.8576 | • Largest CDR use: 536 Gt from 2033; max price 389<br>• Largest welfare gain from CDR (+0.0070 against B07) |
| B12 | 25 | 2 | 800 Gt | on | allowed | fixed 0 | free, constant: 55.7 % | −65.0113 | • CDR 251 Gt from 2026; max price 395<br>• Welfare +0.0036 against B08; CDR deployment jumps around 2088 |

Main message of the 800 Gt runs: the constant labour tax is higher with the policy than without in all four grid points (+0.4 to +7.2 pp), because carbon revenue is small and short-lived and abatement costs shrink the tax base. The policy costs 0.028–0.042 welfare; CDR gives back roughly 10–25 % of that. With ι = 2 more CDR is used over 200 years than with ι = 0 (536 against 343 Gt, 251 against 225 Gt).

Archived earlier versions: 50 % and 80 % cut of business-as-usual emissions (B05–B12 `_cut50`, `_cut80`, in `old_results/B_labour_tax_constant/budget_cut50` and `budget_cut80`). The 50 % cut did not bind; with the 80 % cut the labour tax fell in only one of four grid points, CDR was small and late and raised welfare by only 0.0002–0.0009 (see `summary_runs.md`). Infeasible spending searches at 30 % and 50 % are saved as `B02_gov30_infeasible` and `B02_gov50_infeasible`.

---

## Block C: capital tax as the only lever (dropped)

| Run | Spending (% GDP) | ι | Climate policy | CDR | Net-neg. emissions | Capital tax | Labour tax | Welfare | Main results |
|---|---|---|---|---|---|---|---|---|---|
| C01 | 10 | 0 | none | off | – | free, constant (returned point 98 %) | fixed 0 | not valid | • **Infeasible**: price 500, transfers 0<br>• The capital tax base is only about 7–8 % of GDP, so it cannot fund even 10 % spending<br>• C02–C12 were dropped |

Archived earlier versions: none.

---

## Block D: labour tax chosen separately for every year, capital tax 0

Compared with the matching B run (same grid, same budget). The labour tax is given as year 1 / 50 / 100 / 150. ΔW is the welfare of the D run minus the B run. The 800 Gt runs allowed net-negative emissions. The four reruns at the end forbid them.

| Run | Spending (% GDP) | ι | Climate policy | CDR | Net-neg. emissions | Capital tax | Labour tax (by year) | Welfare | Main results |
|---|---|---|---|---|---|---|---|---|---|
| D01 | 10 | 0 | none | off | – | fixed 0 | 15.1 / 15.2 / 15.2 / 15.2 % | −64.6605 | • Same as B01 (ΔW 0.0000), price 0 |
| D02 | 25 | 0 | none | off | – | fixed 0 | 46.5 / 48.8 / 49.0 / 48.9 % | −64.8983 | • ΔW +0.0173 against B02<br>• Max carbon price falls from 81 to 8: the carbon tax stops being a revenue source |
| D03 | 10 | 2 | none | off | – | fixed 0 | 52.5 / 52.5 / 52.5 / 51.9 % | −64.8371 | • Practically the same as B03 (ΔW +0.0001) |
| D04 | 25 | 2 | none | off | – | fixed 0 | 46.8 / 48.8 / 49.1 / 49.1 % | −64.9798 | • Practically the same as B04 (ΔW +0.0002) |
| D05 | 10 | 0 | 800 Gt | off | allowed | fixed 0 | 12.5 / 13.1 / 17.2 / 17.7 % | −64.6894 | • Supervisor's idea visible: tax low while carbon revenue lasts (about 2 % of GDP), rises to 17.2 % once emissions reach zero (2100) and revenue is gone<br>• Transfers 0 throughout; ΔW +0.0006 |
| D06 | 25 | 0 | 800 Gt | off | allowed | fixed 0 | 51.4 / 51.7 / 53.4 / 54.6 % | −64.9481 | • About 5 pp above the no-policy path (D02); emissions do not reach zero before the end<br>• Max price 385 (459 in B06); ΔW +0.0091 |
| D07 | 10 | 2 | 800 Gt | off | allowed | fixed 0 | 52.7 / 52.9 / 52.9 / 52.4 % | −64.8641 | • Flat at about 52–53 %, as without policy; transfers 19 % falling to 13 % of GDP<br>• ΔW +0.0005 |
| D08 | 25 | 2 | 800 Gt | off | allowed | fixed 0 | 52.4 / 54.6 / 54.9 / 56.1 % | −65.0107 | • Rises over time, 5–7 pp above no policy; max price 428 (465 in B08)<br>• ΔW +0.0043 |
| D09 | 10 | 0 | 800 Gt | on | allowed | fixed 0 | 13.0 / 12.7 / 18.3 / 18.3 % | −64.6841 | • CDR 404 Gt over 200 y (343 in B09); max price 500<br>• ΔW +0.0025 |
| D10 | 25 | 0 | 800 Gt | on | allowed | fixed 0 | 50.4 / 52.3 / 52.7 / 53.9 % | −64.9427 | • CDR 257 Gt; max price 329 (374 in B10)<br>• ΔW +0.0103, the largest gain of the grid |
| D11 | 10 | 2 | 800 Gt | on | allowed | fixed 0 | 52.4 / 52.7 / 52.8 / 54.5 % | −64.8575 | • CDR 534 Gt (the largest), max price 389<br>• ΔW +0.0001, within solver tolerance |
| D12 | 25 | 2 | 800 Gt | on | allowed | fixed 0 | 51.8 / 53.8 / 54.1 / 55.3 % | −65.0065 | • CDR 276 Gt; max price 359 (395 in B12)<br>• ΔW +0.0048 |
| D09 (800 Gt, no net-neg.) | 10 | 0 | 800 Gt | on | not allowed | fixed 0 | 12.6 → 17.0 % (years 1 → 100) | −64.6871 | • Net zero in 2099; CDR 120 Gt in the first 100 y<br>• Forbidding net-negative emissions costs 0.0030 welfare |
| D11 (800 Gt, no net-neg.) | 10 | 2 | 800 Gt | on | not allowed | fixed 0 | 52.5 → 52.9 % | −64.8613 | • Net zero in 2111; CDR 157 Gt in the first 100 y<br>• Costs 0.0038 welfare against the run that allowed net-negative emissions |
| D09 (600 Gt, no net-neg.) | 10 | 0 | 600 Gt | on | not allowed | fixed 0 | 12.4 → 17.0 % | −64.6911 | • Net zero in 2089; CDR 134 Gt in the first 100 y |
| D11 (600 Gt, no net-neg.) | 10 | 2 | 600 Gt | on | not allowed | fixed 0 | 52.7 → 53.0 % | −64.8658 | • Net zero in 2100; CDR 176 Gt in the first 100 y<br>• Neither 800 nor 600 Gt reaches net zero by 2070, which led to the 320 Gt budget in blocks E and F |

Main message: a yearly tax is at least as good as a constant one in all 12 pairs (ΔW +0.0001 to +0.0173), and the carbon tax is no longer used as a revenue source near the spending limit. The tax follows the supervisor's depletion idea only at 10 % spending and ι = 0. The last years of the horizon are erratic, and six pairs differ by less than 0.0006 (possibly within solver tolerance).

Archived earlier versions: 80 % cut (D05–D12 `_cut80`, in `old_results/D_labour_tax_yearly/budget_cut80`). The yearly tax at 10 % spending and ι = 0 fell from 14.1 % to 12.7 % over 100 years and then rose to about 18 %; D11_cut80 was an unreliable local optimum.

---

## Block E: capital tax as one constant rate, labour tax chosen every year

Climate policy with a budget of 320 Gt (8 years), no net-negative emissions, spending 10 % of GDP.

| Run | Spending (% GDP) | ι | Climate policy | CDR | Net-neg. emissions | Capital tax | Labour tax (by year) | Welfare | Main results |
|---|---|---|---|---|---|---|---|---|---|
| E01 | 10 | 0 | 320 Gt | off | not allowed | free, constant: 0 % | 11.9 → 17.2 % | −64.7007 | • Net zero in 2073, max price 500<br>• The capital tax is not used (rate 0) |
| E02 | 10 | 2 | 320 Gt | off | not allowed | free, constant: 38.0 % | about 50.3–51.5 % | −64.8804 | • Net zero in 2079, max price 500<br>• With ι = 2 the capital tax is used as a redistribution tool |
| E03 | 10 | 0 | 320 Gt | on | not allowed | free, constant: 0 % | 12.2 → 17.0 % | −64.6984 | • Net zero in 2072, max price 465, CDR 152 Gt in the first 100 y<br>• CDR gains +0.0023 welfare against E01 |
| E04 | 10 | 2 | 320 Gt | on | not allowed | free, constant: 38.4 % | 53.2 → 51 % (min 48.6 %) | −64.8727 | • Net zero in 2080, max price 430, CDR 204 Gt<br>• CDR gains +0.0077 welfare against E02 |

Archived earlier versions: none. Budget of 320 Gt chosen so that net zero is reached around 2070–2080 (see D09/D11 reruns).

---

## Block F: capital tax and labour tax both chosen every year

Same grid as E (320 Gt, no net-negative emissions, 10 % spending). First the main F runs (capital tax free every year, upper bound 100 %). Then the F.1 variants: capital tax capped at 50 % (`KTAX_MAX=0.5`), and the 2026 capital tax fixed at 20 % (`KTAX_FIRST=0.2`).

| Run | Spending (% GDP) | ι | Climate policy | CDR | Net-neg. emissions | Capital tax | Labour tax (by year) | Welfare | Main results |
|---|---|---|---|---|---|---|---|---|---|
| F01 | 10 | 0 | 320 Gt | off | not allowed | by year, max 100 %: 100 % in 2026, then 82 %, 56 %, 100 %, 0 from about 2036 | 2.8 → 17 % (max 20.8 %) | −64.7008 | • Net zero 2073<br>• Front-loaded capital tax as expected (tax on existing capital is nearly lump-sum), labour tax very low at first<br>• 0.00004 below E01: a local optimum |
| F02 | 10 | 2 | 320 Gt | off | not allowed | by year, max 100 %: 0 % in 2026, 100 % in 2027–2040, then about 28 %, jagged (0–100 %) after 2075 | 58 → 51 % (min 46.5 %) | −64.8765 | • Net zero 2078<br>• +0.0040 against E02<br>• The 0 % in 2026 is not the optimum (see the 2026-fixed runs below) |
| F03 | 10 | 0 | 320 Gt | on | not allowed | by year, max 100 %: as F01 | 2.9 → 17 % | −64.6983 | • Net zero 2072, CDR 156 Gt in the first 100 y, max price 471<br>• Welfare as E03 (+0.0001) |
| F04 | 10 | 2 | 320 Gt | on | not allowed | by year, max 100 %: 0 % in 2026, 100 % in 2027–2040, then about 28 %, jagged | 59 → 49 % (min 46.8 %) | −64.8727 | • Net zero 2078, CDR 203 Gt, max price 432<br>• Welfare as E04 |
| F01 (cap 50 %) | 10 | 0 | 320 Gt | off | not allowed | by year, max 50 %: 50 % in 2026–2029, 0 from about 2036 | 7.7 → 17 % | −64.7005 | • Net zero 2073<br>• Better than F01 without the cap, which shows that F01 was a local optimum |
| F02 (cap 50 %) | 10 | 2 | 320 Gt | off | not allowed | by year, max 50 %: 0 % in 2026, 50 % until 2054, then about 31 % | 54 → 52 % | −64.8789 | • Net zero 2079<br>• The cap costs 0.0024 welfare against F02; the path is smooth up to 2100 |
| F03 (cap 50 %) | 10 | 0 | 320 Gt | on | not allowed | by year, max 50 %: as F01 (cap) | 7.9 → 17 % | −64.6982 | • Net zero 2072, CDR 149 Gt, welfare the same as F03 |
| F04 (cap 50 %) | 10 | 2 | 320 Gt | on | not allowed | by year, max 50 %: 0 % in 2026, 50 % until about 2052, then about 30 %, dip to 0 % around 2087 | 55 → 51 % | −64.8748 | • Net zero 2079, CDR 213 Gt<br>• The cap costs 0.0021 welfare against F04 |
| F02 (2026 fixed at 20 %) | 10 | 2 | 320 Gt | off | not allowed | by year, 2026 fixed at 20 %: 100 % until about 2040, then about 28 %, jagged after 2075 | 59 → 50 % | −64.8758 | • Net zero 2078<br>• Welfare +0.0007 against F02 with 2026 free<br>• Later jaggedness remains: it is not caused by 2026 |
| F04 (2026 fixed at 20 %) | 10 | 2 | 320 Gt | on | not allowed | by year, 2026 fixed at 20 %: 100 % until about 2040, then about 28 %, dip to 0 % around 2098 and 100 % in 2100 | 60 → 50 % | −64.8706 | • Net zero 2078<br>• Welfare +0.0021 against F04 with 2026 free |

**Why the capital tax is so high early:** the tax falls on the net return, which is small (about 2.7 % at the start: 0.3·Y/K = 10.7 % against 8 % depreciation), so even 100 % distorts savings only moderately. The 2026 tax falls on capital that already exists and is a lump-sum tax. With ι = 2 the tax also redistributes, because capital is held mostly by the top group and the revenue is paid back equally.

**Why the ι = 2 paths are only approximate:** welfare is almost flat across many tax paths, so the solver stops at local optima. The pattern (high early, lower later) is reliable. The 0 % in 2026 (welfare peaks at a rate of about 10–25 % when 2026 is fixed), the jumps and dips, and the net-zero year to within a year or two are not.

Archived earlier versions: none.

---

## Across the blocks

1. **Carbon tax as a revenue source.** Without any climate target the model uses a carbon tax to raise money at ι = 2 (A06, A07, B03) and near the spending limit with a constant labour tax (B02). A yearly labour tax removes most of this (D02).
2. **The climate policy raises the labour tax** in the constant-rate runs (B05–B12) and in most D runs. Carbon revenue is small and temporary, and abatement and CDR costs reduce the tax base. Only at 10 % spending and ι = 0 does the tax fall temporarily while revenue lasts (D05, D09, E01, E03).
3. **CDR** gives back a small part of the policy cost: +0.003 to +0.008 welfare in B, D and E. With ι = 2 it is used more over 200 years.
4. **Budget and net zero.** 800 Gt and 600 Gt reach net zero only around 2090–2111. With 320 Gt net zero comes in 2072–2080. ι = 2 takes 5–8 years longer than ι = 0.
5. **Capital tax.** With ι = 0 it is not used when constant (E) and only front-loaded when it can vary by year (F). With ι = 2 it is a redistribution tool: 38 % constant (E), 100 % for about 14 years and then about 28 % when yearly (F).
6. **The yearly capital tax adds almost no welfare** over the constant one (≤ 0.004 in F02, otherwise < 0.0001), and some of its paths are local optima (F01, F02 in 2026).
7. **Infeasibility.** With spending above about 25 % of GDP no solution was found (A03, A04, A08, A09, B02 at 27.5 %). The capital tax alone cannot fund even 10 % (C01).
8. **Open points.** All solutions are local, the end of the horizon is handled by a savings rule, and differences below about 0.001 should not be interpreted without a check.
