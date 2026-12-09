`timescale 1ns/1ps
module tb_semaforo_moore_automatico;
    localparam integer DIV = 4;
    reg clk = 0;
    reg [3:0] sw_n = 4'b1110;
    reg btn_n = 1;
    wire [7:0] seg;
    wire [3:0] dig, led_n;
    wire beep;

    semaforo_moore #(.SEGUNDO_CYCLES(DIV), .SCAN_CYCLES(2),
        .DEBOUNCE_CYCLES(2), .LONG_CYCLES(10))
        dut(clk, btn_n, sw_n, seg, dig, led_n, beep);

    always #5 clk = ~clk;

    integer i, q, duracion, restante, q_siguiente;
    reg [2:0] salida_esperada;

    function [2:0] luz;
        input integer e;
        begin
            case (e)
                0: luz = 3'b100;
                1: luz = 3'b010;
                default: luz = 3'b001;
            endcase
        end
    endfunction

    initial begin
        repeat (8) @(negedge clk);
        sw_n = 4'b1111; // DIP1 apagado: suelta el reset.
        wait (dut.reset == 0);
        // El primer flanco tras liberar reset cuenta el ciclo 1.
        for(i = 0; i < 24*DIV; i = i+1) begin
            @(negedge clk);
            q = ((i/DIV)%12 < 5) ? 0 : ((i/DIV)%12 < 7) ? 1 : 2;
            duracion = (q==1) ? 2 : 5;
            restante = (q==0) ? 5-(i/DIV)%12 :
                       (q==1) ? 7-(i/DIV)%12 : 12-(i/DIV)%12;
            if (dut.estado !== q[1:0] || dut.restantes !== restante)
                $fatal(1,"Estado o cuenta incorrectos: ciclo %0d",i);
            if (dut.T !== ((i%DIV==DIV-1) && (restante==1)))
                $fatal(1,"Pulso T incorrecto en ciclo %0d",i);
            q_siguiente = (q==2) ? 0 : q+1;
            salida_esperada = luz(q);
            if (dut.Y !== salida_esperada || led_n !== ~{1'b0,salida_esperada})
                $fatal(1,"Salida o LED incorrecto en ciclo %0d",i);
        end
        @(posedge clk); #1;
        if (dut.estado !== 0 || dut.restantes !== 5)
            $fatal(1,"No regreso al inicio tras dos ciclos completos");
        // DIP1 debe devolver el semaforo a verde.
        @(negedge clk); sw_n=4'b1110;
        repeat (6) @(posedge clk); #1;
        if (dut.estado !== 0 || dut.restantes !== 5 || led_n !== 4'b1011)
            $fatal(1,"Reinicio incorrecto");
        $display("PASS: dos ciclos 5/2/5, pulso T, LEDs y reset.");
        $finish;
    end
    initial begin #20000; $fatal(1,"Timeout"); end
endmodule
