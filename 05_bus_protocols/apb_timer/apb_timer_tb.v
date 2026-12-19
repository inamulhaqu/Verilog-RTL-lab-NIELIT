module apb_timer_tb;

    // Parameters
    parameter WIDTH = 8;

    // Testbench Signals
    reg         PCLK;
    reg         PRESETn;
    reg         PSEL;
    reg         PENABLE;
    reg         PWRITE;
    reg  [7:0]  PADDR;
    reg  [31:0] PWDATA;
    wire [31:0] PRDATA;
    wire        timer_done;

    reg  [31:0] read_data;

    // Instantiate the Design Under Test (DUT)
    apb_timer #(
        .WIDTH(WIDTH)
    ) dut (
        .PCLK       (PCLK),
        .PRESETn    (PRESETn),
        .PSEL       (PSEL),
        .PENABLE    (PENABLE),
        .PWRITE     (PWRITE),
        .PADDR      (PADDR),
        .PWDATA     (PWDATA),
        .PRDATA     (PRDATA),
        .timer_done (timer_done)
    );

    // ---------------------------------------------------------
    // Clock Generation: 100 MHz (10 ns period)
    // ---------------------------------------------------------
    initial begin
        PCLK = 1'b0;
        forever #5 PCLK = ~PCLK;
    end

    // ---------------------------------------------------------
    // Task: APB Write Transaction (Setup + Access Phase)
    // ---------------------------------------------------------
    task apb_write(input [7:0] addr, input [31:0] data);
        begin
            // Cycle 1: Setup Phase
            @(posedge PCLK);
            PSEL    <= 1'b1;
            PWRITE  <= 1'b1;
            PENABLE <= 1'b0;
            PADDR   <= addr;
            PWDATA  <= data;

            // Cycle 2: Access Phase
            @(posedge PCLK);
            PENABLE <= 1'b1;

            // End of Transfer
            @(posedge PCLK);
            PSEL    <= 1'b0;
            PENABLE <= 1'b0;
            PWRITE  <= 1'b0;
        end
    endtask

    // ---------------------------------------------------------
    // Task: APB Read Transaction (Setup + Access Phase)
    // ---------------------------------------------------------
    task apb_read(input [7:0] addr, output [31:0] data);
        begin
            // Cycle 1: Setup Phase
            @(posedge PCLK);
            PSEL    <= 1'b1;
            PWRITE  <= 1'b0;
            PENABLE <= 1'b0;
            PADDR   <= addr;

            // Cycle 2: Access Phase
            @(posedge PCLK);
            PENABLE <= 1'b1;

            // Sample PRDATA at the end of Access Phase
            @(posedge PCLK);
            data    = PRDATA;
            PSEL    <= 1'b0;
            PENABLE <= 1'b0;
        end
    endtask

    // ---------------------------------------------------------
    // Stimulus Sequence
    // ---------------------------------------------------------
    initial begin
        // Dump waveforms for GTKWave
        $dumpfile("apb_timer.vcd");
        $dumpvars(0, apb_timer_tb);

        // 1. Initialize & Apply Active-Low Reset
        PRESETn = 1'b0;
        PSEL    = 1'b0;
        PENABLE = 1'b0;
        PWRITE  = 1'b0;
        PADDR   = 8'h00;
        PWDATA  = 32'h0;

        #20;
        PRESETn = 1'b1; // Release reset
        #10;

        // 2. Write Load Value = 5 to Load Register (0x00)
        $display("[%0t] Writing Load Value = 5 to 0x00", $time);
        apb_write(8'h00, 32'd5);

        // Read back 0x00 to verify load register
        apb_read(8'h00, read_data);
        $display("[%0t] Read Load Register (0x00) = %0d", $time, read_data);

        // 3. Start Timer by writing 1 to Control Register (0x04)
        $display("[%0t] Starting Timer (writing 1 to 0x04)", $time);
        apb_write(8'h04, 32'd1);

        // 4. Wait until timer_done goes high
        wait (timer_done == 1'b1);
        $display("[%0t] timer_done asserted!", $time);

        // 5. Read Status Register (0x08)
        apb_read(8'h08, read_data);
        $display("[%0t] Read Status Register (0x08) = %0d", $time, read_data);

        // 6. Clear Status Register by writing 0 to 0x08
        #20;
        $display("[%0t] Clearing timer_done (writing 0 to 0x08)", $time);
        apb_write(8'h08, 32'd0);

        #30;
        $display("[%0t] Simulation Completed.", $time);
        $finish;
    end

endmodule
