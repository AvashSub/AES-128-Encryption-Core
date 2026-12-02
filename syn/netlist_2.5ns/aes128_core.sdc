# ####################################################################

#  Created by Genus(TM) Synthesis Solution 26.10-p002_1 on Wed Dec 02 12:24:33 EST 2026

# ####################################################################

set sdc_version 2.0

set_units -capacitance 1000fF
set_units -time 1000ps

# Set the current design
current_design aes128_core

create_clock -name "clk" -period 2.5 -waveform {0.0 1.25} [get_ports clk]
set_clock_gating_check -setup 0.0 
set_input_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports rst_n]
set_input_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {din[7]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {din[6]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {din[5]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {din[4]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {din[3]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {din[2]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {din[1]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {din[0]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports din_valid]
set_input_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports key_sel]
set_input_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports start]
set_input_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports dout_rd]
set_output_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {dout[7]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {dout[6]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {dout[5]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {dout[4]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {dout[3]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {dout[2]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {dout[1]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports {dout[0]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports busy]
set_output_delay -clock [get_clocks clk] -add_delay 0.5 [get_ports done]
set_wire_load_mode "enclosed"
set_dont_use [get_lib_cells gscl45nm/LATCH] true
set_dont_use [get_lib_cells gscl45nm/TBUFX1] true
set_dont_use [get_lib_cells gscl45nm/TBUFX2] true
set_clock_uncertainty -setup 0.1 [get_clocks clk]
set_clock_uncertainty -hold 0.1 [get_clocks clk]
