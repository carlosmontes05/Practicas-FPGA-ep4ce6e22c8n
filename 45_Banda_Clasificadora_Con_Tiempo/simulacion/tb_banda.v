`timescale 1ns/1ps
module tb_banda;
    localparam integer DIV=5;
    reg clk=0,btn_n=1;
    reg [3:0] sw_n=4'b1110;
    wire [7:0] seg;
    wire [3:0] dig,led_n;
    wire beep;
    banda_clasificadora #(.DEBOUNCE_CYCLES(2),.LONG_CYCLES(20),
      .SCAN_CYCLES(2),.SEGUNDO_CYCLES(DIV),.TIEMPO_BANDA(4),.TIEMPO_DESVIO(2))
      dut(clk,btn_n,sw_n,seg,dig,led_n,beep);
    always #5 clk=~clk;

    function [7:0] segmentos;
        input [4:0] d;
        begin
            case(d)
                0: segmentos=8'hC0;
                1: segmentos=8'hF9;
                2: segmentos=8'hA4;
                3: segmentos=8'hB0;
                4: segmentos=8'h99;
                default: segmentos=8'hFF;
            endcase
        end
    endfunction
    always @(negedge clk)
        if(dig==4'b1110 && seg!==segmentos(dut.segundos_restantes))
            $fatal(1,"Tiempo incorrecto en el ultimo digito");

    task presionar;
        begin
            @(negedge clk); btn_n=0;
            wait(dut.pulsar==1);
            @(negedge clk); btn_n=1;
        end
    endtask

    task probar;
        input t;
        integer i;
        reg [2:0] q;
        begin
            q=t ? 3'd3 : 3'd2;
            @(negedge clk); sw_n=~{1'b0,t,2'b00};
            repeat(6) @(negedge clk);
            if(dut.estado!==3'd0) $fatal(1,"Inicio sin ENTER");
            presionar;
            wait(dut.estado==1);
            for(i=0;i<4*DIV;i=i+1) begin
                @(negedge clk);
                if(dut.estado!==3'd1 || led_n!==4'b0110 ||
                   !dut.sensor1 || dut.sensor2 || dut.segundos_restantes!==(4-i/DIV) || dut.letra_tipo!==5'd16)
                    $fatal(1,"Recorrido incorrecto, ciclo %0d",i);
                if(i==4) sw_n=~{1'b0,!t,2'b00}; // Cambia DIP3 después de capturarlo.
            end
            wait(dut.estado==q);
            for(i=0;i<2*DIV;i=i+1) begin
                @(negedge clk);
                if(dut.estado!==q || led_n!==(t ? 4'b1100 : 4'b1010) ||
                    dut.letra_tipo!==(t ? 5'd11 : 5'd10) || dut.sensor1 || !dut.sensor2 || dut.segundos_restantes!==(2-i/DIV))
                    $fatal(1,"Desvio incorrecto, ciclo %0d",i);
                if(dig==4'b1101 && seg!==(t ? 8'h83 : 8'h88))
                    $fatal(1,"Letra incorrecta");
            end
            @(negedge clk);
            if(dut.estado!==3'd0 || led_n!==4'b1111 ||
                dut.segundos_restantes!==5'd0 || dut.letra_tipo!==5'd16)
                $fatal(1,"No regreso automatico a S0");
        end
    endtask
    initial begin
        repeat(6) @(negedge clk);
        sw_n=4'b1111;
        repeat(6) @(negedge clk);
        probar(1'b0);
        probar(1'b1);
        $display("PASS: A/B, 4 s de banda y 2 s de desvio, cuenta regresiva y regreso automatico.");
        $finish;
    end
    initial begin #20000; $fatal(1,"Timeout"); end
endmodule
