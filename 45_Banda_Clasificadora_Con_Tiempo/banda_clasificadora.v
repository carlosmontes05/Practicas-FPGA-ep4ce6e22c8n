module banda_clasificadora #(
    parameter integer DEBOUNCE_CYCLES=1000000,
    parameter integer LONG_CYCLES=50000000,
    parameter integer SCAN_CYCLES=50000,
    parameter integer SEGUNDO_CYCLES=50000000,
    parameter integer TIEMPO_BANDA=4,
    parameter integer TIEMPO_DESVIO=2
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
    reg tipo=0;

    localparam ESPERA=3'd0, TRANSPORTAR=3'd1, DESVIO_A=3'd2, DESVIO_B=3'd3;
    reg [2:0] estado=ESPERA, siguiente;

    wire sensor1=(estado==TRANSPORTAR);
    wire sensor2=(estado==DESVIO_A || estado==DESVIO_B);
    reg [4:0] segundos_restantes=0;
    wire tick;

    generador_tick #(.CICLOS(SEGUNDO_CYCLES))
        reloj_segundos(clk,sensor1 || sensor2,reset,tick);

    wire fin_banda=sensor1 && tick && segundos_restantes==5'd1;
    wire fin_desvio=sensor2 && tick && segundos_restantes==5'd1;

    always @(posedge clk) begin
        if (reset) segundos_restantes<=0;
        else if (estado==ESPERA && pulsar)
            segundos_restantes<=TIEMPO_BANDA;
        else if (fin_banda)
            segundos_restantes<=TIEMPO_DESVIO;
        else if (fin_desvio)
            segundos_restantes<=0;
        else if (tick && segundos_restantes!=0)
            segundos_restantes<=segundos_restantes-1'b1;
    end

    always @(posedge clk) begin
        if (reset) estado<=ESPERA;
        else estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        case (estado)
            ESPERA: begin
                if (pulsar) siguiente=TRANSPORTAR;
            end
            TRANSPORTAR: begin
                if (fin_banda) siguiente=tipo ? DESVIO_B : DESVIO_A;
            end
            DESVIO_A: begin
                if (fin_desvio) siguiente=ESPERA;
            end
            DESVIO_B: begin
                if (fin_desvio) siguiente=ESPERA;
            end
            default: siguiente=ESPERA;
        endcase
    end

    always @(posedge clk) begin
        if (reset) tipo<=0;
        else if (estado==ESPERA && pulsar) tipo<=dip[1];
    end

    wire banda=sensor1;
    wire desvio_a=(estado==DESVIO_A);
    wire desvio_b=(estado==DESVIO_B);
    wire ocupado=sensor1 || sensor2;

    wire [4:0] letra_tipo=desvio_a ? 5'd10 : desvio_b ? 5'd11 : 5'd16;

    panel_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk,{banda,desvio_a,desvio_b,ocupado},
        {2'b00,estado},5'd16,letra_tipo,segundos_restantes,
        4'b0000,seg,dig,led_n,beep
    );
endmodule
