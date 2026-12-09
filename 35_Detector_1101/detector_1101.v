module detector_1101 #(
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

    localparam S0=3'd0, S1=3'd1, S2=3'd2, S3=3'd3, S4=3'd4;
    reg [2:0] estado=S0, siguiente;

    always @(posedge clk) begin
        if (reset) estado<=S0;
        else if (pulsar) estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        case (estado)
            S0: begin
                if (x) siguiente=S1;
                else siguiente=S0;
            end
            S1: begin
                if (x) siguiente=S2;
                else siguiente=S0;
            end
            S2: begin
                if (x) siguiente=S0;
                else siguiente=S3;
            end
            S3: begin
                if (x) siguiente=S4;
                else siguiente=S0;
            end
            S4: begin
                if (x) siguiente=S2;
                else siguiente=S0;
            end
            default: siguiente=S0;
        endcase
    end

    wire y=(estado==S4);

    panel_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk,{1'b0,1'b0,x,y},{2'b00,estado},5'd16,{4'b0000,x},{4'b0000,y},4'b0000,seg,dig,led_n,beep
    );
endmodule
