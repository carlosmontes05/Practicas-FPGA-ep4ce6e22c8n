module lavadora_automatica #(
    parameter integer DEBOUNCE_CYCLES=1000000,
    parameter integer LONG_CYCLES=50000000,
    parameter integer SCAN_CYCLES=50000,
    parameter integer SEGUNDO_CYCLES=50000000,
    parameter integer TIEMPO_LLENADO=3,
    parameter integer TIEMPO_LAVADO=6,
    parameter integer TIEMPO_ENJUAGUE=4,
    parameter integer TIEMPO_DRENAJE=3,
    parameter integer TIEMPO_CENTRIFUGADO=5,
    parameter integer BUZZER_SEMIPERIODO=12500
)(
    input wire clk,btn_n,
    input wire [3:0] sw_n,
    output wire [7:0] seg,
    output wire [3:0] dig,led_n,
    output wire beep
);
    wire [3:0] dip;
    wire pulsar,corto,largo;
    entradas_fpga #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES),.LONG_CYCLES(LONG_CYCLES))
        entradas(clk,btn_n,sw_n,dip,pulsar,corto,largo);

    wire reset=dip[3];
    wire tick;
    localparam REPOSO=3'd0, LLENAR=3'd1, LAVAR=3'd2,
               ENJUAGAR=3'd3, DRENAR=3'd4, CENTRIFUGAR=3'd5, FIN=3'd6;
    reg [2:0] estado=REPOSO, siguiente;
    reg [31:0] segundos=0;
    reg destello=0;

    generador_tick #(.CICLOS(SEGUNDO_CYCLES))
        divisor(clk, estado!=REPOSO, reset, tick);

    always @(posedge clk) begin
        if (reset) estado<=REPOSO;
        else estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        case (estado)
            REPOSO: begin
                if (pulsar && dip==4'b0001) siguiente=LLENAR;
            end
            LLENAR: begin
                if (tick && segundos==TIEMPO_LLENADO-1) siguiente=LAVAR;
            end
            LAVAR: begin
                if (tick && segundos==TIEMPO_LAVADO-1) siguiente=ENJUAGAR;
            end
            ENJUAGAR: begin
                if (tick && segundos==TIEMPO_ENJUAGUE-1) siguiente=DRENAR;
            end
            DRENAR: begin
                if (tick && segundos==TIEMPO_DRENAJE-1) siguiente=CENTRIFUGAR;
            end
            CENTRIFUGAR: begin
                if (tick && segundos==TIEMPO_CENTRIFUGADO-1) siguiente=FIN;
            end
            FIN: begin
                if (pulsar) siguiente=REPOSO;
            end
            default: siguiente=REPOSO;
        endcase
    end

    always @(posedge clk) begin
        if (reset || estado!=siguiente || estado==REPOSO || estado==FIN)
            segundos<=0;
        else if (tick) segundos<=segundos+1'b1;
    end

    always @(posedge clk) begin
        if (reset || siguiente!=FIN) destello<=0;
        else if (estado!=FIN) destello<=1;
        else if (tick) destello<=~destello;
    end

    wire led1=(estado==LLENAR);
    wire led2=(estado==LAVAR);
    wire led3=(estado==ENJUAGAR || estado==CENTRIFUGAR);
    wire led4=(estado==DRENAR || estado==CENTRIFUGAR);
    wire [3:0] leds=(estado==FIN) ? {4{destello}} : {led1,led2,led3,led4};

    wire alarma=(estado==FIN && destello);
    buzzer_fpga #(.SEMIPERIODO(BUZZER_SEMIPERIODO))
        alarma_final(clk, alarma, beep);

    wire beep_panel;
    wire [4:0] decenas=segundos/10;
    wire [4:0] unidades=segundos%10;
    panel_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk,leds,{2'b00,estado},5'd16,
        (segundos>=10 ? decenas : 5'd16),unidades,
        4'b0000,seg,dig,led_n,beep_panel
    );
endmodule
