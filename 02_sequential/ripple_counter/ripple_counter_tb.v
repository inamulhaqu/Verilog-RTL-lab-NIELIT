module ripple_counter_tb;
    reg clk;
    reg rst;
    wire [3:0] q;

    ripple_counter uut (
        .clk(clk),
        .rst(rst),
        .q(q)
    );

    // Generate clock with 10ns period (toggles every 5ns)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Stimulus and VCD waveform setup
    initial begin
        $dumpfile("ripple_counter.vcd");
        $dumpvars(0, ripple_counter_tb);

        rst = 1;
        #12 rst = 0;   // Release reset so counting begins

        #180;          // Run long enough to see a full 0000 -> 1111 -> 0000 cycle
        $finish;
    end
endmodule
