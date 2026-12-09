`timescale 1ns/1ps
module tb_semaforo_mealy;
    reg clk=0;
    reg reset=0, T=0;
    wire [1:0] estado;
    wire [2:0] Y;
    wire V=Y[2], A=Y[1], R=Y[0];
    reg [1:0] actual=0, proximo;
    reg [2:0] proxima_luz;
    integer comprobaciones=0;

    fsm_semaforo_mealy dut(clk,reset,1'b1,T,estado,Y);
    always #5 clk=~clk;

    function [1:0] avanzar;
        input [1:0] q;
        begin avanzar=(q==2'd2)?2'd0:q+2'd1; end
    endfunction

    function [2:0] luz;
        input [1:0] q;
        begin
            case(q)
                0: luz=3'b100;
                1: luz=3'b010;
                2: luz=3'b001;
                default: luz=3'b100;
            endcase
        end
    endfunction

    task paso;
        input valor_T;
        begin
            @(negedge clk); T=valor_T;
            proximo=T?avanzar(actual):actual;
            proxima_luz=luz(proximo);
            #1;
            if (estado!==actual || Y!==proxima_luz)
                $fatal(1,"Salida previa incorrecta Q=%d T=%b Y=%b",estado,T,Y);
            $display("Q=%d T=%b Qs=%d Y=%b",estado,T,proximo,Y);
            @(posedge clk); #1;
            if (estado!==proximo || Y!==luz(T ? avanzar(proximo) : proximo))
                $fatal(1,"Salida posterior incorrecta Q=%d T=%b Y=%b",estado,T,Y);
            actual=proximo;
            comprobaciones=comprobaciones+1;
        end
    endtask

    initial begin
        @(negedge clk); reset=1; T=0;
        @(posedge clk); #1;
        if(estado!==0 || Y!==3'b100) $fatal(1,"Reset");
        // Soltar reset justo después del flanco activo; no hay un flanco extra.
        reset=0;
        paso(0); paso(1);
        paso(0); paso(1);
        paso(0); paso(1);
        paso(1); paso(1); paso(0); paso(1);
        if(comprobaciones!=10) $fatal(1,"Cantidad de pruebas");
        $display("PASS: seis filas de la tabla y avances consecutivos.");
        $finish;
    end
    initial begin #10000; $fatal(1,"Timeout"); end
endmodule
