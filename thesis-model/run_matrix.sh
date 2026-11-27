#!/bin/bash
# Run driver for the supervisor's run matrix (meeting 2026-11-19). ONE run per call.
# Usage: ./run_matrix.sh <ID> [compile]      (extra runs: <ID>_g<x>, e.g. L02_g20 = L02 with spending x % of GDP)
#   <ID>     R01-R10, L01-L12, T01-T12 (see the table below)
#   compile  only check that the model compiles with these settings (no solve, no figures)
# Output: results_run_matrix/<block folder>/<try>/<ID>/ (gams log, .lst, summary and time-series csv, settings.txt), figure run_<ID>_<description>.png (in results_run_matrix/figures/<block folder>/ for policy runs, i.e. try budget_800gt, otherwise in the run folder) and
#         one row in results_run_matrix/run_log.md (figure and log row are made by plot_matrix.R).
#         Results made up to 2026-11-24 are in results_run_matrix/old_results/ (same layout); new runs create new block folders next to it.
#
# RUN TABLE
#   R01-R05  no climate policy, iota 0, government spending 10/20/30/40/50 % of GDP, capital AND labour tax free, CDR off
#   R06-R10  the same with iota 2
#   L01-L12  labour tax free (capital tax 0). Grid inside a block: (iota 0, 10%), (iota 0, 25%), (iota 2, 10%), (iota 2, 25%)
#              (high level changed 50% -> 30% -> 25%: 50% and 30% were infeasible, see run_log.md; old results are in results_run_matrix/L02_gov50_infeasible and L02_gov30_infeasible)
#              L01-L04: no climate policy, CDR off
#              L05-L08: climate policy (carbon budget = BUDGET_YEARS years of current emissions = 800 Gt), CDR off
#              L09-L12: climate policy, CDR on
#   T01-T12  as L01-L12, but the labour tax is chosen separately for EVERY YEAR (--ltax=path) instead of one constant rate, so that it can follow the
#            depleting carbon revenue (supervisor, 2026-11-24). Same grid, same settings as L; compare T with L and with the carbon tax over time
#   K01-K12  DROPPED (decision 2026-11-24): capital tax alone cannot fund even 10% spending (K01 locally infeasible, kept in results_run_matrix/K01 and run_log.md)
# Carbon budget with climate policy = BUDGET_YEARS years of current emissions (supervisor, 2026-11-24): 20 x the 40 Gt of the first period = 800 GtCO2 over the whole horizon.
# Earlier results used a percent cut of the business-as-usual emissions (50 % first, then 80 %); those runs keep their settings (cut=...) in results_run_matrix/<ID>/settings.txt
# and are archived when an ID is rerun.
#
# Net negative emissions and budget path (switches of the model, added 2026-11-27). Set with environment variables, e.g.  NETNEG=1 BUDGET_PATH=1 ./run_matrix.sh L09
#   NETNEG=0|1       0 (default): no net negative emissions (E >= 0 in every period). 1: net negative emissions allowed (all results made until 2026-11-27 are of this type)
#   BUDGET_PATH=0|1  0 (default): the budget limits the total over the horizon (overshoot possible if NETNEG=1). 1: cumulative emissions under the budget at every period
#   Folders: runs with climate policy on and NETNEG=0 go to <try>_nonetneg (e.g. budget_800gt_nonetneg), BUDGET_PATH=1 adds _cumbudget, so the variants do not overwrite each other.
#   Runs without climate policy keep their folder (the budget never binds there, the switches change nothing).
# "No climate policy" = carbon budget of 1e6 GtCO2 (never binds); the carbon tax stays available, so the model may still use it to raise revenue.
#
# Settings that are the same in every run: Euler savings, horizon 200 periods, labour supply elasticity 0.5, tax revenue and carbon
# revenue paid back equally per person, capital ownership = income share, government cash transfers >= 0, no borrowing.

set -u
GAMS=/Library/Frameworks/GAMS.framework/Versions/Current/Resources/gams
HERE="$(cd "$(dirname "$0")" && pwd)"
MODEL="$HERE/model_cvk.gms"
ID=${1:?usage: ./run_matrix.sh <ID> [compile]}
MODE=${2:-run}

# ---- the run table: sets GOV (% of GDP), IOTA, POL (off|on), LEV (both|lab|cap), CDR (0|1) ----
# extra runs (not in the plan): <ID>_g<x> = the run <ID> with government spending x % of GDP, e.g. L02_g20 (own results folder and log row)
BASEID=${ID%%_g*}
GOVX=""
[[ $ID == *_g* ]] && GOVX=${ID##*_g}
BUDGET_YEARS=20  # carbon budget = this many years of current emissions (40 GtCO2 per year) when the climate policy is on
block=${BASEID:0:1}
num=$((10#${BASEID:1}))
case "$block" in
  R)
    [[ $num -ge 1 && $num -le 10 ]] || { echo "unknown ID $ID"; exit 1; }
    GOV=$(( ( (num - 1) % 5 + 1 ) * 10 ))
    IOTA=$(( (num - 1) / 5 * 2 ))
    POL=off; LEV=both; CDR=0 ;;
  K) echo "the capital-lever block K01-K12 was dropped (K01 infeasible), see the run table in this file"; exit 1 ;;
  L|T)
    [[ $num -ge 1 && $num -le 12 ]] || { echo "unknown ID $ID"; exit 1; }
    pos=$(( (num - 1) % 4 )); blk=$(( (num - 1) / 4 ))
    case $pos in 0) IOTA=0; GOV=10;; 1) IOTA=0; GOV=25;; 2) IOTA=2; GOV=10;; 3) IOTA=2; GOV=25;; esac
    case $blk in 0) POL=off; CDR=0;; 1) POL=on; CDR=0;; 2) POL=on; CDR=1;; esac
    if [[ $block == L ]]; then LEV=lab; else LEV=labpath; fi ;;
  *) echo "unknown ID $ID"; exit 1 ;;
esac

[[ -n $GOVX ]] && GOV=$GOVX

# ---- translate into GAMS options ----
OPTS="--savings=euler --horizon=200 --labor_elas=50 --taxrec=equal --recycle=equal --capskew=0 --gfloor=1 --borrow=0 --htm_n=0"
NETNEG=${NETNEG:-0}; BUDGET_PATH=${BUDGET_PATH:-0}
[[ $NETNEG == 0 || $NETNEG == 1 ]] || { echo "NETNEG must be 0 or 1"; exit 1; }
[[ $BUDGET_PATH == 0 || $BUDGET_PATH == 1 ]] || { echo "BUDGET_PATH must be 0 or 1"; exit 1; }
OPTS="$OPTS --gshare=$GOV --iota=$IOTA --cdr=$CDR --netneg=$NETNEG --budget_path=$BUDGET_PATH"
if [[ $POL == off ]]; then OPTS="$OPTS --carbon_budget=1e6"; else OPTS="$OPTS --budget_years=$BUDGET_YEARS"; fi
case $LEV in
  both) OPTS="$OPTS --ktax=free --ltax=free" ;;
  lab)  OPTS="$OPTS --ktax=fixed --tau_k=0 --ltax=free" ;;
  labpath) OPTS="$OPTS --ktax=fixed --tau_k=0 --ltax=path" ;;
  cap)  OPTS="$OPTS --ktax=free --ltax=fixed --tau_l=0" ;;
esac

# folder layout: results_run_matrix/<block folder>/<try>/<ID>; the try is no_policy, budget_<Gt>gt (policy on) or feasibility_search (extra runs <ID>_g<x>)
case $block in R) BLOCKDIR=R_both_taxes_no_policy;; L) BLOCKDIR=L_labour_tax_constant;; T) BLOCKDIR=T_labour_tax_yearly;; esac
if [[ -n $GOVX ]]; then TRYDIR=feasibility_search; elif [[ $POL == off ]]; then TRYDIR=no_policy; else TRYDIR="budget_$((BUDGET_YEARS * 40))gt"; fi
if [[ $POL == on ]]; then
  [[ $NETNEG == 0 ]] && TRYDIR="${TRYDIR}_nonetneg"
  [[ $BUDGET_PATH == 1 ]] && TRYDIR="${TRYDIR}_cumbudget"
fi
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
  Rscript "$HERE/plot_matrix.R" "$HERE/results_run_matrix" "$ID"
else
  echo "no summary file written: the run failed before the end. See $OUT/$ID.lst and $OUT/gams.log"
  exit 1
fi
