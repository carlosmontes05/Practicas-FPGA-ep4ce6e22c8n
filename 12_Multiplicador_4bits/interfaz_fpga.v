module entradas_fpga #(
    parameter integer DEBOUNCE_CYCLES = 1000000
)(
    input wire clk,
    input wire btn_n,
    input wire [3:0] sw_n,
    output wire [3:0] dip,
    output wire enter
);
    reg [3:0] sw_meta = 4'hF;
    reg [3:0] sw_sync = 4'hF;
    assign dip = ~{sw_sync[0], sw_sync[1], sw_sync[2], sw_sync[3]};

    always @(posedge clk) begin
        sw_meta <= sw_n;
        sw_sync <= sw_meta;
    end

    boton_enter #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)) boton(clk, btn_n, enter);
endmodule

module salidas_fpga #(
    parameter integer SCAN_CYCLES = 50000
)(
    input wire clk,
    input wire resultado_listo,
    input wire primera_captura,
    input wire [7:0] producto,
    input wire [3:0] dip,
    output wire [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    assign beep = 1'b1;
    wire [4:0] d3, d2, d1, d0;

    wire [7:0] visible = resultado_listo ? producto : {4'b0, dip};

    assign led_n = ~visible[3:0];
    assign d3 = resultado_listo ? 5'd16 : (primera_captura ? 5'd11 : 5'd10);
    assign d2 = resultado_listo ? (visible / 8'd100) : 5'd16;
    assign d1 = (visible / 8'd10) % 8'd10;
    assign d0 = visible % 8'd10;

    pantalla_4dig #(.SCAN_CYCLES(SCAN_CYCLES)) pantalla(
        clk, d3, d2, d1, d0, seg, dig
    );
endmodule

module boton_enter #(
    parameter integer DEBOUNCE_CYCLES = 1000000
)(
    input wire clk,
    input wire btn_n,
    output reg enter = 1'b0
);
    reg meta = 1'b1;
    reg sync = 1'b1;
    reg estable = 1'b1;
    reg [31:0] filtro = 0;

    always @(posedge clk) begin
        meta <= btn_n;
        sync <= meta;
        enter <= 1'b0;

        if (sync == estable) begin
            filtro <= 0;
        end else if (filtro == DEBOUNCE_CYCLES - 1) begin
            filtro <= 0;
            estable <= sync;
            if (!sync)
                enter <= 1'b1;
        end else begin
            filtro <= filtro + 1'b1;
        end
    end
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
            5'd10: seg = 8'h88;
            5'd11: seg = 8'h83;
            default: seg = 8'hFF;
        endcase
    end
endmodule
