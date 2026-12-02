proc safe {cmd} { if {[catch {uplevel 1 $cmd} e]} { puts "**TRYFAIL: $cmd -> $e" } }

restoreDesign db/05_routed.enc.dat aes128_core

safe {ecoRoute -fix_drc}
verify_drc -report reports/drc_after_eco.rpt

setAnalysisMode -analysisType onChipVariation -cppr both
setExtractRCMode -engine postRoute -effortLevel low
extractRC
timeDesign -postRoute -prefix post_route -outDir reports
safe {timeDesign -postRoute -hold -prefix post_route_hold -outDir reports}
safe {report_constraint -drv_violation_type max_capacitance -all_violators > reports/maxcap.rpt}
saveDesign db/06_final.enc

safe {summaryReport -noHtml -outfile reports/summary_final.rpt}
safe {report_power -outfile reports/power_final.rpt}
saveNetlist final.v -excludeLeafCell

set gdsargs {-units 2000 -mode ALL}
if {[info exists ::env(GDS_STD)] && $::env(GDS_STD) ne ""} { lappend gdsargs -merge $::env(GDS_STD) }
safe {streamOut final.gds {*}$gdsargs}
exit
