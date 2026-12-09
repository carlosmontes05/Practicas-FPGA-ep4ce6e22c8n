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

module salidas_fpga #(
    parameter integer SCAN_CYCLES = 50000
)(
    input wire clk,
    input wire a,
    input wire b,
    input wire cin,
    input wire cout,
    input wire suma,
    output wire [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    assign beep = 1'b1;
    wire [4:0] d3, d2, d1, d0;

    assign led_n = ~{2'b00, cout, suma};
    assign d3 = {4'b0000, a};
    assign d2 = {4'b0000, b};
    assign d1 = {4'b0000, cin};
    assign d0 = {3'b000, cout, suma};

    pantalla_4dig #(.SCAN_CYCLES(SCAN_CYCLES)) pantalla(
        clk, d3, d2, d1, d0, seg, dig
    );
endmodule

module pantalla_4dig #(
    parameter integer SCAN_CYCLES = 50000
)(
    input wire clk,
    input wire [4:0] d3, d2, d1, d0,
    output wire [7:0] seg,
    output wire [3:0] dig
);
    reg [31:0] contador = 0;
    reg [1:0] posicion = 0;
    wire [4:0] numero;

    always @(posedge clk) begin
        if (contador == SCAN_CYCLES - 1) begin
            contador <= 0;
            posicion <= posicion + 2'd1;
        end else begin
            contador <= contador + 1'b1;
        end
    end

    assign dig = ~(4'b1000 >> posicion);
    assign numero = (posicion == 2'd0) ? d3 :
                    (posicion == 2'd1) ? d2 :
                    (posicion == 2'd2) ? d1 : d0;

    decodificador_7seg decodificador(numero, seg);
endmodule

module decodificador_7seg(
    input wire [4:0] numero,
    output reg [7:0] seg
);
    always @(*) begin
        case (numero)
            5'd0:  seg = 8'hC0;
            5'd1:  seg = 8'hF9;
            5'd2:  seg = 8'hA4;
            5'd3:  seg = 8'hB0;
            5'd4:  seg = 8'h99;
            5'd5:  seg = 8'h92;
            5'd6:  seg = 8'h82;
            5'd7:  seg = 8'hF8;
            5'd8:  seg = 8'h80;
            5'd9:  seg = 8'h90;
            default: seg = 8'hFF;
        endcase
    end
endmodule
