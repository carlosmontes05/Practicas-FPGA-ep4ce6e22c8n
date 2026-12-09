module alu_4bit #(
    parameter integer CAPTURA_TICKS = 12500000,
    parameter integer SCAN_BIT = 16,
    parameter integer SHIFT_TICKS = 50000000
)(
    input wire clk, btn_n,
    input wire [3:0] sw_n,
    output wire [7:0] seg,
    output wire [3:0] dig, led_n,
    output wire beep
);
    wire [3:0] dip;
    wire confirmar;
    entradas_fpga #(.CAPTURA_TICKS(CAPTURA_TICKS)) entradas(clk, btn_n, sw_n, dip, confirmar);

    reg [4:0] registro_1 = 0;
    reg [4:0] registro_2 = 0;
    reg [4:0] registro_3 = 0;

    wire resultado_listo = registro_3[4];
    wire guardar_op = confirmar && registro_2[4] && !resultado_listo;

    always @(posedge clk) begin
        if (confirmar) begin
            if (resultado_listo) begin
                registro_1 <= 0;
                registro_2 <= 0;
                registro_3 <= 0;
            end else begin
                registro_3 <= registro_2;
                registro_2 <= registro_1;
                registro_1 <= {1'b1, dip};
            end
        end
    end

    wire [3:0] A = registro_3[3:0];
    wire [3:0] B = registro_2[3:0];
    wire [2:0] OP = registro_1[2:0];

    wire [6:0] aritmetico = (OP == 3'b000) ?
                           ({3'b000, A} + {3'b000, B}) :
                           ({3'b000, A} - {3'b000, B});
    wire [3:0] logico = (OP == 3'b010) ? (A & B) :
                        (OP == 3'b011) ? (A | B) :
                        (OP == 3'b100) ? (A ^ B) :
                        (OP == 3'b101) ? (~A) : 4'd0;

    wire es_logica = OP >= 3'b010;
    wire corrimiento = OP[2:1] == 2'b11;
    wire tick_shift;

    generador_tick #(.CICLOS(SHIFT_TICKS)) tiempo_shift(
        clk, resultado_listo && corrimiento, guardar_op, tick_shift
    );

    reg [3:0] registro_shift = 0;
    reg [2:0] desplazamientos = 0;

    always @(posedge clk) begin
        if (guardar_op) begin
            registro_shift <= registro_2[3:0];
            desplazamientos <= 0;
        end else if (tick_shift) begin
            if (desplazamientos == 3'd4) begin
                registro_shift <= A;
                desplazamientos <= 0;
            end else begin
                if (OP == 3'b110)
                    registro_shift <= {registro_shift[2:0], 1'b0};
                else
                    registro_shift <= {1'b0, registro_shift[3:1]};
                desplazamientos <= desplazamientos + 1'b1;
            end
        end
    end

    wire [3:0] resultado_logico = corrimiento ? registro_shift : logico;

    salidas_fpga #(.SCAN_BIT(SCAN_BIT)) salidas(
        clk, resultado_listo, corrimiento, es_logica, resultado_logico, aritmetico,
        registro_shift, registro_2[4], registro_1[4], dip, seg, dig, led_n, beep
    );
endmodule
