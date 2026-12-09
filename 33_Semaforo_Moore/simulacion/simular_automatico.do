# Ejecutar en ModelSim: do simular_automatico.do
set ruta [file dirname [file normalize [info script]]]
cd $ruta
if {![file exists work]} {vlib work}
vlog -sv ../interfaz_fpga.v ../semaforo_moore.v tb_semaforo_moore_automatico.v
vsim -onfinish stop -voptargs=+acc work.tb_semaforo_moore_automatico
view wave
add wave -radix binary sim:/tb_semaforo_moore_automatico/clk
add wave -radix binary sim:/tb_semaforo_moore_automatico/dut/reset
add wave -radix binary sim:/tb_semaforo_moore_automatico/dut/tick_segundo
add wave -radix binary sim:/tb_semaforo_moore_automatico/dut/T
add wave -radix unsigned sim:/tb_semaforo_moore_automatico/dut/estado
add wave -radix unsigned sim:/tb_semaforo_moore_automatico/dut/restantes
add wave -radix binary sim:/tb_semaforo_moore_automatico/dut/Y
add wave -radix binary sim:/tb_semaforo_moore_automatico/led_n
run -all
wave zoom full
