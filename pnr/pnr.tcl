# Innovus place-and-route for aes128_core. Run via run_innovus.sh from pnr/.
set DESIGN aes128_core

set init_design_netlisttype Verilog
set init_verilog   $::env(NETLIST)
set init_top_cell  $DESIGN
set init_lef_file  [list $::env(LEF_FILE)]
set init_pwr_net   vdd
set init_gnd_net   gnd
set init_mmmc_file ./mmmc.tcl
init_design

# Floorplan: aspect 1.0, 60% utilization, 20 um margins (same as the reference)
floorplan -r 1.0 0.6 20 20 20 20
globalNetConnect vdd -type pgpin -pin vdd -override -verbose
globalNetConnect gnd -type pgpin -pin gnd -override -verbose
saveDesign db/01_floorplan.enc

# Power rings (same layers as the reference) and standard-cell rails
addRing -nets {gnd vdd} -type core_rings -follow core -center 1 -layer {top metal5 bottom metal5 left metal6 right metal6} -width 5 -spacing 5
sroute -connect corePin -nets {vdd gnd}
saveDesign db/02_power.enc

# Placement and pre-CTS optimization
place_design
timeDesign -preCTS -prefix pre_cts -outDir reports
optDesign -preCTS
saveDesign db/03_placed.enc

# Clock tree
set_ccopt_property buffer_cells {CLKBUF1 CLKBUF2 CLKBUF3 BUFX2 BUFX4}
set_ccopt_property inverter_cells {INVX1 INVX2 INVX4 INVX8}
create_ccopt_clock_tree_spec
ccopt_design
timeDesign -postCTS -prefix post_cts -outDir reports
optDesign -postCTS
saveDesign db/04_cts.enc

# Route, post-route optimization, fillers
routeDesign
optDesign -postRoute
catch {addFiller -cell FILL -prefix FILL -fillBoundary}
timeDesign -postRoute -prefix post_route -outDir reports
saveDesign db/05_routed.enc

# Reports for the write-up
report_area   > reports/area_final.rpt
report_power  > reports/power_final.rpt
report_timing > reports/timing_final.rpt

# Checks
verify_drc          -report reports/drc.rpt
verify_connectivity -type all -report reports/connectivity.rpt
catch {verifyProcessAntenna -report reports/antenna.rpt}

# Outputs
saveNetlist final.v -excludeLeafCell
if {[info exists ::env(GDS_MAP)]} {
    streamOut final.gds -mapFile $::env(GDS_MAP) -units 1000 -mode ALL
} else {
    streamOut final.gds -units 1000 -mode ALL
}
exit
