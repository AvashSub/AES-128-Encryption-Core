proc safe {cmd} { if {[catch {uplevel 1 $cmd} e]} { puts "**TRYFAIL: $cmd -> $e" } }
restoreDesign db_2p5/07_diag.enc.dat aes128_core
file mkdir reports_tie
globalNetConnect vdd -type tiehi
globalNetConnect gnd -type tielo
safe {setNanoRouteMode -routeAllowPowerGroundPin true}
safe {setNanoRouteMode -routeWithEco true}
safe {globalDetailRoute}
verify_drc -report reports_tie/drc.rpt
verify_connectivity -type all -report reports_tie/conn.rpt
safe {summaryReport -noHtml -outfile reports_tie/summary.rpt}
saveDesign db_tie/08_tie.enc
exit
