module comunicacion_spi #(
    parameter integer DEBOUNCE_CYCLES=1000000,
    parameter integer LONG_CYCLES=50000000,
    parameter integer SCAN_CYCLES=50000,
    parameter integer HALF_CYCLES=25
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
    reg [3:0] alto=0;
    reg [7:0] enviado=0;
    wire [7:0] dato_tx={alto,dip};
    wire terminado;
    localparam CARGA_ALTA=2'd0, CARGA_BAJA=2'd1, EN_CURSO=2'd2, LISTO=2'd3;
    reg [1:0] estado=CARGA_ALTA, siguiente;

    always @(posedge clk) begin
        if (reset) estado<=CARGA_ALTA;
        else estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        case (estado)
            CARGA_ALTA: begin
                if (corto) siguiente=CARGA_BAJA;
            end
            CARGA_BAJA: begin
                if (corto) siguiente=EN_CURSO;
            end
            EN_CURSO: begin
                if (terminado) siguiente=LISTO;
            end
            LISTO: begin
                if (corto) siguiente=CARGA_ALTA;
            end
            default: siguiente=CARGA_ALTA;
        endcase
    end

    wire iniciar=(estado==CARGA_BAJA && corto && !reset);
    always @(posedge clk) begin
        if (reset) begin alto<=0; enviado<=0; end
        else if (estado==CARGA_ALTA && corto) alto<=dip;
        else if (iniciar) enviado<=dato_tx;
    end
    wire [7:0] visible=(estado==CARGA_ALTA)?{4'b0,dip}:
                         (estado==CARGA_BAJA)?dato_tx:enviado;
    wire sck,mosi,cs_n,busy;
    wire [7:0] recibido;
    spi_master #(.HALF_CYCLES(HALF_CYCLES)) spi(
        clk,reset,iniciar,dato_tx,mosi,sck,mosi,cs_n,busy,recibido,terminado
    );

    panel_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk,{!cs_n,sck,mosi,estado==LISTO},{1'b0,visible[7:4]},{1'b0,visible[3:0]},{1'b0,recibido[7:4]},{1'b0,recibido[3:0]},4'b0000,seg,dig,led_n,beep
    );
endmodule
