proc safe {cmd} { if {[catch {uplevel 1 $cmd} e]} { puts "**TRYFAIL: $cmd -> $e" } }
restoreDesign db_2p5/07_diag.enc.dat aes128_core
setAnalysisMode -analysisType onChipVariation -cppr both
setExtractRCMode -engine postRoute -effortLevel low
extractRC
verify_drc -report reports_2p5/drc_clean.rpt
verify_connectivity -type all -report reports_2p5/conn_clean.rpt
timeDesign -postRoute -prefix clean_setup -outDir reports_2p5
safe {timeDesign -postRoute -hold -prefix clean_hold -outDir reports_2p5}
safe {report_power -outfile reports_2p5/power_clean.rpt}
safe {summaryReport -noHtml -outfile reports_2p5/summary_clean.rpt}
saveNetlist final_clean.v -excludeLeafCell
safe {streamOut final_clean.gds -mapFile /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/files/gds2_encounter.map -units 2000 -mode ALL}
exit
