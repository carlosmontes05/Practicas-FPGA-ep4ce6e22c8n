module entradas_fpga #(
    parameter integer DEBOUNCE_CYCLES = 1000000,
    parameter integer LONG_CYCLES = 50000000
)(
    input wire clk,
    input wire btn_n,
    input wire [3:0] sw_n,
    output wire [3:0] dip,
    output wire enter,
    output wire borrar
);
    reg [3:0] sw_meta = 4'hF;
    reg [3:0] sw_sync = 4'hF;
    assign dip = ~{sw_sync[0], sw_sync[1], sw_sync[2], sw_sync[3]};

    always @(posedge clk) begin
        sw_meta <= sw_n;
        sw_sync <= sw_meta;
    end

    boton_enter #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES), .LONG_CYCLES(LONG_CYCLES)) boton(clk, btn_n, enter, borrar);
endmodule

module salidas_fpga #(
    parameter integer SCAN_CYCLES = 50000
)(
    input wire clk,
    input wire [1:0] direccion,
    input wire [3:0] y,
    output wire [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    assign beep = 1'b1;
    wire [4:0] d3, d2, d1, d0;

    assign led_n = ~y;
    assign d3 = 5'd16;
    assign d2 = {3'b000, direccion};
    assign d1 = {1'b0, y} / 5'd10;
    assign d0 = {1'b0, y} % 5'd10;

    pantalla_4dig #(.SCAN_CYCLES(SCAN_CYCLES)) pantalla(
        clk, d3, d2, d1, d0, seg, dig
    );
endmodule

module boton_enter #(
    parameter integer DEBOUNCE_CYCLES = 1000000,
    parameter integer LONG_CYCLES = 50000000
)(
    input wire clk,
    input wire btn_n,
    output reg enter = 1'b0,
    output reg borrar = 1'b0
);
    reg meta = 1'b1;
    reg sync = 1'b1;
    reg estable = 1'b1;
    reg [31:0] filtro = 0;
    reg [31:0] duracion = 0;

    always @(posedge clk) begin
        meta <= btn_n;
        sync <= meta;
        enter <= 1'b0;
        borrar <= 1'b0;

        if (!estable && duracion < LONG_CYCLES)
            duracion <= duracion + 1'b1;

        if (sync == estable) begin
            filtro <= 0;
        end else if (filtro == DEBOUNCE_CYCLES - 1) begin
            filtro <= 0;
            estable <= sync;
            if (!sync) begin
                duracion <= 0;
            end else begin
                if (duracion >= LONG_CYCLES)
                    borrar <= 1'b1;
                else
                    enter <= 1'b1;
                duracion <= 0;
            end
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
            default: seg = 8'hFF;
        endcase
    end
endmodule
