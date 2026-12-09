set ruta [file dirname [file normalize [info script]]]
cd $ruta
if {![file exists work]} {vlib work}
vlog -sv ../interfaz_fpga.v ../lavadora_automatica.v tb_lavadora.v
vsim -onfinish stop -voptargs=+acc work.tb_lavadora
view wave
add wave -radix binary sim:/tb_lavadora/dut/dip
add wave -radix binary sim:/tb_lavadora/dut/pulsar
add wave -radix binary sim:/tb_lavadora/dut/tick
add wave -radix unsigned sim:/tb_lavadora/dut/estado
add wave -radix unsigned sim:/tb_lavadora/dut/segundos
add wave -radix binary sim:/tb_lavadora/dut/destello
add wave -radix binary sim:/tb_lavadora/dut/leds
add wave -radix binary sim:/tb_lavadora/dut/alarma
add wave -radix binary sim:/tb_lavadora/beep
run -all
wave zoom full
