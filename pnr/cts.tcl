# Resume from the saved placement: clock tree, routing, reports, checks, outputs
proc safe {cmd} { if {[catch {uplevel 1 $cmd} e]} { puts "**TRYFAIL: $cmd -> $e" } }

restoreDesign db/03_placed.enc.dat aes128_core

set_ccopt_property buffer_cells   {CLKBUF1 CLKBUF2 CLKBUF3 BUFX2 BUFX4}
set_ccopt_property inverter_cells {INVX1 INVX2 INVX4 INVX8}
create_ccopt_clock_tree_spec
clock_opt_design
timeDesign -postCTS -prefix post_cts -outDir reports
saveDesign db/04_cts.enc

route_opt_design
safe {addFiller -cell FILL -prefix FILL -fillBoundary}
timeDesign -postRoute -prefix post_route -outDir reports
saveDesign db/05_routed.enc

safe {report_area  -out_file reports/area_final.rpt}
safe {report_power -outfile  reports/power_final.rpt}
safe {report_timing > reports/timing_final.rpt}
safe {verify_drc -report reports/drc.rpt}
safe {verify_connectivity -type all -report reports/connectivity.rpt}
safe {verifyProcessAntenna -report reports/antenna.rpt}

saveNetlist final.v -excludeLeafCell
streamOut final.gds -units 1000 -mode ALL
exit
