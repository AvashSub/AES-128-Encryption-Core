#!/bin/bash
source ~/cadence_env.sh > /dev/null
unset OA_HOME
cd "$(dirname "$0")"
D=/ECEnet/Apps1/linux/FreePDK45/osu_soc
export NETLIST=../syn/netlist_2.0ns/aes128_core_netlist.v
export SDC_FILE=../syn/netlist_2.0ns/aes128_core.sdc
export LIB_FILE=$D/lib/files/gscl45nm.lib
export LEF_FILE=$D/lib/files/gscl45nm.lef
export GDS_STD=$(find $D -iname "gscl45nm*.gds*" 2>/dev/null | head -1)
innovus -no_gui -batch -overwrite -files pnr3.tcl -log logs/innovus_pnr3.log > /dev/null 2>&1
echo "=== std-cell GDS: ${GDS_STD:-NONE FOUND}"
echo "=== layer map files:"; find /ECEnet/Apps1/linux/FreePDK45 -maxdepth 6 -iname "*.map" 2>/dev/null | head -5
echo "=== DRC / connectivity:"; grep -E "Verification Complete" logs/innovus_pnr3.log | tail -3
echo "=== timing:"; grep -E "WNS \(ns\)|TNS \(ns\)" logs/innovus_pnr3.log | tail -6
echo "=== power:"; grep -E "^Total Power" logs/innovus_pnr3.log | tail -1
echo "=== errors:"; grep -E "^\*\*ERROR|TRYFAIL" logs/innovus_pnr3.log | grep -v -E "IMPOAX|IMPSYT-6245" | head
