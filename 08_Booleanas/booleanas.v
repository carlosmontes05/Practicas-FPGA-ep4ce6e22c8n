module booleanas #(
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

    wire a = dip[2];
    wire b = dip[1];
    wire c = dip[0];
    wire f = (a & b) | (a & ~b) | (~a & c);
    wire g = a | c;

    salidas_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(clk, a, b, c, f, g, seg, dig, led_n, beep);
endmodule
