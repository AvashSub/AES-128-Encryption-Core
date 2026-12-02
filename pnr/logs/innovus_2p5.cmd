#######################################################
#                                                     
#  Innovus Command Logging File                     
#  Created on Wed Dec  2 12:25:05 2026                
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
set init_design_netlisttype Verilog
set init_verilog ../syn/netlist_2.5ns/aes128_core_netlist.v
set init_top_cell aes128_core
set init_lef_file /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/files/gscl45nm.lef
set init_pwr_net vdd
set init_gnd_net gnd
set init_mmmc_file ./mmmc.tcl
init_design
floorPlan -r 1.0 0.6 20 20 20 20
globalNetConnect vdd -type pgpin -pin vdd -override -verbose
globalNetConnect gnd -type pgpin -pin gnd -override -verbose
addRing -nets {gnd vdd} -type core_rings -follow core -center 1 -layer {top metal5 bottom metal5 left metal6 right metal6} -width 5 -spacing 5
sroute -connect corePin -nets {vdd gnd}
editPin -fixOverlap 1 -unit micron -spreadDirection clockwise -side Left -layer 3 -spreadType center -spacing 8 -pin {clk rst_n din[7] din[6] din[5] din[4] din[3] din[2] din[1] din[0] din_valid key_sel start dout_rd}
editPin -fixOverlap 1 -unit micron -spreadDirection clockwise -side Right -layer 3 -spreadType center -spacing 8 -pin {dout[7] dout[6] dout[5] dout[4] dout[3] dout[2] dout[1] dout[0] busy done}
place_design
timeDesign -preCTS -prefix pre_cts -outDir reports_2p5
optDesign -preCTS
saveDesign db_2p5/03_placed.enc
set_ccopt_property buffer_cells {CLKBUF1 CLKBUF2 CLKBUF3 BUFX2 BUFX4}
set_ccopt_property inverter_cells {INVX1 INVX2 INVX4 INVX8}
create_ccopt_clock_tree_spec
clock_opt_design
timeDesign -postCTS -prefix post_cts -outDir reports_2p5
saveDesign db_2p5/04_cts.enc
checkPlace reports_2p5/checkplace.rpt
verify_drc -report reports_2p5/drc_before_eco.rpt
ecoRoute -fix_drc
verify_drc -report reports_2p5/drc.rpt
verify_connectivity -type all -report reports_2p5/connectivity.rpt
setAnalysisMode -analysisType onChipVariation -cppr both
setExtractRCMode -engine postRoute -effortLevel low
extractRC
timeDesign -postRoute -prefix post_route -outDir reports_2p5
timeDesign -postRoute -hold -prefix post_route_hold -outDir reports_2p5
saveDesign db_2p5/05_routed.enc
summaryReport -noHtml -outfile reports_2p5/summary_final.rpt
report_power -outfile reports_2p5/power_final.rpt
saveNetlist final_2p5.v -excludeLeafCell
streamOut final_2p5.gds -mapFile /ECEnet/Apps1/linux/FreePDK45/osu_soc/lib/files/gds2_encounter.map -units 2000 -mode ALL
