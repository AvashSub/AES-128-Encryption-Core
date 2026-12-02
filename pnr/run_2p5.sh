#!/bin/bash
source ~/cadence_env.sh > /dev/null
unset OA_HOME
cd "$(dirname "$0")/.."
CLK_PERIOD=2.5 ./syn/run_genus.sh > syn/logs/run_2p5.out 2>&1
mkdir -p syn/netlist_2.5ns && cp syn/netlist/* syn/netlist_2.5ns/ && cp syn/logs/genus.log syn/logs/genus_2.5ns.log
echo "=== Genus slack:"; grep -iE "slack" syn/reports/timing.rpt | head -2
echo "=== Genus cells/area:"; grep -E "^aes128_core" syn/reports/area.rpt
cd pnr
mkdir -p db_2p5 reports_2p5
D=/ECEnet/Apps1/linux/FreePDK45/osu_soc
export NETLIST=../syn/netlist_2.5ns/aes128_core_netlist.v
export SDC_FILE=../syn/netlist_2.5ns/aes128_core.sdc
export LIB_FILE=$D/lib/files/gscl45nm.lib
export LEF_FILE=$D/lib/files/gscl45nm.lef
innovus -no_gui -batch -overwrite -files pnr_full.tcl -log logs/innovus_2p5.log > /dev/null 2>&1
echo "=== DRC / connectivity:"; grep -E "Verification Complete" logs/innovus_2p5.log | tail -3
echo "=== timing (setup then hold):"; grep -E "WNS \(ns\)|TNS \(ns\)" logs/innovus_2p5.log | tail -4
echo "=== power:"; grep -E "^Total Power" logs/innovus_2p5.log | tail -1
echo "=== errors:"; grep -E "^\*\*ERROR|TRYFAIL" logs/innovus_2p5.log | grep -v -E "IMPOAX|IMPSYT-6245|IMPVPA" | head
