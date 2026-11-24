#!/bin/bash
# Run driver for the supervisor's run matrix (meeting 2026-11-19). ONE run per call.
# Usage: ./run_matrix.sh <ID> [compile]      (extra runs: <ID>_g<x>, e.g. L02_g20 = L02 with spending x % of GDP)
#   <ID>     R01-R10, L01-L12, T01-T12 (see the table below)
#   compile  only check that the model compiles with these settings (no solve, no figures)
# Output: results/<ID>/ (gams log, .lst, summary and time-series csv, settings.txt), figure results/run_<ID>_<description>.png and
#         one row in results/run_log.md (both made by plot_matrix.R).
#
# RUN TABLE
#   R01-R05  no climate policy, iota 0, government spending 10/20/30/40/50 % of GDP, capital AND labour tax free, CDR off
#   R06-R10  the same with iota 2
#   L01-L12  labour tax free (capital tax 0). Grid inside a block: (iota 0, 10%), (iota 0, 25%), (iota 2, 10%), (iota 2, 25%)
#              (high level changed 50% -> 30% -> 25%: 50% and 30% were infeasible, see run_log.md; old results are in results/L02_gov50_infeasible and L02_gov30_infeasible)
#              L01-L04: no climate policy, CDR off
#              L05-L08: climate policy (carbon budget = 80 % cut of business-as-usual emissions), CDR off
#              L09-L12: climate policy, CDR on
#   T01-T12  as L01-L12, but the labour tax is chosen separately for EVERY YEAR (--ltax=path) instead of one constant rate, so that it can follow the
#            depleting carbon revenue (supervisor, 2026-11-24). Same grid, same settings as L; compare T with L and with the carbon tax over time
#   K01-K12  DROPPED (decision 2026-11-24): capital tax alone cannot fund even 10% spending (K01 locally infeasible, kept in results/K01 and run_log.md)
# Carbon budget with climate policy = CUT % cut of the cumulative business-as-usual emissions (CUT=80; it was 50 in the first L05/L06, archived as L05_cut50, L06_cut50).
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
CUT=80      # percent cut of the BAU emissions when the climate policy is on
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
OPTS="$OPTS --gshare=$GOV --iota=$IOTA --cdr=$CDR"
if [[ $POL == off ]]; then OPTS="$OPTS --carbon_budget=1e6"; else OPTS="$OPTS --budget_cut=$CUT"; fi
case $LEV in
  both) OPTS="$OPTS --ktax=free --ltax=free" ;;
  lab)  OPTS="$OPTS --ktax=fixed --tau_k=0 --ltax=free" ;;
  labpath) OPTS="$OPTS --ktax=fixed --tau_k=0 --ltax=path" ;;
  cap)  OPTS="$OPTS --ktax=free --ltax=fixed --tau_l=0" ;;
esac

OUT="$HERE/results/$ID"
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
cut=$CUT
options=$OPTS
EOF

if [[ $MODE == compile ]]; then
  ( cd "$OUT" && "$GAMS" "$MODEL" $OPTS --runid="$ID" a=c lo=3 o="$ID.lst" > gams_compile.log 2>&1 ); rc=$?
  echo "compile $ID: exit code $rc (see $OUT/$ID.lst)"; exit $rc
fi

echo "run $ID: gov=$GOV% iota=$IOTA policy=$POL lever=$LEV cdr=$CDR"
( cd "$OUT" && "$GAMS" "$MODEL" $OPTS --runid="$ID" lo=3 o="$ID.lst" > gams.log 2>&1 ); rc=$?
echo "gams exit code: $rc"
if [[ -f "$OUT/summary_$ID.csv" ]]; then
  Rscript "$HERE/plot_matrix.R" "$HERE/results" "$ID"
else
  echo "no summary file written: the run failed before the end. See $OUT/$ID.lst and $OUT/gams.log"
  exit 1
fi
