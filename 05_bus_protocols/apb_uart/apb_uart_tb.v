module apb_uart_tb;

    // APB Signals
    reg         PCLK;
    reg         PRESETn;
    reg         PSEL;
    reg         PENABLE;
    reg         PWRITE;
    reg  [7:0]  PADDR;
    reg  [31:0] PWDATA;
    wire [31:0] PRDATA;
    wire        PREADY;

    reg  [31:0] read_val;

    // Instantiate Top-Level DUT
    apb_uart_top dut (
        .PCLK    (PCLK),
        .PRESETn (PRESETn),
        .PSEL    (PSEL),
        .PENABLE (PENABLE),
        .PWRITE  (PWRITE),
        .PADDR   (PADDR),
        .PWDATA  (PWDATA),
        .PRDATA  (PRDATA),
        .PREADY  (PREADY)
    );

    // 100 MHz Clock Generation (10 ns period)
    initial begin
        PCLK = 1'b0;
        forever #5 PCLK = ~PCLK;
    end

    // APB Write Task (Setup Phase -> Access Phase -> Idle)
    task apb_write(input [7:0] addr, input [31:0] data);
        begin
            @(posedge PCLK);
            PSEL    <= 1'b1;
            PENABLE <= 1'b0;
            PWRITE  <= 1'b1;
            PADDR   <= addr;
            PWDATA  <= data;

            @(posedge PCLK);
            PENABLE <= 1'b1;

            @(posedge PCLK);
            while (!PREADY) @(posedge PCLK);
            PSEL    <= 1'b0;
            PENABLE <= 1'b0;
            PWRITE  <= 1'b0;
        end
    endtask

    // APB Read Task (Setup Phase -> Access Phase -> Sample -> Idle)
    task apb_read(input [7:0] addr, output [31:0] data);
        begin
            @(posedge PCLK);
            PSEL    <= 1'b1;
            PENABLE <= 1'b0;
            PWRITE  <= 1'b0;
            PADDR   <= addr;

            @(posedge PCLK);
            PENABLE <= 1'b1;

            @(posedge PCLK);
            while (!PREADY) @(posedge PCLK);
            #1 data = PRDATA;
            PSEL    <= 1'b0;
            PENABLE <= 1'b0;
        end
    endtask

    // Main Stimulus Sequence
    initial begin
        $dumpfile("apb_uart_dump.vcd");
        $dumpvars(0, apb_uart_tb);

        // Initialize signals and assert reset
        PRESETn = 1'b0;
        PSEL    = 1'b0;
        PENABLE = 1'b0;
        PWRITE  = 1'b0;
        PADDR   = 8'h00;
        PWDATA  = 32'h0;

        #25 PRESETn = 1'b1;
        $display("=== Reset Released ===");

        // --- Transfer 1: 0xA5 ---
        $display("\n[Transfer 1] Writing 0xA5 to TX Register (0x00)...");
        apb_write(8'h00, 32'h0000_00A5);

        apb_read(8'h04, read_val);
        $display("[Transfer 1] Status Register (0x04) = 0x%02h (rx_ready=%b, tx_busy=%b)",
                 read_val[7:0], read_val[0], read_val[1]);

        apb_read(8'h00, read_val);
        $display("[Transfer 1] Read RX Data (0x00) = 0x%02h", read_val[7:0]);

        apb_read(8'h04, read_val);
        $display("[Transfer 1] Status After Read (0x04) = 0x%02h (rx_ready=%b)",
                 read_val[7:0], read_val[0]);

        // --- Transfer 2: 0x3C ---
        #20;
        $display("\n[Transfer 2] Writing 0x3C to TX Register (0x00)...");
        apb_write(8'h00, 32'h0000_003C);

        apb_read(8'h04, read_val);
        $display("[Transfer 2] Status Register (0x04) = 0x%02h (rx_ready=%b, tx_busy=%b)",
                 read_val[7:0], read_val[0], read_val[1]);

        apb_read(8'h00, read_val);
        $display("[Transfer 2] Read RX Data (0x00) = 0x%02h", read_val[7:0]);

        apb_read(8'h04, read_val);
        $display("[Transfer 2] Status After Read (0x04) = 0x%02h (rx_ready=%b)",
                 read_val[7:0], read_val[0]);

        #30;
        $display("\n=== Simulation Completed Successfully ===");
        $finish;
    end

endmodule
