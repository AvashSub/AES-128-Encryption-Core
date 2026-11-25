#!/bin/bash
# Runs every testbench and prints only the result lines. Full logs go to logs/.
source ~/cadence_env.sh > /dev/null
cd "$(dirname "$0")"
R=../rtl
mkdir -p logs
cp ../scripts/sbox_expected.mem .

run() {
    name=$1; shift
    echo "=== $name"
    xrun -sv -access +rwc -logfile logs/$name.log "$@" > /dev/null 2>&1
    grep -E "PASS|FAIL|MISMATCH|LATENCY|TIMEOUT|\*E,|\*F," logs/$name.log
}

run tb_sbox        tb_sbox.v        $R/sbox.v
run tb_mixcolumns  tb_mixcolumns.v  $R/mixcolumns.v
run tb_shiftrows   tb_shiftrows.v   $R/shiftrows.v
run tb_addroundkey tb_addroundkey.v $R/addroundkey.v
run tb_keyexp      tb_keyexp.v      $R/keyexp.v $R/sbox.v
run tb_aes128_core tb_aes128_core.v aes128_core_checker.sv $R/aes128_core.v \
    $R/sbox.v $R/mixcolumns.v $R/shiftrows.v $R/addroundkey.v $R/keyexp.v
