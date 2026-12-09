module bcd_7segmentos(
    input wire clk, btn_n,
    input wire [3:0] sw_n,
    output reg [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    wire [3:0] dip;
    entradas_fpga entradas(clk, sw_n, dip);

    always @(*) begin
        case (dip)
            4'd0:  seg = 8'hC0;
            4'd1:  seg = 8'hF9;
            4'd2:  seg = 8'hA4;
            4'd3:  seg = 8'hB0;
            4'd4:  seg = 8'h99;
            4'd5:  seg = 8'h92;
            4'd6:  seg = 8'h82;
            4'd7:  seg = 8'hF8;
            4'd8:  seg = 8'h80;
            4'd9:  seg = 8'h90;
            default: seg = 8'hFF;
        endcase
    end

    salidas_fpga salidas(dip, dig, led_n, beep);
endmodule
