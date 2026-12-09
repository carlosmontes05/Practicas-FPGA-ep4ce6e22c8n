module semaforo_mealy #(
    parameter integer DEBOUNCE_CYCLES = 1000000,
    parameter integer LONG_CYCLES = 50000000,
    parameter integer SCAN_CYCLES = 50000,
    parameter integer SEGUNDO_CYCLES = 50000000,
    parameter integer TIEMPO_VERDE = 5,
    parameter integer TIEMPO_AMARILLO = 2,
    parameter integer TIEMPO_ROJO = 5
)(
    input wire clk, btn_n,
    input wire [3:0] sw_n,
    output wire [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    wire [3:0] dip;
    wire pulsar, corto, largo;

    entradas_fpga #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES), .LONG_CYCLES(LONG_CYCLES))
        entradas(clk, btn_n, sw_n, dip, pulsar, corto, largo);

    wire reset = dip[3];

    wire T, tick_segundo;
    wire [31:0] restantes;
    wire [1:0] estado;
    wire [2:0] Y;

    temporizador_semaforo #(
        .SEGUNDO_CYCLES(SEGUNDO_CYCLES),
        .TIEMPO_VERDE(TIEMPO_VERDE),
        .TIEMPO_AMARILLO(TIEMPO_AMARILLO),
        .TIEMPO_ROJO(TIEMPO_ROJO)
    ) tiempo(clk, reset, estado, tick_segundo, T, restantes);

    fsm_semaforo_mealy circuito(clk, reset, 1'b1, T, estado, Y);

    wire [4:0] decenas = restantes / 10;
    wire [4:0] unidades = restantes % 10;
    wire [4:0] d2 = (restantes >= 10) ? decenas : unidades;
    wire [4:0] d1 = (restantes >= 10) ? unidades : 5'd16;

    panel_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk, {1'b0,Y[2],Y[1],Y[0]},
        5'd16, d2, d1, {2'b0,Y},
        4'd0, seg, dig, led_n, beep
    );
endmodule

module fsm_semaforo_mealy(
    input wire clk, reset, muestrear, T,
    output reg [1:0] estado = 2'd0,
    output reg [2:0] Y
);
    localparam S0=2'd0, S1=2'd1, S2=2'd2;
    reg [1:0] siguiente;

    always @(posedge clk) begin
        if (reset) estado <= S0;
        else if (muestrear) estado <= siguiente;
    end

    always @(*) begin
        siguiente = S0;
        case (estado)
            S0: siguiente = T ? S1 : S0;
            S1: siguiente = T ? S2 : S1;
            S2: siguiente = T ? S0 : S2;
            default: siguiente = S0;
        endcase
    end

    always @(*) begin
        case (siguiente)
            S0: Y = 3'b100;
            S1: Y = 3'b010;
            S2: Y = 3'b001;
            default: Y = 3'b100;
        endcase
    end
endmodule

