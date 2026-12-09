module semaforo_peatonal #(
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
    reg [3:0] segundos=0;

    localparam VERDE=2'd0, AMARILLO=2'd1, CRUCE=2'd2, ROJO_TOTAL=2'd3;
    reg [1:0] estado=VERDE, siguiente;

    always @(posedge clk) begin
        if (reset) estado<=VERDE;
        else estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        case (estado)
            VERDE: begin
                if (pulsar) siguiente=AMARILLO;
            end
            AMARILLO: begin
                if (tick && segundos==4'd5) siguiente=CRUCE;
            end
            CRUCE: begin
                if (tick && segundos==4'd8) siguiente=ROJO_TOTAL;
            end
            ROJO_TOTAL: begin
                if (tick && segundos==4'd3) siguiente=VERDE;
            end
            default: siguiente=VERDE;
        endcase
    end

    reg [1:0] estado_anterior=VERDE;
    assign cambio_estado=(estado!=estado_anterior);
    always @(posedge clk)
        if (reset) estado_anterior<=VERDE;
        else estado_anterior<=estado;
    always @(posedge clk) begin
        if (reset || estado!=siguiente) segundos<=0;
        else if (tick && estado!=VERDE) segundos<=segundos+1'b1;
    end
    wire verde=(estado==VERDE);
    wire amarillo=(estado==AMARILLO);
    wire rojo=(estado==CRUCE || estado==ROJO_TOTAL);
    wire caminar=(estado==CRUCE);

    panel_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk,{rojo,amarillo,verde,caminar},{3'b000,estado},5'd16,5'd16,{1'b0,segundos},4'b0000,seg,dig,led_n,beep
    );
endmodule
