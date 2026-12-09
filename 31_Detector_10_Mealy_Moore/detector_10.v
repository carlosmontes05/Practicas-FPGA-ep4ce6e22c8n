module detector_10 #(
    parameter integer DEBOUNCE_CYCLES = 1000000,
    parameter integer LONG_CYCLES = 50000000,
    parameter integer SCAN_CYCLES = 50000
)(
    input wire clk, btn_n,
    input wire [3:0] sw_n,
    output wire [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    wire [3:0] dip;
    wire pulsar, corto, largo;

    entradas_fpga #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES), .LONG_CYCLES(LONG_CYCLES))
        entradas(clk, btn_n, sw_n, dip, pulsar, corto, largo);

    wire reset = dip[3];

    wire X = dip[0];
    wire y_mealy, y_moore, estado_mealy;
    wire [1:0] estado_moore;
    reg muestra_mealy = 0;

    detector_10_mealy mealy(clk, reset, pulsar, X, estado_mealy, y_mealy);
    detector_10_moore moore(clk, reset, pulsar, X, estado_moore, y_moore);

    always @(posedge clk) begin
        if (reset) muestra_mealy <= 0;
        else if (pulsar) muestra_mealy <= y_mealy;
    end

    panel_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk, {y_mealy,X,muestra_mealy,y_moore},
        {4'b0,X}, {4'b0,y_mealy}, {4'b0,y_moore},
        5'd16, 4'd0, seg, dig, led_n, beep
    );
endmodule

module detector_10_mealy(
    input wire clk, reset, muestrear, X,
    output reg estado = 1'b0,
    output reg Y
);
    localparam S0=1'b0, S1=1'b1;
    reg siguiente;

    always @(posedge clk) begin
        if (reset) estado <= S0;
        else if (muestrear) estado <= siguiente;
    end

    always @(*) begin
        siguiente = S0;
        Y = 1'b0;
        case (estado)
            S0: begin
                if (X) siguiente = S1;
            end
            S1: begin
                if (X) siguiente = S1;
                else begin
                    siguiente = S0;
                    Y = 1'b1;
                end
            end
            default: siguiente = S0;
        endcase
    end
endmodule


module detector_10_moore(
    input wire clk, reset, muestrear, X,
    output reg [1:0] estado = 2'd0,
    output wire Y
);
    localparam S0=2'd0, S1=2'd1, S2=2'd2;
    reg [1:0] siguiente;

    always @(posedge clk) begin
        if (reset) estado <= S0;
        else if (muestrear) estado <= siguiente;
    end

    always @(*) begin
        siguiente = S0;
        case (estado)
            S0: siguiente = X ? S1 : S0;
            S1: siguiente = X ? S1 : S2;
            S2: siguiente = X ? S1 : S0;
            default: siguiente = S0;
        endcase
    end

    assign Y = (estado == S2);
endmodule

