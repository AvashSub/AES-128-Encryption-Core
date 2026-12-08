#!/bin/bash
source ~/cadence_env.sh > /dev/null
cd "$(dirname "$0")"
mkdir -p logs
CELLS=/ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/files/gscl45nm.v
run() {
    name=$1; netlist=$2
    echo "=== $name"
    xrun -sv -access +rwc -timescale 1ns/1ps -xmlibdirname /tmp/gl_${USER}_$name \
        -logfile logs/tb_aes128_core_gate_$name.log \
        tb_aes128_core.v $netlist $CELLS > /dev/null 2>&1
    grep -E "PASS|FAIL|MISMATCH|LATENCY|TIMEOUT|\*E,|\*F," logs/tb_aes128_core_gate_$name.log | head -12
}
run syn_2p0ns ../syn/netlist_2.0ns/aes128_core_netlist.v
run syn_2p5ns ../syn/netlist_2.5ns/aes128_core_netlist.v
run post_layout ../pnr/final_clean.v
run post_tie ../pnr/final_tie.v
