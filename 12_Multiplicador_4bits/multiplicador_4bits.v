module multiplicador_4bits #(
    parameter integer DEBOUNCE_CYCLES = 1000000,
    parameter integer SCAN_CYCLES = 50000
)(
    input wire clk, btn_n,
    input wire [3:0] sw_n,
    output wire [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    wire [3:0] dip;
    wire enter;
    entradas_fpga #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)) entradas(clk, btn_n, sw_n, dip, enter);

    reg [4:0] registro_1 = 0;
    reg [4:0] registro_2 = 0;
    wire resultado_listo = registro_2[4];

    always @(posedge clk) begin
        if (enter) begin
            if (resultado_listo) begin
                registro_1 <= 0;
                registro_2 <= 0;
            end else begin
                registro_2 <= registro_1;
                registro_1 <= {1'b1, dip};
            end
        end
    end

    wire [3:0] a = registro_2[3:0];
    wire [3:0] b = registro_1[3:0];
    wire [7:0] p0 = {4'b0, (a & {4{b[0]}})};
    wire [7:0] p1 = {3'b0, (a & {4{b[1]}}), 1'b0};
    wire [7:0] p2 = {2'b0, (a & {4{b[2]}}), 2'b0};
    wire [7:0] p3 = {1'b0, (a & {4{b[3]}}), 3'b0};
    wire [7:0] producto = p0 + p1 + p2 + p3;

    salidas_fpga #(.SCAN_CYCLES(SCAN_CYCLES)) salidas(
        clk, resultado_listo, registro_1[4], producto, dip, seg, dig, led_n, beep
    );
endmodule
