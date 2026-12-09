module multiplexor_4bits #(
    parameter integer DEBOUNCE_CYCLES = 1000000,
    parameter integer LONG_CYCLES = 50000000,
    parameter integer SCAN_CYCLES = 50000
)(
    input wire clk, btn_n,
    input wire [3:0] sw_n,
    output wire [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    wire [3:0] dip;
    wire enter, borrar;
    entradas_fpga #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES), .LONG_CYCLES(LONG_CYCLES)) entradas(
        clk, btn_n, sw_n, dip, enter, borrar
    );

    reg [3:0] dato0 = 0;
    reg [3:0] dato1 = 0;
    reg [3:0] dato2 = 0;
    reg [3:0] dato3 = 0;
    reg [1:0] direccion = 0;

    always @(posedge clk) begin
        if (borrar) begin
            dato0 <= 0;
            dato1 <= 0;
            dato2 <= 0;
            dato3 <= 0;
            direccion <= 0;
        end else if (enter) begin
            if (direccion == 2'd0) dato0 <= dip;
            if (direccion == 2'd1) dato1 <= dip;
            if (direccion == 2'd2) dato2 <= dip;
            if (direccion == 2'd3) dato3 <= dip;
            direccion <= direccion + 2'd1;
        end
    end

    wire [1:0] seleccion = dip[1:0];
    wire [3:0] y = (seleccion == 2'd0) ? dato0 :
                   (seleccion == 2'd1) ? dato1 :
                   (seleccion == 2'd2) ? dato2 : dato3;

    salidas_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(clk, direccion, y, seg, dig, led_n, beep);
endmodule
