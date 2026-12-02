proc safe {cmd} { if {[catch {uplevel 1 $cmd} e]} { puts "**TRYFAIL: $cmd -> $e" } }
set R reports_2p5
set DB db_2p5

set init_design_netlisttype Verilog
set init_verilog   $::env(NETLIST)
set init_top_cell  aes128_core
set init_lef_file  [list $::env(LEF_FILE)]
set init_pwr_net   vdd
set init_gnd_net   gnd
set init_mmmc_file ./mmmc.tcl
init_design

floorplan -r 1.0 0.6 20 20 20 20
globalNetConnect vdd -type pgpin -pin vdd -override -verbose
globalNetConnect gnd -type pgpin -pin gnd -override -verbose
addRing -nets {gnd vdd} -type core_rings -follow core -center 1 -layer {top metal5 bottom metal5 left metal6 right metal6} -width 5 -spacing 5
sroute -connect corePin -nets {vdd gnd}

safe {editPin -fixOverlap 1 -unit micron -spreadDirection clockwise -side Left -layer 3 -spreadType center -spacing 8 -pin {clk rst_n din[7] din[6] din[5] din[4] din[3] din[2] din[1] din[0] din_valid key_sel start dout_rd}}
safe {editPin -fixOverlap 1 -unit micron -spreadDirection clockwise -side Right -layer 3 -spreadType center -spacing 8 -pin {dout[7] dout[6] dout[5] dout[4] dout[3] dout[2] dout[1] dout[0] busy done}}

place_design
timeDesign -preCTS -prefix pre_cts -outDir $R
optDesign -preCTS
saveDesign $DB/03_placed.enc

set_ccopt_property buffer_cells   {CLKBUF1 CLKBUF2 CLKBUF3 BUFX2 BUFX4}
set_ccopt_property inverter_cells {INVX1 INVX2 INVX4 INVX8}
create_ccopt_clock_tree_spec
clock_opt_design
timeDesign -postCTS -prefix post_cts -outDir $R
saveDesign $DB/04_cts.enc

globalDetailRoute
safe {checkPlace $R/checkplace.rpt}
verify_drc -report $R/drc_before_eco.rpt
safe {ecoRoute -fix_drc}
verify_drc -report $R/drc.rpt
verify_connectivity -type all -report $R/connectivity.rpt

setAnalysisMode -analysisType onChipVariation -cppr both
setExtractRCMode -engine postRoute -effortLevel low
extractRC
timeDesign -postRoute -prefix post_route -outDir $R
safe {timeDesign -postRoute -hold -prefix post_route_hold -outDir $R}
saveDesign $DB/05_routed.enc

safe {summaryReport -noHtml -outfile $R/summary_final.rpt}
safe {report_power -outfile $R/power_final.rpt}
saveNetlist final_2p5.v -excludeLeafCell
safe {streamOut final_2p5.gds -mapFile /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/files/gds2_encounter.map -units 2000 -mode ALL}
exit
