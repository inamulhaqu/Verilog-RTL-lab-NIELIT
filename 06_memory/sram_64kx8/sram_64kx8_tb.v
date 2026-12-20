module sram_64kx8_tb;

    reg        clk;
    reg        we;
    reg        re;
    reg  [7:0] row_addr;
    reg  [7:0] col_addr;
    reg  [7:0] din;
    wire [7:0] dout;

    // Instantiate the 64KB SRAM module
    sram_64kx8 dut (
        .clk      (clk),
        .we       (we),
        .re       (re),
        .row_addr (row_addr),
        .col_addr (col_addr),
        .din      (din),
        .dout     (dout)
    );

    // Generate 10ns clock (100 MHz)
    initial clk = 0;
    always #5 clk = ~clk;

    // Generate VCD file for GTKWave
    initial begin
        $dumpfile("sram_64kx8.vcd");
        $dumpvars(0, sram_64kx8_tb);
    end

    // Stimulus sequence
    initial begin
        we       = 0;
        re       = 0;
        row_addr = 8'h00;
        col_addr = 8'h00;
        din      = 8'h00;

        @(posedge clk);

        // 1. WRITE PHASE (we = 1, re = 0)
        @(negedge clk);
        we = 1; re = 0;
        row_addr = 8'h01; col_addr = 8'h05; din = 8'hA5;

        @(negedge clk);
        row_addr = 8'h01; col_addr = 8'hFF; din = 8'h3C;

        @(negedge clk);
        row_addr = 8'hFE; col_addr = 8'h10; din = 8'h7E;

        @(negedge clk);
        we = 0;

        // 2. READ PHASE via 256-to-1 Column Mux (re = 1, we = 0)
        @(negedge clk);
        re = 1; we = 0;
        row_addr = 8'h01; col_addr = 8'h05;
        @(posedge clk); #1;
        $display("Time %0t | Read [Row %h, Col %h] = 0x%h (Expected 0xA5)", $time, row_addr, col_addr, dout);

        @(negedge clk);
        row_addr = 8'h01; col_addr = 8'hFF;
        @(posedge clk); #1;
        $display("Time %0t | Read [Row %h, Col %h] = 0x%h (Expected 0x3C)", $time, row_addr, col_addr, dout);

        @(negedge clk);
        row_addr = 8'hFE; col_addr = 8'h10;
        @(posedge clk); #1;
        $display("Time %0t | Read [Row %h, Col %h] = 0x%h (Expected 0x7E)", $time, row_addr, col_addr, dout);

        // 3. SINGLE-PORT VIOLATION CHECK (we = 1 and re = 1)
        @(negedge clk);
        we = 1; re = 1;
        row_addr = 8'h01; col_addr = 8'h05; din = 8'hFF;
        @(posedge clk); #1;
        $display("Time %0t | Both WE & RE high -> dout = 0x%h (Expected xx)", $time, dout);

        // Finish simulation
        @(negedge clk);
        we = 0; re = 0;
        #20;
        $finish;
    end

endmodule
