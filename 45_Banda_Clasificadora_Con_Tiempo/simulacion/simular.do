set ruta [file dirname [file normalize [info script]]]
cd $ruta
if {![file exists work]} {vlib work}
vlog -sv ../interfaz_fpga.v ../banda_clasificadora.v tb_banda.v
vsim -onfinish stop -voptargs=+acc work.tb_banda
view wave
add wave -radix binary sim:/tb_banda/dut/dip
add wave -radix binary sim:/tb_banda/dut/pulsar
add wave -radix unsigned sim:/tb_banda/dut/estado
add wave -radix binary sim:/tb_banda/dut/tipo
add wave -radix binary sim:/tb_banda/dut/sensor1
add wave -radix binary sim:/tb_banda/dut/sensor2
add wave -radix binary sim:/tb_banda/dut/banda
add wave -radix binary sim:/tb_banda/dut/desvio_a
add wave -radix binary sim:/tb_banda/dut/desvio_b
add wave -radix unsigned sim:/tb_banda/dut/letra_tipo
add wave -radix unsigned sim:/tb_banda/dut/segundos_restantes
run -all
wave zoom full
