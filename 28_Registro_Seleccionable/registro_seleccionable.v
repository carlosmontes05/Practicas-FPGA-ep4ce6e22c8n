module registro_seleccionable #(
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
    wire corto, largo;
    entradas_fpga #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES), .LONG_CYCLES(LONG_CYCLES)) entradas(
        clk, btn_n, sw_n, dip, corto, largo
    );

    reg [3:0] Q = 0;
    reg [3:0] guardado = 0;
    wire [1:0] modo = dip[3:2];

    always @(posedge clk) begin
        if (largo) begin
            guardado <= dip;
            Q <= dip;
        end else if (corto) begin
            if (modo == 2'b01)
                Q <= guardado;
            else if (modo == 2'b10)
                Q <= {dip[0], Q[3:1]};
            else if (modo == 2'b11)
                Q <= {Q[2:0], dip[0]};
        end
    end

    salidas_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(clk, Q, seg, dig, led_n, beep);
endmodule
