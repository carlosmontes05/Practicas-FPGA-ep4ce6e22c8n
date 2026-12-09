module contador_reset_paro #(
    parameter integer DEBOUNCE_CYCLES = 1000000,
    parameter integer SLOW_CYCLES = 50000000,
    parameter integer SCAN_CYCLES = 50000
)(
    input wire clk, btn_n,
    input wire [3:0] sw_n,
    output wire [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    wire [3:0] dip;
    wire presionado;
    entradas_fpga #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)) entradas(clk, btn_n, sw_n, dip, presionado);

    reg [3:0] cuenta = 4'd0;
    wire tick_lento;

    generador_tick #(.CICLOS(SLOW_CYCLES)) lento(
        clk, dip[0], presionado, tick_lento
    );

    always @(posedge clk) begin
        if (presionado)
            cuenta <= 4'd0;
        else if (tick_lento)
            cuenta <= (cuenta == 4'd9) ? 4'd0 : cuenta + 1'b1;
    end

    salidas_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(clk, cuenta, seg, dig, led_n, beep);
endmodule
