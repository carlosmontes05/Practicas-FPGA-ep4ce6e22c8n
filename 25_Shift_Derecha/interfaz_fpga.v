module entradas_fpga #(
    parameter integer DEBOUNCE_CYCLES = 1000000,
    parameter integer LONG_CYCLES = 50000000
)(
    input wire clk,
    input wire btn_n,
    input wire [3:0] sw_n,
    output wire [3:0] dip,
    output wire corto,
    output wire largo
);
    reg [3:0] sw_meta = 4'hF;
    reg [3:0] sw_sync = 4'hF;
    assign dip = ~{sw_sync[0], sw_sync[1], sw_sync[2], sw_sync[3]};

    always @(posedge clk) begin
        sw_meta <= sw_n;
        sw_sync <= sw_meta;
    end

    boton_enter #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES), .LONG_CYCLES(LONG_CYCLES)) boton(clk, btn_n, corto, largo);
endmodule

module salidas_fpga #(
    parameter integer SCAN_CYCLES = 50000
)(
    input wire clk,
    input wire [3:0] Q,
    output wire [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    assign beep = 1'b1;
    wire [4:0] d3, d2, d1, d0;
    wire [3:0] leds;
    assign led_n = ~leds;
    wire scan_tick;

    generador_tick #(.CICLOS(SCAN_CYCLES)) scan(clk, 1'b1, 1'b0, scan_tick);

    assign leds = Q;
    assign d3 = {4'b0000, Q[3]};
    assign d2 = {4'b0000, Q[2]};
    assign d1 = {4'b0000, Q[1]};
    assign d0 = {4'b0000, Q[0]};

    pantalla_4dig pantalla(
        clk, scan_tick, d3, d2, d1, d0, seg, dig
    );
endmodule

module boton_enter #(
    parameter integer DEBOUNCE_CYCLES = 1000000,
    parameter integer LONG_CYCLES = 50000000
)(
    input wire clk,
    input wire btn_n,
    output reg corto = 1'b0,
    output reg largo = 1'b0
);
    reg meta = 1'b1;
    reg sync = 1'b1;
    reg estable = 1'b1;
    reg [31:0] filtro = 0;
    reg [31:0] duracion = 0;

    always @(posedge clk) begin
        meta <= btn_n;
        sync <= meta;

        corto <= 1'b0;
        largo <= 1'b0;

        if (!estable && duracion < LONG_CYCLES)
            duracion <= duracion + 1'b1;

        if (sync == estable) begin
            filtro <= 0;
        end else if (filtro == DEBOUNCE_CYCLES - 1) begin
            filtro <= 0;
            estable <= sync;

            if (!sync) begin
                duracion <= 0;
            end else begin
                if (duracion >= LONG_CYCLES)
                    largo <= 1'b1;
                else
                    corto <= 1'b1;
                duracion <= 0;
            end

        end else begin
            filtro <= filtro + 1'b1;
        end
    end
endmodule

module generador_tick #(
    parameter integer CICLOS = 50000
)(
    input wire clk,
    input wire habilitar,
    input wire reiniciar,
    output wire tick
);
    reg [31:0] contador = 0;

    assign tick = habilitar && !reiniciar &&
                  (contador == CICLOS - 1);

    always @(posedge clk) begin
        if (reiniciar || !habilitar || tick)
            contador <= 0;
        else
            contador <= contador + 1'b1;
    end
endmodule

module pantalla_4dig(
    input wire clk,
    input wire tick,
    input wire [4:0] d3, d2, d1, d0,
    output wire [7:0] seg,
    output wire [3:0] dig
);
    reg [1:0] posicion = 0;
    wire [4:0] numero;

    always @(posedge clk) begin
        if (tick)
            posicion <= posicion + 2'd1;
    end

    assign dig = ~(4'b1000 >> posicion);
    assign numero = (posicion == 2'd0) ? d3 :
                    (posicion == 2'd1) ? d2 :
                    (posicion == 2'd2) ? d1 : d0;

    decodificador_7seg decodificador(numero, seg);
endmodule

module decodificador_7seg(
    input wire [4:0] numero,
    output reg [7:0] seg
);
    always @(*) begin
        case (numero)
            5'd0 : seg = 8'hC0;
            5'd1 : seg = 8'hF9;
            default: seg = 8'hFF;
        endcase
    end
endmodule
