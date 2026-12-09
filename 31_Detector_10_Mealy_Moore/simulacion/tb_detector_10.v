`timescale 1ns/1ps
module tb_detector_10;
    reg clk = 0;
    reg reset = 0, X = 0;
    wire y_mealy,y_moore,estado_mealy;
    wire [1:0] estado_moore;
    reg [5:0] salida_mealy, salida_moore;
    reg [5:0] secuencia;
    integer prueba=0;
    integer i;

    detector_10_mealy d1(clk, reset, 1'b1, X, estado_mealy, y_mealy);
    detector_10_moore d2(clk, reset, 1'b1, X, estado_moore, y_moore);

    always #5 clk = ~clk;

    task comprobar;
        input [5:0] entrada;
        input [5:0] esperada;
        begin
            prueba = prueba + 1;
            secuencia = entrada;
            @(negedge clk); reset=1; X=0;
            @(posedge clk); #1;
            if (estado_mealy!==0 || estado_moore!==0)
                $fatal(1,"Reset incorrecto");
            @(negedge clk); reset=0;
            for (i=5;i>=0;i=i-1) begin
                X=entrada[i];
                #1;
                salida_mealy[i]=y_mealy;
                if (y_mealy!==esperada[i])
                    $fatal(1,"Mealy: prueba %0d, bit %0d",prueba,6-i);
                @(posedge clk); #1;
                salida_moore[i]=y_moore;
                if (y_moore!==esperada[i])
                    $fatal(1,"Moore: prueba %0d, bit %0d",prueba,6-i);
                if (i!=0) @(negedge clk);
            end
            $display("X=%b Mealy=%b Moore=%b PASS",entrada,salida_mealy,salida_moore);
        end
    endtask

    initial begin
        comprobar(6'b010110,6'b001001);
        comprobar(6'b111000,6'b000100);
        comprobar(6'b101010,6'b010101);
        comprobar(6'b000111,6'b000000);
        $display("PASS: las cuatro secuencias del doctor.");
        $finish;
    end
    initial begin #10000; $fatal(1,"Timeout"); end
endmodule
