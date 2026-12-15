module rf_1w1r_tb;
    reg        clk;
    reg        rst;
    reg        we;
    reg  [3:0] waddr;
    reg  [7:0] wdata;
    reg  [3:0] raddr;
    wire [7:0] rdata;

    rf_1w1r dut (
        .clk(clk), .rst(rst), .we(we),
        .waddr(waddr), .wdata(wdata),
        .raddr(raddr), .rdata(rdata)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("rf_1w1r.vcd");
        $dumpvars(0, rf_1w1r_tb);

        clk = 0; rst = 1; we = 0; waddr = 0; wdata = 0; raddr = 0;
        #12 rst = 0;

        // Write 8'hA5 to register 2
        @(negedge clk);
        we = 1; waddr = 4'd2; wdata = 8'hA5;

        // Write 8'h3C to register 7 while reading register 2
        @(negedge clk);
        we = 1; waddr = 4'd7; wdata = 8'h3C; raddr = 4'd2;

        // Stop writing and read register 7
        @(negedge clk);
        we = 0; raddr = 4'd7;

        #20 $finish;
    end
endmodule
