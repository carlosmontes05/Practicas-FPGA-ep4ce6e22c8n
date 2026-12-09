module cronometro_digital #(
    parameter integer DEBOUNCE_CYCLES=1000000,
    parameter integer LONG_CYCLES=50000000,
    parameter integer SCAN_CYCLES=50000,
    parameter integer CENTISEG_CYCLES=500000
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

    localparam PARADO=2'd0, MARCHA=2'd1, PAUSA=2'd2;
    reg [1:0] estado=PARADO, siguiente;

    always @(posedge clk) begin
        if (reset) estado<=PARADO;
        else estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        case (estado)
            PARADO: begin
                if (pulsar) siguiente=MARCHA;
            end
            MARCHA: begin
                if (pulsar) siguiente=PAUSA;
            end
            PAUSA: begin
                if (pulsar) siguiente=MARCHA;
            end
            default: siguiente=PARADO;
        endcase
    end

    wire tick_cs;
    generador_tick #(.CICLOS(CENTISEG_CYCLES)) reloj_tick_cs(clk,estado==MARCHA,reset,tick_cs);
    reg [13:0] cuenta=0;
    always @(posedge clk) begin
        if (reset) cuenta<=0;
        else if (tick_cs && cuenta<14'd9999) cuenta<=cuenta+1'b1;
    end

    panel_decimal #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk,cuenta,{1'b0,estado==PARADO,estado==PAUSA,estado==MARCHA},4'b0100,seg,dig,led_n,beep
    );
endmodule
