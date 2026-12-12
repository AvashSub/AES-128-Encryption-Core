#######################################################
#                                                     
#  Innovus Command Logging File                     
#  Created on Mon Dec  7 22:35:44 2026                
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
saveNetlist ../cal/aes_lvs.v -includePowerGround -excludeLeafCell
streamOut ../cal/aes_lvs.gds -mapFile ../cal/ncsu.map -merge {../cal/cells/AND2X1.gds ../cal/cells/AND2X2.gds ../cal/cells/AOI21X1.gds ../cal/cells/AOI22X1.gds ../cal/cells/BUFX2.gds ../cal/cells/BUFX4.gds ../cal/cells/CLKBUF1.gds ../cal/cells/CLKBUF2.gds ../cal/cells/CLKBUF3.gds ../cal/cells/DFFNEGX1.gds ../cal/cells/DFFPOSX1.gds ../cal/cells/DFFSR.gds ../cal/cells/FAX1.gds ../cal/cells/HAX1.gds ../cal/cells/INVX1.gds ../cal/cells/INVX2.gds ../cal/cells/INVX4.gds ../cal/cells/INVX8.gds ../cal/cells/LATCH.gds ../cal/cells/MUX2X1.gds ../cal/cells/NAND2X1.gds ../cal/cells/NAND3X1.gds ../cal/cells/NOR2X1.gds ../cal/cells/NOR3X1.gds ../cal/cells/OAI21X1.gds ../cal/cells/OAI22X1.gds ../cal/cells/OR2X1.gds ../cal/cells/OR2X2.gds ../cal/cells/TBUFX1.gds ../cal/cells/TBUFX2.gds ../cal/cells/XNOR2X1.gds ../cal/cells/XOR2X1.gds} -units 1000 -mode ALL
