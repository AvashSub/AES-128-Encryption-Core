#!/bin/bash
source ~/cadence_env.sh > /dev/null
unset OA_HOME
cd "$(dirname "$0")"
D=/ECEnet/Apps1/linux/FreePDK45/osu_soc
export NETLIST=../syn/netlist_2.5ns/aes128_core_netlist.v
export SDC_FILE=../syn/netlist_2.5ns/aes128_core.sdc
export LIB_FILE=$D/lib/files/gscl45nm.lib
export LEF_FILE=$D/lib/files/gscl45nm.lef
innovus -no_gui -batch -overwrite -files pnr_opt.tcl -log logs/innovus_opt.log > /dev/null 2>&1
echo "=== DRC after each fix pass:"; grep -E "Verification Complete : [0-9]+ Viols\.[[:space:]]*$" logs/innovus_opt.log
echo "=== connectivity:"; grep -E "Verification Complete.*Wrngs" logs/innovus_opt.log | tail -1
echo "=== timing (setup, then hold):"; grep -E "WNS \(ns\)|TNS \(ns\)" logs/innovus_opt.log | tail -4
echo "=== power:"; grep -E "^Total Power" logs/innovus_opt.log | tail -1
echo "=== output files:"; ls -l final_2p5.gds final_2p5.v
echo "=== errors:"; grep -E "^\*\*ERROR|TRYFAIL" logs/innovus_opt.log | grep -v -E "IMPOAX|IMPSYT-6245|IMPVPA" | head
