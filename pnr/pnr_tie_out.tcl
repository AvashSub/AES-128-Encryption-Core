proc safe {cmd} { if {[catch {uplevel 1 $cmd} e]} { puts "**TRYFAIL: $cmd -> $e" } }
restoreDesign db_tie/08_tie.enc.dat aes128_core
safe {foreach w [dbQuery -area {176.4 216.1 176.7 216.4} -objType {wire sWire viaInst sViaInst}] { puts "ATPIN [dbGet $w.objType] net=[dbGet $w.net.name]" }}
setAnalysisMode -analysisType onChipVariation -cppr both
setExtractRCMode -engine postRoute -effortLevel low
extractRC
timeDesign -postRoute -prefix tie_setup -outDir reports_tie
safe {timeDesign -postRoute -hold -prefix tie_hold -outDir reports_tie}
safe {report_power -outfile reports_tie/power.rpt}
saveNetlist final_tie.v -excludeLeafCell
safe {streamOut final_tie.gds -mapFile /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/files/gds2_encounter.map -merge [glob /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/*.gds] -units 2000 -mode ALL}
exit
