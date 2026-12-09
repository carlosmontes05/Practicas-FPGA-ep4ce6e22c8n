module maquina_expendedora #(
    parameter integer DEBOUNCE_CYCLES=1000000,
    parameter integer LONG_CYCLES=50000000,
    parameter integer SCAN_CYCLES=50000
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
    wire [1:0] moneda=dip[1:0];

    localparam C0=3'd0, C5=3'd1, C10=3'd2, VENTA=3'd3, CAMBIO=3'd4;
    reg [2:0] estado=C0, siguiente;

    always @(posedge clk) begin
        if (reset) estado<=C0;
        else estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        case (estado)
            C0: begin
                if (pulsar && moneda==2'b01) siguiente=C5;
                else if (pulsar && moneda==2'b10) siguiente=C10;
            end
            C5: begin
                if (pulsar && moneda==2'b01) siguiente=C10;
                else if (pulsar && moneda==2'b10) siguiente=VENTA;
            end
            C10: begin
                if (pulsar && moneda==2'b01) siguiente=VENTA;
                else if (pulsar && moneda==2'b10) siguiente=CAMBIO;
            end
            VENTA: begin
                if (pulsar) siguiente=C0;
            end
            CAMBIO: begin
                if (pulsar) siguiente=C0;
            end
            default: siguiente=C0;
        endcase
    end

    wire producto=(estado==VENTA || estado==CAMBIO);
    wire cambio=(estado==CAMBIO);
    wire [13:0] importe=(estado==C5)?14'd5:(estado==C10)?14'd10:
                        (estado==VENTA)?14'd15:(estado==CAMBIO)?14'd20:14'd0;

    panel_decimal #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk,importe,{1'b0,1'b0,cambio,producto},4'b0000,seg,dig,led_n,beep
    );
endmodule
