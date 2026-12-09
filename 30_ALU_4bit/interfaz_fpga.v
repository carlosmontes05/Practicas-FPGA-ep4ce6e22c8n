module entradas_fpga #(
    parameter integer CAPTURA_TICKS = 12500000
)(
    input wire clk,
    input wire btn_n,
    input wire [3:0] sw_n,
    output wire [3:0] dip,
    output wire confirmar
);
    reg [3:0] sw_meta = 4'hF;
    reg [3:0] sw_sync = 4'hF;
    assign dip = ~{sw_sync[0], sw_sync[1], sw_sync[2], sw_sync[3]};

    always @(posedge clk) begin
        sw_meta <= sw_n;
        sw_sync <= sw_meta;
    end

    reg btn_meta = 1'b1;
    reg btn_sync = 1'b1;
    reg btn_anterior = 1'b1;
    wire tick_captura;
    assign confirmar = tick_captura && btn_anterior && !btn_sync;

    generador_tick #(.CICLOS(CAPTURA_TICKS)) captura(
        clk, 1'b1, 1'b0, tick_captura
    );

    always @(posedge clk) begin
        btn_meta <= btn_n;
        btn_sync <= btn_meta;
        if (tick_captura)
            btn_anterior <= btn_sync;
    end
endmodule

module salidas_fpga #(
    parameter integer SCAN_BIT = 16
)(
    input wire clk,
    input wire resultado_listo,
    input wire corrimiento,
    input wire es_logica,
    input wire [3:0] resultado_logico,
    input wire [6:0] aritmetico,
    input wire [3:0] registro_shift,
    input wire segunda_captura,
    input wire primera_captura,
    input wire [3:0] dip,
    output wire [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    assign beep = 1'b1;
    wire [4:0] d3, d2, d1, d0;
    wire [3:0] leds;
    assign led_n = ~leds;
    wire scan_tick;

    generador_tick #(.CICLOS((1 << SCAN_BIT))) scan(clk, 1'b1, 1'b0, scan_tick);

    wire [6:0] valor = es_logica ? {3'b000, resultado_logico} : aritmetico;
    wire negativo = valor[6];
    wire [6:0] magnitud = negativo ? (~valor + 7'd1) : valor;
    wire [4:0] decenas = magnitud / 7'd10;
    wire [4:0] unidades = magnitud % 7'd10;

    assign leds = (resultado_listo && es_logica) ? resultado_logico : 4'd0;

    assign d3 = resultado_listo ? (corrimiento ? {4'b0000, registro_shift[3]} : 5'd16) :
                segunda_captura ? 5'd19 :
                primera_captura ? 5'd11 : 5'd10;
    assign d2 = resultado_listo ? (corrimiento ? {4'b0000, registro_shift[2]} :
                                    (negativo ? 5'd17 : 5'd16)) :
                segunda_captura ? 5'd18 : 5'd16;
    assign d1 = resultado_listo ? (corrimiento ? {4'b0000, registro_shift[1]} : decenas) : 5'd16;
    assign d0 = resultado_listo ? (corrimiento ? {4'b0000, registro_shift[0]} : unidades) :
                segunda_captura ? {2'b00, dip[2:0]} : {1'b0, dip};

    pantalla_4dig pantalla(
        clk, scan_tick, d3, d2, d1, d0, seg, dig
    );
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
            5'd2 : seg = 8'hA4;
            5'd3 : seg = 8'hB0;
            5'd4 : seg = 8'h99;
            5'd5 : seg = 8'h92;
            5'd6 : seg = 8'h82;
            5'd7 : seg = 8'hF8;
            5'd8 : seg = 8'h80;
            5'd9 : seg = 8'h90;
            5'd10: seg = 8'h88;
            5'd11: seg = 8'h83;
            5'd12: seg = 8'hC6;
            5'd13: seg = 8'hA1;
            5'd14: seg = 8'h86;
            5'd15: seg = 8'h8E;
            5'd17: seg = 8'hBF;
            5'd18: seg = 8'h8C;
            5'd19: seg = 8'hC0;
            default: seg = 8'hFF;
        endcase
    end
endmodule
