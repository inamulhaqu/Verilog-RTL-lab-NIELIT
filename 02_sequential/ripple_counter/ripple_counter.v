module t_ff (
    input wire clk,
    input wire rst,
    output reg q
);
    // Triggers on the negative edge of clk (or asynchronous active-high reset)
    always @(negedge clk or posedge rst) begin
        if (rst)
            q <= 1'b0;
        else
            q <= ~q;
    end
endmodule

module ripple_counter (
    input wire clk,
    input wire rst,
    output wire [3:0] q
);
    // Cascaded T flip-flops: each output clocks the next stage
    t_ff ff0 (.clk(clk),  .rst(rst), .q(q[0]));
    t_ff ff1 (.clk(q[0]), .rst(rst), .q(q[1]));
    t_ff ff2 (.clk(q[1]), .rst(rst), .q(q[2]));
    t_ff ff3 (.clk(q[2]), .rst(rst), .q(q[3]));
endmodule
