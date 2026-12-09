module comparador_4bits #(
    parameter integer DEBOUNCE_CYCLES = 1000000,
    parameter integer SCAN_CYCLES = 50000
)(
    input wire clk, btn_n,
    input wire [3:0] sw_n,
    output wire [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    wire [3:0] dip;
    wire enter;
    entradas_fpga #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)) entradas(clk, btn_n, sw_n, dip, enter);

    reg [3:0] a = 0;
    wire [3:0] b = dip;

    always @(posedge clk) begin
        if (enter)
            a <= dip;
    end

    wire mayor = (a > b);
    wire igual = (a == b);
    wire menor = (a < b);

    salidas_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(clk, a, b, mayor, igual, menor, seg, dig, led_n, beep);
endmodule
