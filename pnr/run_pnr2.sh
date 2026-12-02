#!/bin/bash
source ~/cadence_env.sh > /dev/null
unset OA_HOME
cd "$(dirname "$0")"
D=/ECEnet/Apps1/linux/FreePDK45/osu_soc
export NETLIST=../syn/netlist_2.0ns/aes128_core_netlist.v
export SDC_FILE=../syn/netlist_2.0ns/aes128_core.sdc
export LIB_FILE=$D/lib/files/gscl45nm.lib
export LEF_FILE=$D/lib/files/gscl45nm.lef
innovus -no_gui -batch -overwrite -files pnr2.tcl -log logs/innovus_pnr2.log
echo "--- errors ---"; grep -E "^\*\*ERROR|TRYFAIL" logs/innovus_pnr2.log | grep -v -E "IMPOAX|IMPSYT-6245" | head -20
echo "--- pins ---"; grep -E "IO pin not placed|ratio of IO pins" logs/innovus_pnr2.log | tail -3
