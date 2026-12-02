# Library time unit is ns. Default 2.0 ns = 500 MHz; override with CLK_PERIOD.
set period 2.0
if {[info exists ::env(CLK_PERIOD)]} { set period $::env(CLK_PERIOD) }
create_clock -name clk -period $period [get_ports clk]
set_clock_uncertainty 0.1 [get_clocks clk]
set_input_delay  [expr {0.2 * $period}] -clock clk [remove_from_collection [all_inputs] [get_ports clk]]
set_output_delay [expr {0.2 * $period}] -clock clk [all_outputs]
