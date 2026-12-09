`timescale 1ns/1ps
module tb_lavadora;
    localparam integer DIV=5;
    reg clk=0, btn_n=1;
    reg [3:0] sw_n=4'b1110;
    wire [7:0] seg;
    wire [3:0] dig, led_n;
    wire beep;
    lavadora_automatica #(.DEBOUNCE_CYCLES(2),.LONG_CYCLES(20),
        .SCAN_CYCLES(2),.SEGUNDO_CYCLES(DIV),.BUZZER_SEMIPERIODO(1))
        dut(clk, btn_n, sw_n, seg, dig, led_n, beep);
    always #5 clk=~clk;

    task presionar;
        begin
            @(negedge clk); btn_n=0;
            wait(dut.pulsar==1);
            @(negedge clk); btn_n=1;
        end
    endtask

    integer i, q, transcurridos, t;
    reg beep_esperado;
    reg [3:0] leds_esperados;

    initial begin
        repeat(8) @(negedge clk);
        sw_n=4'b1111;
        repeat(5) @(negedge clk);
        presionar; // 0000 no debe iniciar
        repeat(8) @(negedge clk);
        if(dut.estado!==0 || led_n!==4'b1111 || beep!==1'b1) $fatal(1,"Inicio no valido");
        sw_n=4'b0111; // DIP logico 0001
        repeat(5) @(negedge clk);
        presionar;
        wait(dut.estado==1);
        for(i=0;i<19*DIV;i=i+1) begin
            @(negedge clk);
            t=i/DIV;
            if(t<2) begin q=1; transcurridos=t; leds_esperados=4'b1000; end
            else if(t<8) begin q=2; transcurridos=t-2; leds_esperados=4'b0100; end
            else if(t<12) begin q=3; transcurridos=t-8; leds_esperados=4'b0010; end
            else if(t<14) begin q=4; transcurridos=t-12; leds_esperados=4'b0001; end
            else begin q=5; transcurridos=t-14; leds_esperados=4'b0011; end
            if(dut.estado!==q[2:0] || dut.segundos!==transcurridos ||
               led_n!==~leds_esperados || beep!==1'b1) $fatal(1,"Fallo en ciclo %0d",i);
            if(i==3*DIV) sw_n=4'b1111; // El ciclo sigue aunque baje DIP4.
        end
        wait(dut.estado==6);
        for(i=0;i<4*DIV;i=i+1) begin
            @(negedge clk);
            leds_esperados=((i/DIV)%2==0) ? 4'b1111 : 4'b0000;
            beep_esperado=((i/DIV)%2==0) ? (i%DIV)%2 : 1'b1;
            if(dut.estado!==6 || led_n!==~leds_esperados || beep!==beep_esperado)
                $fatal(1,"Parpadeo o buzzer incorrecto, ciclo %0d",i);
        end
        presionar;
        wait(dut.estado==0);
        @(negedge clk);
        if(led_n!==4'b1111 || beep!==1'b1) $fatal(1,"No se apagaron los LED");
        $display("PASS: inicio 0001, ciclo de 19 s, parpadeo, buzzer sincronizado y ENTER final.");
        $finish;
    end
    initial begin #20000; $fatal(1,"Timeout"); end
endmodule
