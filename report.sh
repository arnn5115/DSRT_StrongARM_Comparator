#!/bin/bash
# usage: ./report.sh tb_pex.spice [label]
TB=${1:-tb_pex.spice}
LABEL=${2:-pex}
LOG=run_${LABEL}.log

# run ngspice in batch mode (no plot windows); the plot commands are skipped
ngspice -b "$TB" > "$LOG" 2>&1

echo "Results from $LOG"
printf "%-12s %-14s %-14s %-14s\n" "period(ns)" "tdel_pos(ps)" "tdel_neg(ps)" "energy(fJ)"

awk '
/=== period =/ { p=$4 }
/^tdel_pos/ { pos=$3 }
/^tdel_neg/ { neg=$3 }
/^edyn/     { e=$3;
              printf "%-12.4f %-14.1f %-14.1f %-14.1f\n", p*1e9, pos*1e12, neg*1e12, e*1e15 }
' "$LOG"

echo
echo "--- failed or missing measurements ---"
grep -iE "failed|error|no such|unknown" "$LOG" || echo "none"
