module restador_c2 #(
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
    wire [3:0] dato;
    wire enter, borrar;
    entradas_fpga #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES), .LONG_CYCLES(LONG_CYCLES)) entradas(
        clk, btn_n, sw_n, dato, enter, borrar
    );

    reg [4:0] registro_1 = 0;
    reg [4:0] registro_2 = 0;

    wire resultado_listo = registro_2[4];

    always @(posedge clk) begin
        if (borrar || (enter && resultado_listo)) begin
            registro_1 <= 0;
            registro_2 <= 0;
        end else if (enter) begin
            registro_2 <= registro_1;
            registro_1 <= {1'b1, dato};
        end
    end

    wire [3:0] a = registro_2[3:0];
    wire [3:0] b = registro_1[3:0];
    wire [4:0] complemento = ~{1'b0, b} + 5'd1;
    wire [4:0] resultado = {1'b0, a} + complemento;

    salidas_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk, resultado_listo, resultado, dato, seg, dig, led_n, beep
    );
endmodule
