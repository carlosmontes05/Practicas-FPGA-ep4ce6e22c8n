module medio_sumador #(
    parameter integer SCAN_CYCLES = 50000
)(
    input wire clk, btn_n,
    input wire [3:0] sw_n,
    output wire [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    wire [3:0] dip;
    entradas_fpga entradas(clk, sw_n, dip);

    wire a = dip[1];
    wire b = dip[0];
    wire suma = a ^ b;
    wire acarreo = a & b;

    salidas_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(clk, a, b, suma, acarreo, seg, dig, led_n, beep);
endmodule
