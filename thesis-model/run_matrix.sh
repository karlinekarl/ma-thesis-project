#!/bin/bash
# Run driver for the supervisor's run matrix (meeting 2026-11-19). ONE run per call.
# Usage: ./run_matrix.sh <ID> [compile]      (extra runs: <ID>_g<x>, e.g. B02_g20 = B02 with spending x % of GDP)
#   <ID>     A01-A10, B01-B12, D01-D12, E01-E04, F01-F04, G01-G12, H01-H12 (see the table below). Blocks are lettered in the order they were run (renamed 2026-11-28): A = old R, B = old L, C = old K, D = old T, E = old B, F = new
#   compile  only check that the model compiles with these settings (no solve, no figures)
# Output: results_run_matrix/<block folder>/<try>/<ID>/ (gams log, .lst, summary and time-series csv, settings.txt), figure run_<ID>_<description>.png (in results_run_matrix/figures/<block folder>/ for policy runs, i.e. try budget_800gt, otherwise in the run folder) and
#         one row in results_run_matrix/run_log.md (figure and log row are made by plot_matrix.R).
#         Results made up to 2026-11-24 are in results_run_matrix/old_results/ (same layout); new runs create new block folders next to it.
#
# RUN TABLE
#   A01-A05  no climate policy, iota 0, government spending 10/20/30/40/50 % of GDP, capital AND labour tax free, CDR off
#   A06-A10  the same with iota 2
#   B01-B12  labour tax free (capital tax 0). Grid inside a block: (iota 0, 10%), (iota 0, 25%), (iota 2, 10%), (iota 2, 25%)
#              (high level changed 50% -> 30% -> 25%: 50% and 30% were infeasible, see run_log.md; old results are in results_run_matrix/B02_gov50_infeasible and B02_gov30_infeasible)
#              B01-B04: no climate policy, CDR off
#              B05-B08: climate policy (carbon budget = BUDGET_YEARS years of current emissions = 800 Gt), CDR off
#              B09-B12: climate policy, CDR on
#   D01-D12  as B01-B12, but the labour tax is chosen separately for EVERY YEAR (--ltax=path) instead of one constant rate, so that it can follow the
#            depleting carbon revenue (supervisor, 2026-11-24). Same grid, same settings as B; compare D with B and with the carbon tax over time
#   E01-E04  2x2 matrix with capital tax AND labour tax available (2026-11-28): climate policy on, government spending 10 % of GDP, capital tax chosen by the government as ONE constant rate (by model design) and
#            labour tax chosen separately for EVERY YEAR (--ktax=free --ltax=path). E01: iota 0, CDR off | E02: iota 2, CDR off | E03: iota 0, CDR on | E04: iota 2, CDR on.
#            Carbon budget 320 Gt:  BUDGET_YEARS=8 ./run_matrix.sh E01   (8 x 40 Gt; results in E_capital_constant_labour_yearly/budget_320gt_nonetneg/)
#   F01-F04  as E01-E04 (same 2x2 grid, 10 % spending, 320 Gt), but the capital tax is ALSO chosen separately for every year (--ktax=path --ltax=path), like the labour tax.
#            F01: iota 0, CDR off | F02: iota 2, CDR off | F03: iota 0, CDR on | F04: iota 2, CDR on.  BUDGET_YEARS=8 ./run_matrix.sh F01   (results in F_both_taxes_yearly/budget_320gt_nonetneg/)
#   G01-G12  NEW INCOME EQUATION (2026-12-16): both taxes chosen separately for every year (--ktax=path --ltax=path, like F), 320 Gt, climate policy on, no net negative emissions.
#            The government budget is paid out in two parts (model defaults --transfer=neutral: tax transfers in proportion to income, --recycle=equal: carbon transfers equal per person).
#            Grid: spending 10 / 20 % of GDP x CDR off / on x inequality aversion iota 0 / 0.8 / 2.
#            G01-G03: 10 %, CDR off, iota 0 / 0.8 / 2 | G04-G06: 10 %, CDR on | G07-G09: 20 %, CDR off | G10-G12: 20 %, CDR on.
#            BUDGET_YEARS=8 ./run_matrix.sh G01   (results in G_new_income_both_taxes_yearly/budget_320gt_nonetneg_gov10/, 20 % runs in ..._gov20/). Blocks A-F were made with the earlier income equation.
#   H01-H12  as G (new income equation, same grid and numbering, 320 Gt), but the capital tax is chosen as ONE constant rate for all years (--ktax=free --ltax=path, like E), labour tax by year.
#            Only the matrix figures are made (no figure per run): BUDGET_YEARS=8 ./run_matrix.sh H01; matrix: Rscript plot_matrix.R results_run_matrix matrix <try folder> (results in H_new_income_capital_constant_labour_yearly/budget_320gt_nonetneg_gov10/ and _gov20/)
#   C01-C12  DROPPED (decision 2026-11-24): capital tax alone cannot fund even 10% spending (C01 locally infeasible, kept in results_run_matrix/C01 and run_log.md)
# Carbon budget with climate policy = BUDGET_YEARS years of current emissions (supervisor, 2026-11-24): 20 x the 40 Gt of the first period = 800 GtCO2 over the whole horizon.
# Earlier results used a percent cut of the business-as-usual emissions (50 % first, then 80 %); those runs keep their settings (cut=...) in results_run_matrix/<ID>/settings.txt
# and are archived when an ID is rerun.
#
# Net negative emissions and budget path (switches of the model, added 2026-11-27). Set with environment variables, e.g.  NETNEG=1 BUDGET_PATH=1 ./run_matrix.sh B09
#   NETNEG=0|1       0 (default): no net negative emissions (E >= 0 in every period). 1: net negative emissions allowed (all results made until 2026-11-27 are of this type)
#   BUDGET_PATH=0|1  0 (default): the budget limits the total over the horizon (overshoot possible if NETNEG=1). 1: cumulative emissions under the budget at every period
#   KTAX_MAX=<x>     upper limit of the capital tax rate (0 to 1, default 1 = no cap), e.g. KTAX_MAX=0.5 BUDGET_YEARS=8 ./run_matrix.sh F01 (= "F.1": F with the capital tax capped at 50 %, folder ..._ktaxmax50)
#   KTAX_FIRST=<x>   fix the capital tax of the first year (2026) at x (0 to 1), e.g. KTAX_FIRST=0.2 BUDGET_YEARS=8 ./run_matrix.sh F02 (folder ..._ktaxfirst20). Default: not fixed
#   CAP_SHARES=a,b,c capital ownership shares of the three deciles (fractions that sum to 1, default: not set = income shares 0.05,0.35,0.60), e.g. CAP_SHARES=0,0.1,0.9 BUDGET_YEARS=8 ./run_matrix.sh E02
#                    (capital about 2x more concentrated than income, supervisor 2026-12-01; folder ..._cap0-10-90). A share of 0 for decile 1 may make the Euler mode infeasible
#   EMI_END=<n>      net emissions must be zero after period n (default 0 = off), e.g. EMI_END=100 CAP_SHARES=0,0.1,0.9 BUDGET_YEARS=8 ./run_matrix.sh E02 (folder ..._emiend100).
#                    Stops the budget from being used at the end of the 200-period horizon (see the model switch --emi_end)
#   Folders: runs with climate policy on and NETNEG=0 go to <try>_nonetneg (e.g. budget_800gt_nonetneg), BUDGET_PATH=1 adds _cumbudget, so the variants do not overwrite each other.
#   Runs without climate policy keep their folder (the budget never binds there, the switches change nothing).
# "No climate policy" = carbon budget of 1e6 GtCO2 (never binds); the carbon tax stays available, so the model may still use it to raise revenue.
#
# Settings that are the same in every run (blocks A-F: with the income equation before 2026-12-15, tax and carbon transfers both equal, --taxrec/--recycle; G: two payout parts, tax neutral, carbon equal): Euler savings, horizon 200 periods, labour supply elasticity 0.5, the cash transfer from the tax revenue in proportion to income and the one from the carbon
# revenue equally per person (model defaults --transfer=neutral --recycle=equal), capital ownership = income share (unless CAP_SHARES is set), government cash transfers >= 0, no borrowing.

set -u
GAMS=/Library/Frameworks/GAMS.framework/Versions/Current/Resources/gams
HERE="$(cd "$(dirname "$0")" && pwd)"
MODEL="$HERE/model_cvk.gms"
ID=${1:?usage: ./run_matrix.sh <ID> [compile]}
MODE=${2:-run}

# ---- the run table: sets GOV (% of GDP), IOTA, POL (off|on), LEV (both|lab|cap), CDR (0|1) ----
# extra runs (not in the plan): <ID>_g<x> = the run <ID> with government spending x % of GDP, e.g. B02_g20 (own results folder and log row)
BASEID=${ID%%_g*}
GOVX=""
[[ $ID == *_g* ]] && GOVX=${ID##*_g}
BUDGET_YEARS=${BUDGET_YEARS:-20}  # carbon budget = this many years of current emissions (40 GtCO2 per year) when the climate policy is on; default 20 = 800 Gt, e.g. BUDGET_YEARS=15 ./run_matrix.sh D09 for 600 Gt (folder budget_600gt_...)
block=${BASEID:0:1}
num=$((10#${BASEID:1}))
case "$block" in
  A)
    [[ $num -ge 1 && $num -le 10 ]] || { echo "unknown ID $ID"; exit 1; }
    GOV=$(( ( (num - 1) % 5 + 1 ) * 10 ))
    IOTA=$(( (num - 1) / 5 * 2 ))
    POL=off; LEV=both; CDR=0 ;;
  C) echo "the capital-lever block C01-C12 was dropped (C01 infeasible), see the run table in this file"; exit 1 ;;
  B|D)
    [[ $num -ge 1 && $num -le 12 ]] || { echo "unknown ID $ID"; exit 1; }
    pos=$(( (num - 1) % 4 )); blk=$(( (num - 1) / 4 ))
    case $pos in 0) IOTA=0; GOV=10;; 1) IOTA=0; GOV=25;; 2) IOTA=2; GOV=10;; 3) IOTA=2; GOV=25;; esac
    case $blk in 0) POL=off; CDR=0;; 1) POL=on; CDR=0;; 2) POL=on; CDR=1;; esac
    if [[ $block == B ]]; then LEV=lab; else LEV=labpath; fi ;;
  E)
    [[ $num -ge 1 && $num -le 4 ]] || { echo "unknown ID $ID"; exit 1; }
    GOV=10; POL=on; LEV=kconst_lpath
    IOTA=$(( ( (num - 1) % 2 ) * 2 ))      # E01, E03: iota 0 | E02, E04: iota 2
    CDR=$(( (num - 1) / 2 )) ;;            # E01, E02: CDR off | E03, E04: CDR on
  F)
    [[ $num -ge 1 && $num -le 4 ]] || { echo "unknown ID $ID"; exit 1; }
    GOV=10; POL=on; LEV=kpath_lpath
    IOTA=$(( ( (num - 1) % 2 ) * 2 ))      # F01, F03: iota 0 | F02, F04: iota 2
    CDR=$(( (num - 1) / 2 )) ;;            # F01, F02: CDR off | F03, F04: CDR on
  G|H)
    [[ $num -ge 1 && $num -le 12 ]] || { echo "unknown ID $ID"; exit 1; }
    IOTAS=(0 0.8 2)
    IOTA=${IOTAS[$(( (num - 1) % 3 ))]}              # G01, G04, G07, G10: iota 0 | G02, G05, G08, G11: iota 0.8 | G03, G06, G09, G12: iota 2
    CDR=$(( ( (num - 1) / 3 ) % 2 ))                  # CDR off for G01-G03 and G07-G09, on for G04-G06 and G10-G12
    GOV=$(( 10 + (num - 1) / 6 * 10 ))                # G01-G06: 10 % | G07-G12: 20 %
    POL=on
    if [[ $block == G ]]; then LEV=kpath_lpath; else LEV=kconst_lpath; fi ;;       # H: capital tax one constant rate
  *) echo "unknown ID $ID"; exit 1 ;;
esac

[[ -n $GOVX ]] && GOV=$GOVX

# ---- translate into GAMS options ----
OPTS="--savings=euler --horizon=200 --labor_elas=50 --capskew=0 --gfloor=1 --borrow=0 --htm_n=0"
NETNEG=${NETNEG:-0}; BUDGET_PATH=${BUDGET_PATH:-0}
[[ $NETNEG == 0 || $NETNEG == 1 ]] || { echo "NETNEG must be 0 or 1"; exit 1; }
[[ $BUDGET_PATH == 0 || $BUDGET_PATH == 1 ]] || { echo "BUDGET_PATH must be 0 or 1"; exit 1; }
KTAX_MAX=${KTAX_MAX:-1}
[[ $KTAX_MAX =~ ^(0?\.[0-9]+|1|1\.0+)$ ]] || { echo "KTAX_MAX must be a number between 0 and 1, e.g. 0.5"; exit 1; }
[[ $KTAX_MAX != 1 ]] && OPTS="$OPTS --ktax_max=$KTAX_MAX"
KTAX_FIRST=${KTAX_FIRST:--1}
[[ $KTAX_FIRST == -1 || $KTAX_FIRST =~ ^(0?\.[0-9]+|0|1|1\.0+)$ ]] || { echo "KTAX_FIRST must be a number between 0 and 1, e.g. 0.2"; exit 1; }
[[ $KTAX_FIRST != -1 ]] && OPTS="$OPTS --ktax_first=$KTAX_FIRST"
CAP_SHARES=${CAP_SHARES:-}
if [[ -n $CAP_SHARES ]]; then
  IFS=',' read -r CAP1 CAP2 CAP3 EXTRA <<< "$CAP_SHARES"
  NUM='^(0|1|0?\.[0-9]+|1\.0+)$'
  [[ -n ${CAP3:-} && -z ${EXTRA:-} && $CAP1 =~ $NUM && $CAP2 =~ $NUM && $CAP3 =~ $NUM ]] || { echo "CAP_SHARES must be three numbers between 0 and 1, e.g. 0,0.1,0.9"; exit 1; }
  awk "BEGIN{exit !(($CAP1 + $CAP2 + $CAP3 - 1)^2 < 1e-12)}" || { echo "CAP_SHARES must sum to 1 (got $CAP_SHARES)"; exit 1; }
  OPTS="$OPTS --cap_d1=$CAP1 --cap_d2=$CAP2 --cap_d3=$CAP3"
  CAP_TAG="_cap$(awk "BEGIN{printf \"%d-%d-%d\", $CAP1*100+0.5, $CAP2*100+0.5, $CAP3*100+0.5}")"
else
  CAP_TAG=""
fi
EMI_END=${EMI_END:-0}
[[ $EMI_END =~ ^[0-9]+$ ]] || { echo "EMI_END must be a whole number of periods (0 = off), e.g. 100"; exit 1; }
if [[ $EMI_END -gt 0 ]]; then OPTS="$OPTS --emi_end=$EMI_END"; EMI_TAG="_emiend$EMI_END"; else EMI_TAG=""; fi
OPTS="$OPTS --gshare=$GOV --iota=$IOTA --cdr=$CDR --netneg=$NETNEG --budget_path=$BUDGET_PATH"
if [[ $POL == off ]]; then OPTS="$OPTS --carbon_budget=1e6"; else OPTS="$OPTS --budget_years=$BUDGET_YEARS"; fi
case $LEV in
  both) OPTS="$OPTS --ktax=free --ltax=free" ;;
  lab)  OPTS="$OPTS --ktax=fixed --tau_k=0 --ltax=free" ;;
  labpath) OPTS="$OPTS --ktax=fixed --tau_k=0 --ltax=path" ;;
  kpath_lpath) OPTS="$OPTS --ktax=path --ltax=path" ;;       # capital tax: one rate per year | labour tax: one rate per year
  kconst_lpath) OPTS="$OPTS --ktax=free --ltax=path" ;;      # capital tax: one constant rate | labour tax: one rate per year
  cap)  OPTS="$OPTS --ktax=free --ltax=fixed --tau_l=0" ;;
esac

# folder layout: results_run_matrix/<block folder>/<try>/<ID>; the try is no_policy, budget_<Gt>gt (policy on) or feasibility_search (extra runs <ID>_g<x>)
case $block in A) BLOCKDIR=A_both_taxes_no_policy;; B) BLOCKDIR=B_labour_tax_constant;; C) BLOCKDIR=C_capital_tax;; D) BLOCKDIR=D_labour_tax_yearly;; E) BLOCKDIR=E_capital_constant_labour_yearly;; F) BLOCKDIR=F_both_taxes_yearly;; G) BLOCKDIR=G_new_income_both_taxes_yearly;; H) BLOCKDIR=H_new_income_capital_constant_labour_yearly;; esac
if [[ -n $GOVX ]]; then TRYDIR=feasibility_search; elif [[ $POL == off ]]; then TRYDIR=no_policy; else TRYDIR="budget_$((BUDGET_YEARS * 40))gt"; fi
if [[ $POL == on ]]; then
  [[ $NETNEG == 0 ]] && TRYDIR="${TRYDIR}_nonetneg"
  [[ $BUDGET_PATH == 1 ]] && TRYDIR="${TRYDIR}_cumbudget"
  [[ $KTAX_FIRST != -1 ]] && TRYDIR="${TRYDIR}_ktaxfirst$(awk "BEGIN{printf \"%d\", $KTAX_FIRST*100}")"
  [[ $KTAX_MAX != 1 ]] && TRYDIR="${TRYDIR}_ktaxmax$(awk "BEGIN{printf \"%d\", $KTAX_MAX*100}")"
fi
[[ ( $block == G || $block == H ) && -z $GOVX ]] && TRYDIR="${TRYDIR}_gov${GOV}"     # block G: one try folder per spending level (the matrix figure needs one spending level per folder)
TRYDIR="${TRYDIR}${EMI_TAG}"
TRYDIR="${TRYDIR}${CAP_TAG}"     # capital ownership different from the income shares (CAP_SHARES): own folder, also for runs without climate policy
OUT="$HERE/results_run_matrix/$BLOCKDIR/$TRYDIR/$ID"
# earlier results are never overwritten by accident
if [[ $MODE != compile && -f "$OUT/summary_$ID.csv" && ${RERUN:-0} != 1 ]]; then
  echo "results for $ID already exist in $OUT. Set RERUN=1 to run it again (this overwrites the files of this ID)."; exit 1
fi
mkdir -p "$OUT"
cat > "$OUT/settings.txt" <<EOF
id=$ID
gov=$GOV
iota=$IOTA
policy=$POL
lever=$LEV
cdr=$CDR
budget_years=$BUDGET_YEARS
budget_gt=$((BUDGET_YEARS * 40))
netneg=$NETNEG
budget_path=$BUDGET_PATH
ktax_max=$KTAX_MAX
ktax_first=$KTAX_FIRST
cap_shares=${CAP_SHARES:-income}
emi_end=$EMI_END
options=$OPTS
EOF

if [[ $MODE == compile ]]; then
  ( cd "$OUT" && "$GAMS" "$MODEL" $OPTS --runid="$ID" a=c lo=3 o="$ID.lst" > gams_compile.log 2>&1 ); rc=$?
  echo "compile $ID: exit code $rc (see $OUT/$ID.lst)"; exit $rc
fi

echo "run $ID: gov=$GOV% iota=$IOTA policy=$POL lever=$LEV cdr=$CDR netneg=$NETNEG budget_path=$BUDGET_PATH"
( cd "$OUT" && "$GAMS" "$MODEL" $OPTS --runid="$ID" lo=3 o="$ID.lst" > gams.log 2>&1 ); rc=$?
echo "gams exit code: $rc"
if [[ -f "$OUT/summary_$ID.csv" ]]; then
  [[ $block == H ]] && export NO_RUN_FIGURE=1      # block H: matrix figures only
  Rscript "$HERE/plot_matrix.R" "$HERE/results_run_matrix" "$ID" "$OUT"      # the run folder is passed on: the same ID can exist in several budget folders
else
  echo "no summary file written: the run failed before the end. See $OUT/$ID.lst and $OUT/gams.log"
  exit 1
fi
