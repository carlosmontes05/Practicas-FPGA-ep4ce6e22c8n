module cerradura_digital #(
    parameter integer DEBOUNCE_CYCLES=1000000,
    parameter integer LONG_CYCLES=50000000,
    parameter integer SCAN_CYCLES=50000,
    parameter [3:0] CLAVE=4'b1011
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

    wire reset=largo;
    wire [3:0] x=dip;

    localparam CERRADO=1'b0, ABIERTO=1'b1;
    reg estado=CERRADO, siguiente;

    always @(posedge clk) begin
        if (reset) estado<=CERRADO;
        else if (corto) estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        case (estado)
            CERRADO: begin
                if (x==CLAVE) siguiente=ABIERTO;
                else siguiente=CERRADO;
            end
            ABIERTO: begin
                siguiente=CERRADO;
            end
            default: siguiente=CERRADO;
        endcase
    end

    wire abierta=(estado==ABIERTO);

    panel_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk, {1'b0,1'b0,!abierta,abierta},
        {4'b0,x[3]}, {4'b0,x[2]}, {4'b0,x[1]}, {4'b0,x[0]},
        4'b0000, seg, dig, led_n, beep
    );
endmodule
