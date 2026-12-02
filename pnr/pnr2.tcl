proc safe {cmd} { if {[catch {uplevel 1 $cmd} e]} { puts "**TRYFAIL: $cmd -> $e" } }

restoreDesign db/02_power.enc.dat aes128_core

# Place the 24 I/O pins: inputs on the left, outputs on the right
safe {editPin -fixOverlap 1 -unit micron -spreadDirection clockwise -side Left -layer 3 -spreadType center -spacing 8 -pin {clk rst_n din[7] din[6] din[5] din[4] din[3] din[2] din[1] din[0] din_valid key_sel start dout_rd}}
safe {editPin -fixOverlap 1 -unit micron -spreadDirection clockwise -side Right -layer 3 -spreadType center -spacing 8 -pin {dout[7] dout[6] dout[5] dout[4] dout[3] dout[2] dout[1] dout[0] busy done}}

place_design
timeDesign -preCTS -prefix pre_cts -outDir reports
optDesign -preCTS
saveDesign db/03_placed.enc

set_ccopt_property buffer_cells   {CLKBUF1 CLKBUF2 CLKBUF3 BUFX2 BUFX4}
set_ccopt_property inverter_cells {INVX1 INVX2 INVX4 INVX8}
create_ccopt_clock_tree_spec
clock_opt_design
timeDesign -postCTS -prefix post_cts -outDir reports
saveDesign db/04_cts.enc

globalDetailRoute
safe {setExtractRCMode -engine postRoute -effortLevel low}
safe {extractRC}
timeDesign -postRoute -prefix post_route -outDir reports
saveDesign db/05_routed.enc

safe {summaryReport -noHtml -outfile reports/summary_final.rpt}
safe {report_power -outfile reports/power_final.rpt}
safe {report_timing > reports/timing_final.rpt}
safe {verify_drc -report reports/drc.rpt}
safe {verify_connectivity -type all -report reports/connectivity.rpt}
safe {verifyProcessAntenna -report reports/antenna.rpt}

saveNetlist final.v -excludeLeafCell
safe {streamOut final.gds -units 1000 -mode ALL}
exit
