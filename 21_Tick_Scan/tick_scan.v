module tick_scan #(
    parameter integer DEBOUNCE_CYCLES = 1000000,
    parameter integer TICKS_PER_SECOND = 1000,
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

    wire scan_tick;
    generador_tick #(.CICLOS(SCAN_CYCLES)) scan(clk, 1'b1, 1'b0, scan_tick);

    reg [31:0] subcuenta = 0;
    reg [3:0] segundos = 0;

    always @(posedge clk) begin
        if (presionado) begin
            subcuenta <= 0;
            segundos <= 0;
        end else if (scan_tick) begin
            if (subcuenta == TICKS_PER_SECOND - 1) begin
                subcuenta <= 0;
                segundos <= (segundos == 4'd9) ? 4'd0 : segundos + 1'b1;
            end else begin
                subcuenta <= subcuenta + 1'b1;
            end
        end
    end

    salidas_fpga salidas(clk, segundos, scan_tick, seg, dig, led_n, beep);
endmodule
