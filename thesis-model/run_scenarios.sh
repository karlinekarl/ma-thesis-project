#!/bin/bash
# Scenario driver for the fiscal sanity checks (meeting 2026-11-11).
# Usage: [HORIZON=200] [HTM_N=0] [HTM_KAPPA=40] [LABOR_ELAS=50] OUT=/path/to/output_dir ./run_scenarios.sh [A|B|L|all]
#   (all = A and B; L = labour tax runs C and D, see below; households cannot borrow in any of them)
#   A: grid of fixed capital taxes (tax 0, 0.1, ..., 1), as a check that the tax distorts
#   B: free capital tax, grid of inequality aversion iota, for neutral and equal redistribution (with and without capital skew)
# Every run writes summary_<runid>.csv in $OUT; at the end all rows are collected in $OUT/all_runs.csv.
# All runs: households choose savings (Euler), no climate policy (--nocarbon=1).

# NOTE: this script uses --taxrec (neutral = every decile gets back the tax it paid), which was removed from model_cvk.gms when the payout of the government
# budget was changed to the two-way split (--transfer, --recycle). It only runs with the model of commit 18e538f or earlier; its results are archived in scenario_runs/.

set -u
GAMS=/Library/Frameworks/GAMS.framework/Versions/Current/Resources/gams
MODEL="$(cd "$(dirname "$0")" && pwd)/model_cvk.gms"
OUT=${OUT:?set OUT to an output directory}
JOBS=${JOBS:-4}
WHICH=${1:-all}
mkdir -p "$OUT"

# model horizon in periods (default 200): longer than the 100 reported periods, so that the end-of-horizon effect on the chosen
# capital tax stays outside the reported window. With 100 periods the government chooses a tax of about 0.175 even with nothing
# to redistribute; with 150 a small rest (0.07) remains in some cases; from 200 it is 0 (tested up to 300). HORIZON=100 = old setup.
HORIZON=${HORIZON:-200}
# HTM_N = number of poorest deciles that follow the fixed saving rule instead of the Euler equation (default 0 = all deciles choose);
# HTM_KAPPA = their saving rate in % of the balanced-growth rate (default 40, see model_cvk.gms)
HTM_N=${HTM_N:-0}
HTM_KAPPA=${HTM_KAPPA:-40}
COMMON="--savings=euler --nocarbon=1 --carbon_budget=1e6 --horizon=$HORIZON --htm_n=$HTM_N --htm_kappa=$HTM_KAPPA"
list=$OUT/joblist.txt
: > "$list"

# runid : extra GAMS options. The runid carries the scenario labels: <run>_<taxrec>_cs<capskew>_<tau or iota>
if [[ $WHICH == A || $WHICH == all ]]; then
  for rec in neutral equal; do
    for cs in 0 0.5; do
      for tau in 0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1; do
        echo "A_${rec}_cs${cs}_tau${tau} --ktax=fixed --tau_k=$tau --taxrec=$rec --capskew=$cs" >> "$list"
      done
    done
  done
  # control: planner chooses savings, the tax cannot distort
  for tau in 0 0.2 0.5; do
    echo "Apl_neutral_cs0_tau${tau} --savings=planner --htm_n=0 --ktax=fixed --tau_k=$tau --taxrec=neutral" >> "$list"
  done
fi
if [[ $WHICH == B || $WHICH == all ]]; then
  for rec in neutral equal; do
    for cs in 0 0.5; do
      for iota in 0 0.05 0.1 0.2 0.3 0.5 0.8 0.99 1.2 1.45 2 3 5; do
        echo "B_${rec}_cs${cs}_iota${iota} --ktax=free --iota=$iota --taxrec=$rec --capskew=$cs" >> "$list"
      done
    done
  done
fi
# Labour tax runs (WHICH = L, not part of "all"; capital tax fixed at 0, households choose hours with elasticity LABOR_ELAS/100):
#   C: grid of fixed labour taxes (0, 0.1, ..., 0.9) for neutral and equal redistribution; control Cc: no labour supply (lump sum)
#   D: free labour tax, grid of inequality aversion iota, neutral and equal redistribution (with and without capital skew)
LABOR_ELAS=${LABOR_ELAS:-50}
if [[ $WHICH == L ]]; then
  for rec in neutral equal; do
    for tau in 0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9; do
      echo "C_${rec}_cs0_tau${tau} --ltax=fixed --tau_l=$tau --taxrec=$rec --labor_elas=$LABOR_ELAS" >> "$list"
    done
  done
  for tau in 0 0.3 0.6; do
    echo "Cc_neutral_cs0_tau${tau} --ltax=fixed --tau_l=$tau --taxrec=neutral --labor_elas=0" >> "$list"
  done
  for rec in neutral equal; do
    for cs in 0 0.5; do
      for iota in 0 0.05 0.1 0.2 0.3 0.5 0.8 0.99 1.2 1.45 2 3 5; do
        echo "D_${rec}_cs${cs}_iota${iota} --ltax=free --iota=$iota --taxrec=$rec --capskew=$cs --labor_elas=$LABOR_ELAS" >> "$list"
      done
    done
  done
fi
# Bb: same as B but households may borrow (diagnostic only, NOT part of "all": borrowing is not allowed for now)
if [[ $WHICH == Bb ]]; then
  for rec in neutral equal; do
    for cs in 0 0.5; do
      for iota in 0 0.05 0.1 0.2 0.3 0.5 0.8 0.99 1.2 1.45 2 3 5; do
        echo "Bb_${rec}_cs${cs}_iota${iota} --ktax=free --iota=$iota --taxrec=$rec --capskew=$cs --borrow=1" >> "$list"
      done
    done
  done
fi

run_one() {
  id=$1; shift
  d="$OUT/$id"; mkdir -p "$d"
  ( cd "$d" && "$GAMS" "$MODEL" $COMMON --runid="$id" "$@" lo=0 o="$id.lst" > /dev/null 2>&1 )
  cp "$d/summary_$id.csv" "$OUT/" 2>/dev/null
}
export -f run_one; export GAMS MODEL COMMON OUT

# note: the planner control overrides --savings, since later GAMS options win
cat "$list" | xargs -P "$JOBS" -L 1 bash -c 'run_one "$@"' _

# collect (header from the first file)
first=$(ls "$OUT"/summary_*.csv | head -1)
head -1 "$first" > "$OUT/all_runs.csv"
for f in "$OUT"/summary_*.csv; do tail -n +2 "$f" >> "$OUT/all_runs.csv"; done
echo "done: $(($(wc -l < "$OUT/all_runs.csv") - 1)) of $(wc -l < "$list") runs in $OUT/all_runs.csv"
