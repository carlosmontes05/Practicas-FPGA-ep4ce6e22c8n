# Ejecutar en ModelSim: do simular.do
set ruta [file dirname [file normalize [info script]]]
cd $ruta
if {![file exists work]} {vlib work}
vlog -sv ../interfaz_fpga.v ../semaforo_moore.v tb_semaforo_moore.v
vsim -onfinish stop -voptargs=+acc work.tb_semaforo_moore
view wave
add wave -radix binary sim:/tb_semaforo_moore/clk
add wave -radix binary sim:/tb_semaforo_moore/reset
add wave -radix binary sim:/tb_semaforo_moore/T
add wave -radix unsigned sim:/tb_semaforo_moore/estado
add wave -radix unsigned sim:/tb_semaforo_moore/dut/siguiente
add wave -radix binary sim:/tb_semaforo_moore/Y
add wave -radix binary sim:/tb_semaforo_moore/V
add wave -radix binary sim:/tb_semaforo_moore/A
add wave -radix binary sim:/tb_semaforo_moore/R
run -all
wave zoom full
