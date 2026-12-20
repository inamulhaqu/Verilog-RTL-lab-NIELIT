module sram_64kx8 (
    input  wire       clk,
    input  wire       we,        // Write Enable (active high)
    input  wire       re,        // Read Enable (active high)
    input  wire [7:0] row_addr,  // 8-bit Row Address (selects 1 of 256 rows)
    input  wire [7:0] col_addr,  // 8-bit Column Address (selects 1 of 256 words in row)
    input  wire [7:0] din,       // 8-bit Write Data Port
    output reg  [7:0] dout       // 8-bit Read Data Output
);

    // 2D Memory Array: 256 rows x 256 words per row, 8 bits per word (64KB total)
    reg [7:0] mem [0:255][0:255];

    // Wire bus holding all 256 words (2048 bits) of the selected row
    wire [7:0] active_row [0:255];

    // Row Readout: Exposes all 256 words in the selected row to the column mux
    genvar c;
    generate
        for (c = 0; c < 256; c = c + 1) begin : row_readout
            assign active_row[c] = mem[row_addr][c];
        end
    endgenerate

    // 256-to-1 Column Multiplexer for Read Operation
    wire [7:0] mux_out;
    assign mux_out = active_row[col_addr];

    // Synchronous Single-Port Read/Write Operation
    always @(posedge clk) begin
        if (we && !re) begin
            // Write 8-bit word using 8-bit row_addr and 8-bit col_addr
            mem[row_addr][col_addr] <= din;
        end 
        else if (re && !we) begin
            // Read 8-bit word selected by the 256-to-1 column mux
            dout <= mux_out;
        end
        else if (we && re) begin
            // Single-port constraint: only one of re or we may be high
            dout <= 8'hXX;
        end
    end

endmodule
