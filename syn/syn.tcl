# Genus synthesis for aes128_core. Run via run_genus.sh from the syn/ folder.
set DESIGN aes128_core
set lib $::env(LIB_FILE)

set_db init_lib_search_path [file dirname $lib]
set_db library [file tail $lib]

read_hdl [list ../rtl/sbox.v ../rtl/mixcolumns.v ../rtl/shiftrows.v \
               ../rtl/addroundkey.v ../rtl/keyexp.v ../rtl/aes128_core.v]
elaborate $DESIGN
check_design -unresolved

# Keep tri-state buffers and latches out of the netlist
foreach c {TBUFX1 TBUFX2 LATCH} { catch {set_db [get_db base_cells $c] .dont_use true} }

read_sdc ./constraints.sdc

set_db syn_generic_effort medium
set_db syn_map_effort     medium
set_db syn_opt_effort     medium
syn_generic
syn_map
syn_opt

report_area   > reports/area.rpt
report_gates  > reports/gates.rpt
report_power  > reports/power.rpt
report_timing > reports/timing.rpt
report_qor    > reports/qor.rpt

write_hdl > netlist/${DESIGN}_netlist.v
write_sdc > netlist/${DESIGN}.sdc
exit
