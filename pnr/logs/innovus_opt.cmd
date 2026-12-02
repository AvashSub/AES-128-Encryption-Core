#######################################################
#                                                     
#  Innovus Command Logging File                     
#  Created on Wed Dec  2 13:07:19 2026                
#                                                     
#######################################################

#@(#)CDS: Innovus v26.10-p003_1 (64bit) 06/17/2026 14:23 (Linux 4.18.0-305.el8.x86_64)
#@(#)CDS: NanoRoute 26.10-p003_1 NR260416-2103/26_10-UB (database version 18.20.685) {superthreading v2.20}
#@(#)CDS: AAE 26.10-p004 (64bit) 06/17/2026 (Linux 4.18.0-305.el8.x86_64)
#@(#)CDS: CTE 26.10-p004_1 () May 14 2026 11:33:15 ( )
#@(#)CDS: SYNTECH 26.10-p001_1 () Apr 13 2026 10:40:29 ( )
#@(#)CDS: CPE v26.10-p002
#@(#)CDS: IQuantus/TQuantus 24.1.0-e481 (64bit) Fri Apr 3 12:57:29 PDT 2026 (Linux 4.18.0-305.el8.x86_64)

set_global _enable_mmmc_by_default_flow      $CTE::mmmc_default
suppressMessage ENCEXT-2799
getVersion
define_proc_arguments ViaFillQor -info {This procedure extracts Viafill details from innovus db} -define_args {
		{-window "window coordinates" "" list optional}
		{-window_size "window size in microns" "" string optional}
	
	}
define_proc_arguments ProcessFills -info {This procedure processes Fill types} -define_args {
    {-fillInfo "Design Fill data" "" list required}
				{-csvName "File path for Fill Data csv file" "Path of CSV file" string required}
				{-selectFill "type of fill to be selected in session" "list of BRIDGE/EXTENSION/STAMP/FLOATING" list required}
    {-output_data "Boolean Flag to output Fill Data for further processing" "" string required}
}
define_proc_arguments FillQor -info {This procedure extracts fill details from innovus db} -define_args {
    {-layers "Fills Cleanup on which all layers" "list of Metal/Routing layers" list optional}
				{-selectFill "type of fill to be selected in session" "list of BRIDGE/EXTENSION/STAMP/FLOATING" list optional}
				{-outData "Boolean Flag to output Fill Data for further processing" "" boolean optional}
    {-outDataFile "File path for Fill Data csv file" "Path of CSV file" string optional}
}
define_proc_arguments ProcessFills_fast -info {This procedure processes Fill types} -define_args {
    {-fillInfo "Design Fill data" "" list required}
				{-csvName "File path for Fill Data csv file" "Path of CSV file" string required}
				{-selectFill "type of fill to be selected in session" "list of BRIDGE/EXTENSION/STAMP/FLOATING" list required}
    {-output_data "Boolean Flag to output Fill Data for further processing" "" string required}
}
define_proc_arguments FillQor_fast -info {This procedure extracts fill details from innovus db} -define_args {
    {-layers "Fills Cleanup on which all layers" "list of Metal/Routing layers" list optional}
				{-selectFill "type of fill to be selected in session" "list of BRIDGE/EXTENSION/STAMP/FLOATING" list optional}
				{-outData "Boolean Flag to output Fill Data for further processing" "" boolean optional}
    {-outDataFile "File path for Fill Data csv file" "Path of CSV file" string optional}
}
define_proc_arguments ProcessFills_fast_stampOnly -info {This procedure processes Fill types} -define_args {
    {-fillInfo "Design Fill data" "" list required}
	
}
define_proc_arguments FillQor_fast_stampOnly -info {This procedure extracts fill details from innovus db} -define_args {
    {-layers "Fills Cleanup on which all layers" "list of Metal/Routing layers" list optional}
}
restoreDesign db_2p5/05_routed.enc.dat aes128_core
setAnalysisMode -analysisType onChipVariation -cppr both
setExtractRCMode -engine postRoute -effortLevel low
optDesign -postRoute -setup -hold -prefix post_route_opt -outDir reports_2p5
ecoRoute -fix_drc
verify_drc -report reports_2p5/drc_pass1.rpt
ecoRoute -fix_drc
verify_drc -report reports_2p5/drc_pass2.rpt
ecoRoute -fix_drc
verify_drc -report reports_2p5/drc_pass3.rpt
verify_connectivity -type all -report reports_2p5/connectivity_final.rpt
extractRC
timeDesign -postRoute -prefix final_setup -outDir reports_2p5
timeDesign -postRoute -hold -prefix final_hold -outDir reports_2p5
saveDesign db_2p5/06_final.enc
summaryReport -noHtml -outfile reports_2p5/summary_final.rpt
report_power -outfile reports_2p5/power_final.rpt
saveNetlist final_2p5.v -excludeLeafCell
streamOut final_2p5.gds -mapFile /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/files/gds2_encounter.map -units 2000 -mode ALL
