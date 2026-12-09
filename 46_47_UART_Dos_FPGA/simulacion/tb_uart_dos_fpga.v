`timescale 1ns/1ps
module tb_uart_dos_fpga;
    reg clk_tx=0, clk_rx=0, btn_tx=1, btn_rx=1;
    reg [3:0] sw_tx=4'hF;
    wire enlace;
    wire [7:0] seg_tx,seg_rx;
    wire [3:0] dig_tx,dig_rx,led_tx,led_rx;
    wire beep_tx,beep_rx;

    uart_transmisor #(.DEBOUNCE_CYCLES(2),.LONG_CYCLES(40),.SCAN_CYCLES(2))
        tx_board(clk_tx,btn_tx,sw_tx,seg_tx,dig_tx,led_tx,beep_tx,enlace);
    uart_receptor #(.DEBOUNCE_CYCLES(2),.LONG_CYCLES(40),.SCAN_CYCLES(2))
        rx_board(clk_rx,btn_rx,4'hF,enlace,seg_rx,dig_rx,led_rx,beep_rx);

    always #10 clk_tx=~clk_tx;
    // Second board has its own oscillator (different initial phase).
    initial begin #3; forever #10.001 clk_rx=~clk_rx; end

    task enter_tx;
        begin
            @(negedge clk_tx); btn_tx=0;
            repeat(8) @(negedge clk_tx);
            btn_tx=1;
            repeat(8) @(negedge clk_tx);
        end
    endtask

    task enviar;
        input [7:0] dato;
        reg [3:0] n;
        begin
            n=dato[7:4];
            @(negedge clk_tx); sw_tx=~{n[0],n[1],n[2],n[3]};
            repeat(6) @(negedge clk_tx);
            enter_tx;
            if(tx_board.estado!==2'd1) $fatal(1,"Carga alta");
            n=dato[3:0];
            @(negedge clk_tx); sw_tx=~{n[0],n[1],n[2],n[3]};
            repeat(6) @(negedge clk_tx);
            enter_tx;
            wait(tx_board.estado==3);
            repeat(8) @(negedge clk_rx);
            if(rx_board.estado!==2'd2 || rx_board.recibido!==dato ||
               tx_board.enviado!==dato || led_rx!==4'b1011 || led_tx!==4'b1011)
                $fatal(1,"Error: TX=%h RX=%h",dato,rx_board.recibido);
            enter_tx;
            if(tx_board.estado!==2'd0) $fatal(1,"Reinicio de captura TX");
        end
    endtask

    initial begin
        repeat(8) @(negedge clk_tx);
        enviar(8'h41);
        enviar(8'hA5);
        enviar(8'h00);
        enviar(8'hFF);
        @(negedge clk_rx); btn_rx=0;
        repeat(8) @(negedge clk_rx);
        btn_rx=1;
        repeat(8) @(negedge clk_rx);
        if(rx_board.estado!==2'd0 || rx_board.recibido!==8'h00)
            $fatal(1,"Limpieza RX");
        $display("PASS: UART entre dos FPGA, 41 A5 00 FF.");
        $finish;
    end
    initial begin #10000000; $fatal(1,"Timeout"); end
endmodule
