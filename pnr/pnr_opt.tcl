proc safe {cmd} { if {[catch {uplevel 1 $cmd} e]} { puts "**TRYFAIL: $cmd -> $e" } }
set R reports_2p5
set DB db_2p5

restoreDesign $DB/05_routed.enc.dat aes128_core

setAnalysisMode -analysisType onChipVariation -cppr both
setExtractRCMode -engine postRoute -effortLevel low
safe {optDesign -postRoute -setup -hold -prefix post_route_opt -outDir $R}

foreach i {1 2 3} {
    safe {ecoRoute -fix_drc}
    verify_drc -report $R/drc_pass$i.rpt
}
verify_connectivity -type all -report $R/connectivity_final.rpt

extractRC
timeDesign -postRoute -prefix final_setup -outDir $R
safe {timeDesign -postRoute -hold -prefix final_hold -outDir $R}
saveDesign $DB/06_final.enc

safe {summaryReport -noHtml -outfile $R/summary_final.rpt}
safe {report_power -outfile $R/power_final.rpt}
saveNetlist final_2p5.v -excludeLeafCell
safe {streamOut final_2p5.gds -mapFile /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/files/gds2_encounter.map -units 2000 -mode ALL}
exit
