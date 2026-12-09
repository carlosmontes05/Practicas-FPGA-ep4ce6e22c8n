module decodificador_2a4 #(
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
    wire y0 = ~a & ~b;
    wire y1 = ~a &  b;
    wire y2 =  a & ~b;
    wire y3 =  a &  b;

    salidas_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(clk, dip[1:0], y0, y1, y2, y3, seg, dig, led_n, beep);
endmodule
