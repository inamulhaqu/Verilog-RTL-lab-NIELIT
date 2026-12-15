module jk_ff (
    input preset,   // Asynchronous preset (active high)
    input clk,
    input j,
    input k,
    output reg q,
    output qn
);

    assign qn = ~q;

    always @(posedge clk or posedge preset) begin
        if (preset)
            q <= 1'b1;          // Asynchronous Preset
        else begin
            case ({j, k})
                2'b00: q <= q;      // Hold
                2'b01: q <= 1'b0;   // Reset
                2'b10: q <= 1'b1;   // Set
                2'b11: q <= ~q;     // Toggle i.e invert
            endcase
        end
    end

    endmodule
