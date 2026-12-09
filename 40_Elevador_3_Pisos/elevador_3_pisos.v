module elevador_3_pisos #(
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
    reg [1:0] piso=1, objetivo=1;
    wire valido=(dip[1:0]!=2'b11);
    wire [1:0] solicitado=dip[1:0]+2'd1;

    localparam REPOSO=2'd0, SUBE=2'd1, BAJA=2'd2, PUERTA=2'd3;
    reg [1:0] estado=REPOSO, siguiente;

    always @(posedge clk) begin
        if (reset) estado<=REPOSO;
        else estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        case (estado)
            REPOSO: begin
                if (pulsar && valido && solicitado>piso) siguiente=SUBE;
                else if (pulsar && valido && solicitado<piso) siguiente=BAJA;
                else if (pulsar && valido && solicitado==piso) siguiente=PUERTA;
            end
            SUBE: begin
                if (tick && piso+2'd1==objetivo) siguiente=PUERTA;
            end
            BAJA: begin
                if (tick && piso-2'd1==objetivo) siguiente=PUERTA;
            end
            PUERTA: begin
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
        if (reset) begin
            piso<=1;
            objetivo<=1;
        end else begin
            if (estado==REPOSO && pulsar && valido) objetivo<=solicitado;
            if (tick && estado==SUBE) piso<=piso+2'd1;
            if (tick && estado==BAJA) piso<=piso-2'd1;
        end
    end
    wire subir=(estado==SUBE);
    wire bajar=(estado==BAJA);
    wire puerta=(estado==PUERTA);

    panel_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk,{estado==REPOSO,subir,bajar,puerta},{3'b000,piso},{3'b000,objetivo},5'd16,{3'b000,estado},4'b0000,seg,dig,led_n,beep
    );
endmodule
