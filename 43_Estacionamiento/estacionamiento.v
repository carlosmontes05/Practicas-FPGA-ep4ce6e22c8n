module estacionamiento #(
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
    reg [2:0] ocupados=0;

    localparam REPOSO=2'd0, ABRIR_ENT=2'd1, ABRIR_SAL=2'd2, LLENO=2'd3;
    reg [1:0] estado=REPOSO, siguiente;

    always @(posedge clk) begin
        if (reset) estado<=REPOSO;
        else estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        case (estado)
            REPOSO: begin
                if (pulsar && dip[1] && ocupados>0) siguiente=ABRIR_SAL;
                else if (pulsar && dip[0] && ocupados<4) siguiente=ABRIR_ENT;
                else if (pulsar && dip[0] && ocupados==4) siguiente=LLENO;
            end
            ABRIR_ENT: begin
                if (tick) siguiente=REPOSO;
            end
            ABRIR_SAL: begin
                if (tick) siguiente=REPOSO;
            end
            LLENO: begin
                if (tick) siguiente=REPOSO;
            end
            default: siguiente=REPOSO;
        endcase
    end

    reg [1:0] estado_anterior=REPOSO;
    assign cambio_estado=(estado!=estado_anterior);
    always @(posedge clk)
        if (reset) estado_anterior<=REPOSO;
        else estado_anterior<=estado;
    always @(posedge clk) begin
        if (reset) ocupados<=0;
        else if (estado==REPOSO && siguiente==ABRIR_ENT)
            ocupados<=ocupados+1'b1;
        else if (estado==REPOSO && siguiente==ABRIR_SAL)
            ocupados<=ocupados-1'b1;
    end
    wire [2:0] libres=3'd4-ocupados;
    wire barrera=(estado==ABRIR_ENT || estado==ABRIR_SAL);
    wire lleno=(ocupados==4);

    panel_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk,{lleno,estado==ABRIR_ENT,estado==ABRIR_SAL,barrera},{2'b00,ocupados},5'd16,{2'b00,libres},{3'b000,estado},4'b0000,seg,dig,led_n,beep
    );
endmodule
