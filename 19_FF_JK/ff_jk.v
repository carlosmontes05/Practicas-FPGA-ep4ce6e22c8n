module ff_jk #(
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

    reg Q = 1'b0;
    wire J = dip[2];
    wire K = dip[1];

    always @(posedge clk) begin
        if (dip[3])
            Q <= 1'b0;
        else if (enter)
            Q <= (J & ~Q) | (~K & Q);
    end

    salidas_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(clk, J, K, Q, seg, dig, led_n, beep);
endmodule
