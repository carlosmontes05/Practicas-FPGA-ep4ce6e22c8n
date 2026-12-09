module acceso_teclado #(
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

    wire reset=largo;
    wire [3:0] tecla=dip;

    localparam K0=3'd0, K1=3'd1, K2=3'd2, K3=3'd3, ACCESO=3'd4, ERROR=3'd5;
    reg [2:0] estado=K0, siguiente;

    always @(posedge clk) begin
        if (reset) estado<=K0;
        else if (corto) estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        case (estado)
            K0: begin
                if (tecla==4'd2) siguiente=K1;
                else siguiente=ERROR;
            end
            K1: begin
                if (tecla==4'd5) siguiente=K2;
                else siguiente=ERROR;
            end
            K2: begin
                if (tecla==4'd8) siguiente=K3;
                else siguiente=ERROR;
            end
            K3: begin
                if (tecla==4'd0) siguiente=ACCESO;
                else siguiente=ERROR;
            end
            ACCESO: begin
                siguiente=K0;
            end
            ERROR: begin
                siguiente=K0;
            end
            default: siguiente=K0;
        endcase
    end

    wire acceso=(estado==ACCESO);
    wire error=(estado==ERROR);

    panel_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk,{1'b0,1'b0,error,acceso},{2'b00,estado},5'd16,5'd16,{1'b0,tecla},4'b0000,seg,dig,led_n,beep
    );
endmodule
