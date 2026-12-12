#######################################################
#                                                     
#  Innovus Command Logging File                     
#  Created on Mon Dec  7 21:23:04 2026                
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
restoreDesign db_tie/08_tie.enc.dat aes128_core
setAnalysisMode -analysisType onChipVariation -cppr both
setExtractRCMode -engine postRoute -effortLevel low
extractRC
timeDesign -postRoute -prefix tie_setup -outDir reports_tie
timeDesign -postRoute -hold -prefix tie_hold -outDir reports_tie
report_power -outfile reports_tie/power.rpt
saveNetlist final_tie.v -excludeLeafCell
streamOut final_tie.gds -mapFile /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/files/gds2_encounter.map -merge {/ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/AND2X1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/AND2X2.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/AOI21X1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/AOI22X1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/BUFX2.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/BUFX4.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/CLKBUF1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/CLKBUF2.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/CLKBUF3.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/DFFNEGX1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/DFFPOSX1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/DFFSR.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/FAX1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/HAX1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/INVX1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/INVX2.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/INVX4.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/INVX8.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/LATCH.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/MUX2X1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/NAND2X1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/NAND3X1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/NOR2X1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/NOR3X1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/OAI21X1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/OAI22X1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/OR2X1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/OR2X2.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/TBUFX1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/TBUFX2.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/XNOR2X1.gds /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/source/gds/XOR2X1.gds} -units 2000 -mode ALL
