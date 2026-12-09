module cruce_ferroviario #(
    parameter integer DEBOUNCE_CYCLES=1000000,
    parameter integer LONG_CYCLES=50000000,
    parameter integer SCAN_CYCLES=50000,
    parameter integer SEGUNDO_CYCLES=50000000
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
    wire cambio_estado;
    wire tick;
    generador_tick #(.CICLOS(SEGUNDO_CYCLES)) reloj_tick(clk,1'b1,reset || cambio_estado,tick);
    wire tren=dip[0] || dip[1];

    localparam LIBRE=2'd0, CIERRE=2'd1, CERRADA=2'd2;
    reg [1:0] estado=LIBRE, siguiente;

    always @(posedge clk) begin
        if (reset) estado<=LIBRE;
        else estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        case (estado)
            LIBRE: begin
                if (tren) siguiente=CIERRE;
            end
            CIERRE: begin
                if (!tren) siguiente=LIBRE;
                else if (tick) siguiente=CERRADA;
            end
            CERRADA: begin
                if (!tren) siguiente=LIBRE;
            end
            default: siguiente=LIBRE;
        endcase
    end

    reg [1:0] estado_anterior=LIBRE;
    assign cambio_estado=(estado!=estado_anterior);
    always @(posedge clk)
        if (reset) estado_anterior<=LIBRE;
        else estado_anterior<=estado;
    wire libre=!tren;
    wire abajo=(estado==CIERRE || estado==CERRADA);
    wire aviso=(estado!=LIBRE);
    reg destello=0;
    always @(posedge clk) begin
        if (reset || siguiente==LIBRE) destello<=0;
        else if (estado!=siguiente) destello<=1;
        else if (tick) destello<=~destello;
    end

    panel_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
    clk,{libre,aviso && destello,abajo,tren},
    {3'b000,estado},5'd16,
    {4'b0000,dip[1]},{4'b0000,dip[0]},
    4'b0000,seg,dig,led_n,beep
);
endmodule
