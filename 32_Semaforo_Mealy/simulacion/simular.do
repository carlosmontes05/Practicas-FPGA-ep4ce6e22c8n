# Ejecutar en ModelSim: do simular.do
set ruta [file dirname [file normalize [info script]]]
cd $ruta
if {![file exists work]} {vlib work}
vlog -sv ../interfaz_fpga.v ../semaforo_mealy.v tb_semaforo_mealy.v
vsim -onfinish stop -voptargs=+acc work.tb_semaforo_mealy
view wave
add wave -radix binary sim:/tb_semaforo_mealy/clk
add wave -radix binary sim:/tb_semaforo_mealy/reset
add wave -radix binary sim:/tb_semaforo_mealy/T
add wave -radix unsigned sim:/tb_semaforo_mealy/estado
add wave -radix unsigned sim:/tb_semaforo_mealy/dut/siguiente
add wave -radix binary sim:/tb_semaforo_mealy/Y
add wave -radix binary sim:/tb_semaforo_mealy/V
add wave -radix binary sim:/tb_semaforo_mealy/A
add wave -radix binary sim:/tb_semaforo_mealy/R
run -all
wave zoom full
