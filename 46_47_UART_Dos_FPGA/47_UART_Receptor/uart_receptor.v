module uart_receptor #(
    parameter integer DEBOUNCE_CYCLES=1000000,
    parameter integer LONG_CYCLES=50000000,
    parameter integer SCAN_CYCLES=50000,
    parameter integer BAUD=9600
)(
    input wire clk,btn_n,
    input wire [3:0] sw_n,
    input wire rx,
    output wire [7:0] seg,
    output wire [3:0] dig,led_n,
    output wire beep
);
    wire [3:0] dip;
    wire pulsar,corto,largo;
    entradas_fpga #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES),.LONG_CYCLES(LONG_CYCLES))
        entradas(clk,btn_n,sw_n,dip,pulsar,corto,largo);

    wire reset=pulsar;
    wire [7:0] recibido;
    wire valido,error_rx,busy;

    uart_rx #(.CLKS_BIT(50000000/BAUD)) receptor(
        clk,reset,rx,recibido,valido,error_rx,busy
    );

    localparam ESPERA=2'd0, RECIBIENDO=2'd1, LISTO=2'd2, ERROR=2'd3;
    reg [1:0] estado=ESPERA, siguiente;

    always @(posedge clk) begin
        if (reset) estado<=ESPERA;
        else estado<=siguiente;
    end

    always @(*) begin
        siguiente=estado;
        if (error_rx) siguiente=ERROR;
        else if (valido) siguiente=LISTO;
        else if (busy) siguiente=RECIBIENDO;
        else if (estado==RECIBIENDO) siguiente=ESPERA;
    end

    panel_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk,{estado==ERROR,estado==LISTO,busy,!rx},
        {3'b000,estado},5'd16,
        {1'b0,recibido[7:4]},{1'b0,recibido[3:0]},
        4'b0000,seg,dig,led_n,beep
    );
endmodule
