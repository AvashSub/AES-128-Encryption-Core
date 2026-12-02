#!/bin/bash
source ~/cadence_env.sh > /dev/null
unset OA_HOME
cd "$(dirname "$0")"
D=/ECEnet/Apps1/linux/FreePDK45/osu_soc
export NETLIST=../syn/netlist_2.5ns/aes128_core_netlist.v
export SDC_FILE=../syn/netlist_2.5ns/aes128_core.sdc
export LIB_FILE=$D/lib/files/gscl45nm.lib
export LEF_FILE=$D/lib/files/gscl45nm.lef
innovus -no_gui -batch -overwrite -files pnr_drcfix.tcl -log logs/innovus_drcfix.log > /dev/null 2>&1
echo "=== DRC after fix 1, then fix 2 (if it ran):"; grep -E "Verification Complete : [0-9]+ Viols\.[[:space:]]*$" logs/innovus_drcfix.log
echo "=== markers: DRCFIX1/2 reached:"; grep -E "DRCFIX[12]_DONE" logs/innovus_drcfix.log
echo "=== connectivity:"; grep -E "Verification Complete.*Wrngs" logs/innovus_drcfix.log | tail -1
echo "=== timing (setup, then hold):"; grep -E "WNS \(ns\)|TNS \(ns\)" logs/innovus_drcfix.log | tail -4
echo "=== power:"; grep -E "^Total Power" logs/innovus_drcfix.log | tail -1
echo "=== errors:"; grep -E "^\*\*ERROR|TRYFAIL" logs/innovus_drcfix.log | grep -v -E "IMPOAX|IMPSYT-6245|IMPVPA" | head
