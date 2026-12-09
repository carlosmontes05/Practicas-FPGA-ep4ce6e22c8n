module demultiplexor_4bits #(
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

    reg [3:0] dato = 0;

    always @(posedge clk) begin
        if (enter)
            dato <= dip;
    end

    wire [1:0] seleccion = dip[1:0];
    wire [3:0] y0 = (seleccion == 2'd0) ? dato : 4'd0;
    wire [3:0] y1 = (seleccion == 2'd1) ? dato : 4'd0;
    wire [3:0] y2 = (seleccion == 2'd2) ? dato : 4'd0;
    wire [3:0] y3 = (seleccion == 2'd3) ? dato : 4'd0;

    salidas_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(clk, seleccion, y0, y1, y2, y3, seg, dig, led_n, beep);
endmodule
