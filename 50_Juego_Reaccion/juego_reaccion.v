module juego_reaccion #(
    parameter integer DEBOUNCE_CYCLES=1000000,
    parameter integer LONG_CYCLES=50000000,
    parameter integer SCAN_CYCLES=50000,
    parameter integer MILISEG_CYCLES=50000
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
    wire tick_ms;
    generador_tick #(.CICLOS(MILISEG_CYCLES)) reloj_tick_ms(clk,1'b1,reset,tick_ms);
    reg [15:0] lfsr=16'hACE1;
    reg [11:0] espera_restante=0;
    reg [13:0] reaccion=0;
    wire [15:0] lfsr_sig={lfsr[14:0],lfsr[15]^lfsr[13]^lfsr[12]^lfsr[10]};

    localparam LISTO=3'd0, ESPERA=3'd1, SENAL=3'd2, RESULTADO=3'd3, FALSO=3'd4, AGOTADO=3'd5;
    reg [2:0] estado=LISTO, siguiente;

    always @(posedge clk) begin
        if (reset) estado<=LISTO;
        else estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        case (estado)
            LISTO: begin
                if (pulsar) siguiente=ESPERA;
            end
            ESPERA: begin
                if (pulsar) siguiente=FALSO;
                else if (tick_ms && espera_restante==1) siguiente=SENAL;
            end
            SENAL: begin
                if (pulsar) siguiente=RESULTADO;
                else if (tick_ms && reaccion==14'd9999) siguiente=AGOTADO;
            end
            RESULTADO: begin
                if (pulsar) siguiente=LISTO;
            end
            FALSO: begin
                if (pulsar) siguiente=LISTO;
            end
            AGOTADO: begin
                if (pulsar) siguiente=LISTO;
            end
            default: siguiente=LISTO;
        endcase
    end

    always @(posedge clk) begin
        if (reset) begin
            lfsr<=16'hACE1;
            espera_restante<=0;
            reaccion<=0;
        end else begin
            lfsr<=lfsr_sig;
            if (estado==LISTO && pulsar) begin
                espera_restante<=12'd1000+{1'b0,lfsr[10:0]};
                reaccion<=0;
            end else if (estado==ESPERA && tick_ms && espera_restante!=0)
                espera_restante<=espera_restante-1'b1;
            if (estado==SENAL && tick_ms && !pulsar && reaccion<14'd9999)
                reaccion<=reaccion+1'b1;
        end
    end
    wire [13:0] mostrado=(estado==SENAL || estado==RESULTADO || estado==AGOTADO)?
                         reaccion:14'd0;

    panel_decimal #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk,mostrado,{estado==FALSO || estado==AGOTADO,estado==RESULTADO,estado==ESPERA,estado==SENAL},4'b0000,seg,dig,led_n,beep
    );
endmodule
