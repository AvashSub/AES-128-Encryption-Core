proc safe {cmd} { if {[catch {uplevel 1 $cmd} e]} { puts "**TRYFAIL: $cmd -> $e" } }
restoreDesign db_2p5/06_final.enc.dat aes128_core
setAnalysisMode -analysisType onChipVariation -cppr both
verify_drc -report reports_2p5/diag_before.rpt

set cell [dbGet -p top.insts.name g21022]
puts "DIAG cell type: [dbGet $cell.cell.name]  location: [dbGet $cell.pt]  status: [dbGet $cell.pStatus]"
foreach t [dbGet $cell.instTerms] { puts "DIAG pin [dbGet $t.name] -> net [dbGet $t.net.name]" }
puts "DIAG clk wire status values: [lsort -u [dbGet [dbGet -p top.nets.name clk].wires.status]]"
puts "DIAG markers before: [llength [dbGet top.markers]]"

safe {editDeleteViolations}
safe {setNanoRouteMode -routeWithEco true}
safe {globalDetailRoute}
verify_drc -report reports_2p5/diag_after.rpt
puts "DIAG DRC done"
verify_connectivity -type all -report reports_2p5/diag_conn.rpt
saveDesign db_2p5/07_diag.enc
exit
