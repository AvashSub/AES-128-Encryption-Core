#!/bin/bash
# Usage: ./run_innovus.sh [netlist_dir]   (default ../syn/netlist_2.5ns)
source ~/cadence_env.sh > /dev/null
unset OA_HOME
cd "$(dirname "$0")"
ND=${1:-../syn/netlist_2.5ns}
D=/ECEnet/Apps1/linux/FreePDK45/osu_soc
export NETLIST=$ND/aes128_core_netlist.v
export SDC_FILE=$ND/aes128_core.sdc
export LIB_FILE=$D/lib/files/gscl45nm.lib
export LEF_FILE=$D/lib/files/gscl45nm.lef
# export GDS_MAP=/path/to/gds2_encounter.map    # set once found
mkdir -p logs reports db
innovus -no_gui -batch -files pnr.tcl -log logs/innovus.log
echo "--- errors ---";   grep -E "^\*\*ERROR" logs/innovus.log | head
echo "--- DRC ---";      tail -5 reports/drc.rpt 2>/dev/null
echo "--- timing ---";   grep -iE "WNS|TNS" reports/post_route*.summary 2>/dev/null | head
