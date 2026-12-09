# Oscilador de placa: 50 MHz (20 ns)
create_clock -name clk50 -period 20.000 [get_ports {clk}]
derive_clock_uncertainty
