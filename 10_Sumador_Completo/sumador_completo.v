module sumador_completo #(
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
    wire cin = dip[0];
    wire s1, c1, c2, suma, cout;

    medio_sumador sumador1(a, b, s1, c1);
    medio_sumador sumador2(s1, cin, suma, c2);
    assign cout = c1 | c2;

    salidas_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(clk, a, b, cin, cout, suma, seg, dig, led_n, beep);
endmodule
