module double_dabble #(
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

    reg [3:0] capturado = 0;
    reg [11:0] trabajo = 0;
    reg [3:0] pendientes = 0;
    reg [3:0] decenas = 0;
    reg [3:0] unidades = 0;

    wire [3:0] ajuste_d = (trabajo[11:8] >= 4'd5) ?
                         trabajo[11:8] + 4'd3 : trabajo[11:8];
    wire [3:0] ajuste_u = (trabajo[7:4] >= 4'd5) ?
                         trabajo[7:4] + 4'd3 : trabajo[7:4];
    wire [11:0] ajustado = {ajuste_d, ajuste_u, trabajo[3:0]};
    wire [11:0] desplazado = {ajustado[10:0], 1'b0};

    always @(posedge clk) begin
        if (enter && pendientes == 4'b0000) begin
            capturado <= dip;
            trabajo <= {8'b00000000, dip};
            pendientes <= 4'b1111;
        end else if (|pendientes) begin
            trabajo <= desplazado;
            pendientes <= {1'b0, pendientes[3:1]};
            if (pendientes == 4'b0001) begin
                decenas <= desplazado[11:8];
                unidades <= desplazado[7:4];
            end
        end
    end

    salidas_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(clk, capturado, decenas, unidades, seg, dig, led_n, beep);
endmodule
