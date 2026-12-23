module ff_tb;

    reg  clk;
    reg  rst;
    reg  d;
    reg  enable;

    wire q_nogate;
    wire q_gate;

    // 10 ns clock period (100 MHz)
    always #5 clk = ~clk;

    // Instantiate Regular Flip-Flop
    ff_no_gating u1 (
        .clk (clk),
        .rst (rst),
        .d   (d),
        .q   (q_nogate)
    );

    // Instantiate Clock-Gated Flip-Flop
    ff_with_gating u2 (
        .clk    (clk),
        .enable (enable),
        .rst    (rst),
        .d      (d),
        .q      (q_gate)
    );

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, ff_tb);

        // Monitor signals so outputs are consumed and visible in terminal
        $monitor("t=%0t | rst=%b enable=%b d=%b | q_nogate=%b q_gate=%b",
                 $time, rst, enable, d, q_nogate, q_gate);

        // Initialize all testbench regs here to avoid PROCASSINIT
        clk    = 0;
        rst    = 1;
        enable = 1;
        d      = 0;
        #12;
        rst    = 0;

        // Enable = 1: Both flip-flops track input 'd'
        #8  d = 1;
        #10 d = 0;
        #10 d = 1;

        // Enable = 0 (Clock Gated): 'd' changes, but only q_nogate updates
        #10 enable = 0;
        #10 d = 0;
        #10 d = 1;
        #10 d = 0;

        // Enable = 1 again: q_gate resumes tracking 'd'
        #10 enable = 1;
        #10 d = 1;
        #20;

        $finish;
    end

endmodule
