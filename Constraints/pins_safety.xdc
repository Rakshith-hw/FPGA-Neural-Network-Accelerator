## 100 MHz System Clock Constraint (10.000 ns period)
create_clock -add -name sys_clk_pin -period 10.000 -waveform {0.000 5.000} [get_ports clk]

## 3.3V LVCMOS I/O Standards
set_property IOSTANDARD LVCMOS33 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports reset]
set_property IOSTANDARD LVCMOS33 [get_ports start]
set_property IOSTANDARD LVCMOS33 [get_ports ready]
set_property IOSTANDARD LVCMOS33 [get_ports stream_valid]
set_property IOSTANDARD LVCMOS33 [get_ports {stream_pixel[*]}]
set_property IOSTANDARD LVCMOS33 [get_ports {neuron_out[*]}]

## Allow host-side implementation benchmark without board package pins
set_property SEVERITY {Warning} [get_drc_checks NSTD-1]
set_property SEVERITY {Warning} [get_drc_checks UCIO-1]
