module mux4x1_tb;
    reg  [3:0] in;
    reg  [1:0] sel;
    wire       out;

    mux4x1 uut (
        .in(in),
        .sel(sel),
        .out(out)
    );

    initial begin
        $dumpfile("mux4x1.vcd");
        $dumpvars(0, mux4x1_tb);

        in = 4'b1010; // in[3]=1, in[2]=0, in[1]=1, in[0]=0

        sel = 2'b00; #10; // Expect out = 0 (in[0])
        sel = 2'b01; #10; // Expect out = 1 (in[1])
        sel = 2'b10; #10; // Expect out = 0 (in[2])
        sel = 2'b11; #10; // Expect out = 1 (in[3])

        $finish;
    end
endmodule
