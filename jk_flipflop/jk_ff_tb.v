module jk_ff_tb;

    // Testbench signals
    reg preset;
    reg clk;
    reg j;
    reg k;
    wire q;
    wire qn;

    // Instantiate the Design Under Test (DUT)
    jk_ff dut (
        .preset(preset),
        .clk(clk),
        .j(j),
        .k(k),
        .q(q),
        .qn(qn)
    );

    // Clock generation: 10ns period (toggles every 5ns)
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Stimulus and VCD dump
    initial begin
        $dumpfile("jk_ff.vcd");
        $dumpvars(0, jk_ff_tb);
	$monitor("Time=%0t | preset=%b clk=%b j=%b k=%b | q=%b qn=%b", $time, preset, clk, j, k, q, qn);

        // Initialize inputs and assert asynchronous preset
        preset = 1'b1;
        j = 1'b0;
        k = 1'b0;
        #12;

        // Release preset (q should remain 1 from preset)
        preset = 1'b0;

        // 1. Hold state (J=0, K=0) -> q stays 1
        j = 1'b0; k = 1'b0;
        #10;

        // 2. Reset state (J=0, K=1) -> q becomes 0
        j = 1'b0; k = 1'b1;
        #10;

        // 3. Set state (J=1, K=0) -> q becomes 1
        j = 1'b1; k = 1'b0;
        #10;

        // 4. Toggle state (J=1, K=1) -> q toggles on each posedge clk
        j = 1'b1; k = 1'b1;
        #20;

        // 5. Test asynchronous preset mid-operation
        preset = 1'b1;
        #10;
        preset = 1'b0;
        #10;

        $finish;
    end

endmodule
