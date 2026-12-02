#!/bin/bash
source ~/cadence_env.sh > /dev/null
unset OA_HOME
cd "$(dirname "$0")"
D=/ECEnet/Apps1/linux/FreePDK45/osu_soc
export NETLIST=../syn/netlist_2.5ns/aes128_core_netlist.v
export SDC_FILE=../syn/netlist_2.5ns/aes128_core.sdc
export LIB_FILE=$D/lib/files/gscl45nm.lib
export LEF_FILE=$D/lib/files/gscl45nm.lef
innovus -no_gui -batch -overwrite -files pnr_final.tcl -log logs/innovus_final.log > /dev/null 2>&1
echo "=== DRC then connectivity:"; grep -E "Verification Complete" logs/innovus_final.log
echo "=== timing (setup, then hold):"; grep -E "WNS \(ns\)|TNS \(ns\)" logs/innovus_final.log | tail -4
echo "=== power:"; grep -E "^Total Power" logs/innovus_final.log | tail -1
echo "=== files:"; ls -l final_clean.gds final_clean.v
echo "=== errors:"; grep -E "^\*\*ERROR|TRYFAIL" logs/innovus_final.log | grep -v -E "IMPOAX|IMPSYT-6245|IMPVPA" | head
