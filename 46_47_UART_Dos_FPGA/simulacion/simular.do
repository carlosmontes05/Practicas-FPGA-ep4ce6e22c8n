set ruta [file dirname [file normalize [info script]]]
cd $ruta
if {![file exists work]} {vlib work}
vlog -sv ../46_UART_Transmisor/interfaz_fpga.v ../46_UART_Transmisor/comunicacion_serial.v ../46_UART_Transmisor/uart_transmisor.v ../47_UART_Receptor/comunicacion_serial.v ../47_UART_Receptor/uart_receptor.v tb_uart_dos_fpga.v
vsim -onfinish stop -voptargs=+acc work.tb_uart_dos_fpga
view wave
add wave -radix binary sim:/tb_uart_dos_fpga/enlace
add wave -radix unsigned sim:/tb_uart_dos_fpga/tx_board/estado
add wave -radix hexadecimal sim:/tb_uart_dos_fpga/tx_board/enviado
add wave -radix unsigned sim:/tb_uart_dos_fpga/rx_board/estado
add wave -radix hexadecimal sim:/tb_uart_dos_fpga/rx_board/recibido
add wave -radix binary sim:/tb_uart_dos_fpga/rx_board/valido
add wave -radix binary sim:/tb_uart_dos_fpga/rx_board/error_rx
run -all
wave zoom full
