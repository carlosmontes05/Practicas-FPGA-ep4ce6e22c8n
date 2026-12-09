# Ejecutar en ModelSim: do simular.do
set ruta [file dirname [file normalize [info script]]]
cd $ruta
if {![file exists work]} {vlib work}
vlog -sv ../interfaz_fpga.v ../detector_10.v tb_detector_10.v
vsim -onfinish stop -voptargs=+acc work.tb_detector_10
view wave
add wave -radix binary sim:/tb_detector_10/clk
add wave -radix binary sim:/tb_detector_10/reset
add wave -radix unsigned sim:/tb_detector_10/prueba
add wave -radix binary sim:/tb_detector_10/X
add wave -radix unsigned sim:/tb_detector_10/estado_mealy
add wave -radix binary sim:/tb_detector_10/y_mealy
add wave -radix unsigned sim:/tb_detector_10/estado_moore
add wave -radix binary sim:/tb_detector_10/y_moore
add wave -radix binary sim:/tb_detector_10/salida_mealy
add wave -radix binary sim:/tb_detector_10/salida_moore
run -all
wave zoom full
