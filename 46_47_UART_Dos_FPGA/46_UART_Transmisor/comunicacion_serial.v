module uart_tx #(parameter integer CLKS_BIT=5208)(
    input wire clk,reset,start,
    input wire [7:0] dato,
    output wire tx,busy,
    output reg done=0
);
    localparam IDLE=2'd0, START=2'd1, DATA=2'd2, STOP=2'd3;
    reg [1:0] estado=IDLE,siguiente;
    reg [31:0] contador=0;
    reg [2:0] indice=0;
    reg [7:0] buffer=0;
    wire fin=(contador==CLKS_BIT-1);
    assign busy=(estado!=IDLE);
    assign tx=(estado==START)?1'b0:(estado==DATA)?buffer[indice]:1'b1;

    always @(*) begin
        siguiente=estado;
        case (estado)
            IDLE: if (start) siguiente=START;
            START: if (fin) siguiente=DATA;
            DATA: if (fin && indice==7) siguiente=STOP;
            STOP: if (fin) siguiente=IDLE;
            default: siguiente=IDLE;
        endcase
    end
    always @(posedge clk) begin
        done<=0;
        if (reset) begin
            estado<=IDLE; contador<=0; indice<=0; buffer<=0; done<=0;
        end else begin
            estado<=siguiente;
            if (estado==IDLE) begin
                contador<=0;
                if (start) begin buffer<=dato; indice<=0; end
            end else if (fin) begin
                contador<=0;
                if (estado==DATA && indice!=7) indice<=indice+1'b1;
                if (estado==STOP) done<=1;
            end else contador<=contador+1'b1;
        end
    end
endmodule
