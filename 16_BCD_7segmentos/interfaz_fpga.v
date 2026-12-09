module entradas_fpga(
    input wire clk,
    input wire [3:0] sw_n,
    output wire [3:0] dip
);
    reg [3:0] sw_meta = 4'hF;
    reg [3:0] sw_sync = 4'hF;
    assign dip = ~{sw_sync[0], sw_sync[1], sw_sync[2], sw_sync[3]};

    always @(posedge clk) begin
        sw_meta <= sw_n;
        sw_sync <= sw_meta;
    end
endmodule

module salidas_fpga(
    input wire [3:0] dip,
    output wire [3:0] dig, led_n,
    output wire beep
);
    assign beep = 1'b1;

    assign led_n = ~dip;
    assign dig = 4'b1110;
endmodule
