#!/bin/bash
source ~/cadence_env.sh > /dev/null
unset OA_HOME
cd "$(dirname "$0")"
D=/ECEnet/Apps1/linux/FreePDK45/osu_soc
export NETLIST=../syn/netlist_2.5ns/aes128_core_netlist.v
export SDC_FILE=../syn/netlist_2.5ns/aes128_core.sdc
export LIB_FILE=$D/lib/files/gscl45nm.lib
export LEF_FILE=$D/lib/files/gscl45nm.lef
innovus -no_gui -batch -overwrite -files pnr_tie.tcl -log logs/innovus_tie.log > /dev/null 2>&1
grep -E "TRYFAIL|Verification Complete|routePGPin" logs/innovus_tie.log
echo "TieHi pins still floating: $(grep -c TieHi reports_tie/summary.rpt)"
