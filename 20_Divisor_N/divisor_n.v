module divisor_n #(
    parameter integer DEBOUNCE_CYCLES = 1000000,
    parameter integer DIV_BITS = 26,
    parameter integer SCAN_CYCLES = 50000
)(
    input wire clk, btn_n,
    input wire [3:0] sw_n,
    output wire [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    wire presionado;
    entradas_fpga #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)) entradas(clk, btn_n, presionado);

    reg [DIV_BITS-1:0] cuenta = 0;
    wire clk_div = cuenta[DIV_BITS-1];

    always @(posedge clk) begin
        if (presionado)
            cuenta <= 0;
        else
            cuenta <= cuenta + 1'b1;
    end

    salidas_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(clk, clk_div, seg, dig, led_n, beep);
endmodule
