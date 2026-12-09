module uart_rx #(parameter integer CLKS_BIT=5208)(
    input wire clk,reset,rx,
    output reg [7:0] dato=0,
    output reg valid=0,error=0,
    output wire busy
);
    localparam IDLE=2'd0, START=2'd1, DATA=2'd2, STOP=2'd3;
    reg [1:0] estado=IDLE,siguiente;
    reg [31:0] contador=0;
    reg [2:0] indice=0;
    reg [7:0] buffer=0;
    reg meta=1,sync_rx=1;
    assign busy=(estado!=IDLE);
    wire mitad=(contador==CLKS_BIT/2-1);
    wire fin=(contador==CLKS_BIT-1);

    always @(posedge clk) begin
        meta<=rx;
        sync_rx<=meta;
    end
    always @(*) begin
        siguiente=estado;
        case (estado)
            IDLE: if (!sync_rx) siguiente=START;
            START: if (mitad) siguiente=sync_rx?IDLE:DATA;
            DATA: if (fin && indice==7) siguiente=STOP;
            STOP: if (fin) siguiente=IDLE;
            default: siguiente=IDLE;
        endcase
    end
    always @(posedge clk) begin
        valid<=0; error<=0;
        if (reset) begin
            estado<=IDLE; contador<=0; indice<=0; buffer<=0; dato<=0;
            valid<=0; error<=0;
        end else begin
            estado<=siguiente;
            if (estado==IDLE) begin contador<=0; indice<=0; end
            else if ((estado==START && mitad) ||
                     (estado!=START && fin)) begin
                contador<=0;
                if (estado==DATA) begin
                    buffer[indice]<=sync_rx;
                    if (indice!=7) indice<=indice+1'b1;
                end
                if (estado==STOP) begin
                    if (sync_rx) begin dato<=buffer; valid<=1; end
                    else error<=1;
                end
            end else contador<=contador+1'b1;
        end
    end
endmodule
