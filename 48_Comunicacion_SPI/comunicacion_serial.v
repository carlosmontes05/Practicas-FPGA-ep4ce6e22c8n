module spi_master #(parameter integer HALF_CYCLES=25)(
    input wire clk,reset,start,
    input wire [7:0] dato_tx,
    input wire miso,
    output wire sck,mosi,cs_n,busy,
    output reg [7:0] dato_rx=0,
    output reg done=0
);
    localparam IDLE=2'd0, BAJO=2'd1, ALTO=2'd2;
    reg [1:0] estado=IDLE,siguiente;
    reg [31:0] contador=0;
    reg [2:0] indice=0;
    reg [7:0] registro_tx=0,registro_rx=0;
    wire fin=(contador==HALF_CYCLES-1);
    assign busy=(estado!=IDLE);
    assign cs_n=!busy;
    assign sck=(estado==ALTO);
    assign mosi=busy?registro_tx[7-indice]:1'b0;

    always @(*) begin
        siguiente=estado;
        case (estado)
            IDLE: if (start) siguiente=BAJO;
            BAJO: if (fin) siguiente=ALTO;
            ALTO: if (fin) siguiente=(indice==7)?IDLE:BAJO;
            default: siguiente=IDLE;
        endcase
    end
    always @(posedge clk) begin
        done<=0;
        if (reset) begin
            estado<=IDLE; contador<=0; indice<=0;
            registro_tx<=0; registro_rx<=0; dato_rx<=0; done<=0;
        end else begin
            estado<=siguiente;
            if (estado==IDLE) begin
                contador<=0;
                if (start) begin
                    registro_tx<=dato_tx;
                    registro_rx<=0;
                    indice<=0;
                end
            end else if (fin) begin
                contador<=0;
                if (estado==BAJO) registro_rx[7-indice]<=miso;
                if (estado==ALTO) begin
                    if (indice==7) begin dato_rx<=registro_rx; done<=1; end
                    else indice<=indice+1'b1;
                end
            end else contador<=contador+1'b1;
        end
    end
endmodule
