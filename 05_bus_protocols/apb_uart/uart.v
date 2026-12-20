module uart (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] tx_data,
    input  wire       tx_write,
    input  wire       rx_clear,
    output reg  [7:0] rx_data,
    output reg        rx_ready,
    output reg        tx_busy
);

    reg [7:0] tx_reg;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tx_reg   <= 8'h00;
            rx_data  <= 8'h00;
            rx_ready <= 1'b0;
            tx_busy  <= 1'b0;
        end else begin
            // Clear rx_ready when the bridge reads the received byte
            if (rx_clear) begin
                rx_ready <= 1'b0;
            end

            // Capture TX byte and immediately forward to RX output register
            if (tx_write) begin
                tx_reg   <= tx_data;
                tx_busy  <= 1'b1;
                rx_data  <= tx_data;
                rx_ready <= 1'b1;
            end else begin
                tx_busy  <= 1'b0;
            end
        end
    end

endmodule
