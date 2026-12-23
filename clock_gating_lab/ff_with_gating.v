module ff_with_gating (
    input  wire clk,
    input  wire rst,
    input  wire d,
    input  wire enable,
    output reg  q
);

    wire gated_clk;

    // Gate the clock using the enable signal
    assign gated_clk = clk & enable;

    always @(posedge gated_clk) begin
        if (rst)
            q <= 1'b0;
        else
            q <= d;
    end

endmodule
