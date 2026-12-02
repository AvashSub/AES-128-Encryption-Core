#!/bin/bash
# Usage: ./run_genus.sh              (2.0 ns)
#        CLK_PERIOD=3.5 ./run_genus.sh
source ~/cadence_env.sh > /dev/null
cd "$(dirname "$0")"
export LIB_FILE=${LIB_FILE:-/ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/files/gscl45nm.lib}
export CLK_PERIOD=${CLK_PERIOD:-2.0}
mkdir -p logs reports netlist
genus -f syn.tcl -log logs/genus.log
mkdir -p reports/period_${CLK_PERIOD}ns && cp reports/*.rpt reports/period_${CLK_PERIOD}ns/
echo "--- errors ---";  grep -E "Error|ERROR" logs/genus.log | head
echo "--- area ---";    grep -iE "total|cell area" reports/area.rpt | head
echo "--- timing ---";  grep -iE "slack" reports/timing.rpt | head -3
