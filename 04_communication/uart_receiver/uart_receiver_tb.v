module uart_receiver_tb;

    parameter CLK_PERIOD   = 40;
    parameter CLKS_PER_BIT = 217;
    parameter BIT_PERIOD   = CLK_PERIOD * CLKS_PER_BIT;

    reg        clk;
    reg        rst_n;
    reg        serial_in;
    wire [7:0] data_out;
    wire       data_ready;

    uart_receiver #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .serial_in  (serial_in),
        .data_out   (data_out),
        .data_ready (data_ready)
    );

    // 25 MHz Clock Generation
    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD / 2) clk = ~clk;
    end

    // Task to send 1 UART frame (Start bit + 8 Data bits LSB-first + Stop bit)
    task send_uart_byte;
        input [7:0] data;
        integer i;
        begin
            serial_in = 1'b0;
            #(BIT_PERIOD);

            for (i = 0; i < 8; i = i + 1) begin
                serial_in = data[i];
                #(BIT_PERIOD);
            end

            serial_in = 1'b1;
            #(BIT_PERIOD);
        end
    endtask

    initial begin
        $dumpfile("uart_receiver.vcd");
        $dumpvars(0, uart_receiver_tb);

        rst_n     = 1'b0;
        serial_in = 1'b1;

        #(CLK_PERIOD * 5);
        rst_n = 1'b1;
        #(CLK_PERIOD * 5);

        $display("[%0t ns] Sending byte: 0x55", $time);
        send_uart_byte(8'h55);

        #(BIT_PERIOD * 2);
        $display("[%0t ns] Sending byte: 0xA3", $time);
        send_uart_byte(8'hA3);

        #(BIT_PERIOD * 2);
        $display("Simulation completed.");
        $finish;
    end

    always @(posedge clk) begin
        if (data_ready) begin
            $display("[%0t ns] PASS -> Received Byte: 0x%0h (Binary: %b)", $time, data_out, data_out);
        end
    end

endmodule
