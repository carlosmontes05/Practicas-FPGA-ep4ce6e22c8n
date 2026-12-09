module paridad_serial #(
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
    wire x=dip[0];

    localparam PAR=1'd0, IMPAR=1'd1;
    reg [0:0] estado=PAR, siguiente;

    always @(posedge clk) begin
        if (reset) estado<=PAR;
        else if (pulsar) estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        case (estado)
            PAR: begin
                if (x) siguiente=IMPAR;
                else siguiente=PAR;
            end
            IMPAR: begin
                if (x) siguiente=PAR;
                else siguiente=IMPAR;
            end
            default: siguiente=PAR;
        endcase
    end

    wire par=(estado==PAR);
    wire impar=(estado==IMPAR);

    panel_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk,{1'b0,x,par,impar},{4'b0000,x},5'd16,{4'b0000,par},{4'b0000,impar},4'b0000,seg,dig,led_n,beep
    );
endmodule
