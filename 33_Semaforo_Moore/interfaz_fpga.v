module entradas_fpga #(
    parameter integer DEBOUNCE_CYCLES=1000000,
    parameter integer LONG_CYCLES=50000000
)(
    input wire clk, btn_n,
    input wire [3:0] sw_n,
    output wire [3:0] dip,
    output reg pulsar=0, corto=0, largo=0
);
    reg [3:0] sw_meta=4'hF, sw_sync=4'hF;
    reg meta=1, sincronizado=1, estable=1;
    reg [31:0] filtro=0, duracion=0;
    assign dip=~{sw_sync[0],sw_sync[1],sw_sync[2],sw_sync[3]};
    always @(posedge clk) begin
        sw_meta<=sw_n;
        sw_sync<=sw_meta;
        meta<=btn_n;
        sincronizado<=meta;
        pulsar<=0; corto<=0; largo<=0;
        if (!estable && duracion<LONG_CYCLES)
            duracion<=duracion+1'b1;
        if (sincronizado==estable)
            filtro<=0;
        else if (filtro>=DEBOUNCE_CYCLES-1) begin
            filtro<=0;
            estable<=sincronizado;
            if (!sincronizado) begin
                pulsar<=1;
                duracion<=0;
            end else begin
                if (duracion>=LONG_CYCLES) largo<=1;
                else corto<=1;
                duracion<=0;
            end
        end else filtro<=filtro+1'b1;
    end
endmodule

module generador_tick #(parameter integer CICLOS=50000)(
    input wire clk, habilitar, reiniciar,
    output wire tick
);
    reg [31:0] contador=0;
    assign tick=habilitar && !reiniciar && (contador>=CICLOS-1);
    always @(posedge clk)
        if (reiniciar || !habilitar || tick) contador<=0;
        else contador<=contador+1'b1;
endmodule

module panel_fpga #(parameter integer SCAN_CYCLES=50000)(
    input wire clk,
    input wire [3:0] leds,
    input wire [4:0] d3,d2,d1,d0,
    input wire [3:0] puntos,
    output reg [7:0] seg,
    output wire [3:0] dig,led_n,
    output wire beep
);
    wire tick;
    reg [1:0] pos=0;
    wire [4:0] simbolo=(pos==0)?d3:(pos==1)?d2:(pos==2)?d1:d0;
    generador_tick #(.CICLOS(SCAN_CYCLES)) scan(clk,1'b1,1'b0,tick);
    always @(posedge clk)
        if (tick) pos<=pos+2'd1;
    assign dig=~(4'b1000>>pos);
    assign led_n=~leds;
    assign beep=1'b1;
    always @(*) begin
        case(simbolo)
            0:seg=8'hC0; 1:seg=8'hF9; 2:seg=8'hA4; 3:seg=8'hB0;
            4:seg=8'h99; 5:seg=8'h92; 6:seg=8'h82; 7:seg=8'hF8;
            8:seg=8'h80; 9:seg=8'h90; 10:seg=8'h88; 11:seg=8'h83;
            12:seg=8'hC6; 13:seg=8'hA1; 14:seg=8'h86; 15:seg=8'h8E;
            17:seg=8'hBF; 18:seg=8'h8C; 19:seg=8'hC0;
            default:seg=8'hFF;
        endcase
        seg[7]=~puntos[3-pos];
    end
endmodule

module temporizador_semaforo #(
    parameter integer SEGUNDO_CYCLES = 50000000,
    parameter integer TIEMPO_VERDE = 5,
    parameter integer TIEMPO_AMARILLO = 2,
    parameter integer TIEMPO_ROJO = 5
)(
    input wire clk, reset,
    input wire [1:0] estado,
    output wire tick_segundo, T,
    output wire [31:0] restantes
);
    reg [31:0] segundos = 0;
    wire [31:0] duracion = (estado == 2'd0) ? TIEMPO_VERDE :
                          (estado == 2'd1) ? TIEMPO_AMARILLO : TIEMPO_ROJO;

    generador_tick #(.CICLOS(SEGUNDO_CYCLES))
        divisor_frecuencia(clk, 1'b1, reset, tick_segundo);

    assign T = tick_segundo && (segundos == duracion - 1);
    assign restantes = duracion - segundos;

    always @(posedge clk) begin
        if (reset || T) segundos <= 0;
        else if (tick_segundo) segundos <= segundos + 1'b1;
    end
endmodule
