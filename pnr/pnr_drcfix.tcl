proc safe {cmd} { if {[catch {uplevel 1 $cmd} e]} { puts "**TRYFAIL: $cmd -> $e" } }
set R reports_2p5
set DB db_2p5
restoreDesign $DB/06_final.enc.dat aes128_core
setAnalysisMode -analysisType onChipVariation -cppr both
setExtractRCMode -engine postRoute -effortLevel low

# Fix 1: let the router touch the clk wires (CTS left them FIXED), then re-fix DRC
safe {dbSet [dbGet -p top.nets.name clk].wires.status routed}
safe {ecoRoute -fix_drc}
verify_drc -report $R/drc_fix1.rpt
puts "DRCFIX1_DONE"

# Fix 2 (only if still dirty): nudge the neighbouring cell, legalize, reroute
set viols [dbGet top.markers.subType -u]
if {[llength [dbGet top.markers]] > 0 && [llength [dbGet top.markers]] != 0 && [file exists $R/drc_fix1.rpt]} {
    safe {dbSet [dbGet -p top.insts.name g21022].pStatus placed}
    safe {refinePlace -inst g21022}
    safe {ecoRoute -fix_drc}
    verify_drc -report $R/drc_fix2.rpt
    puts "DRCFIX2_DONE"
}
verify_connectivity -type all -report $R/connectivity_v2.rpt

extractRC
timeDesign -postRoute -prefix v2_setup -outDir $R
safe {timeDesign -postRoute -hold -prefix v2_hold -outDir $R}
saveDesign $DB/07_drcfix.enc
safe {report_power -outfile $R/power_v2.rpt}
saveNetlist final_v2.v -excludeLeafCell
safe {streamOut final_v2.gds -mapFile /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/files/gds2_encounter.map -units 2000 -mode ALL}
exit
