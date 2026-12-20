module apb_uart_top (
    input  wire        PCLK,
    input  wire        PRESETn,
    input  wire        PSEL,
    input  wire        PENABLE,
    input  wire        PWRITE,
    input  wire [7:0]  PADDR,
    input  wire [31:0] PWDATA,
    output wire [31:0] PRDATA,
    output wire        PREADY
);

    // Internal interconnect wires between Bridge and UART
    wire [7:0] tx_data;
    wire       tx_write;
    wire       rx_clear;
    wire [7:0] rx_data;
    wire       rx_ready;
    wire       tx_busy;

    // Instantiate APB-UART Bridge
    apb_uart_bridge u_bridge (
        .PCLK     (PCLK),
        .PRESETn  (PRESETn),
        .PSEL     (PSEL),
        .PENABLE  (PENABLE),
        .PWRITE   (PWRITE),
        .PADDR    (PADDR),
        .PWDATA   (PWDATA),
        .PRDATA   (PRDATA),
        .PREADY   (PREADY),
        .tx_data  (tx_data),
        .tx_write (tx_write),
        .rx_clear (rx_clear),
        .rx_data  (rx_data),
        .rx_ready (rx_ready),
        .tx_busy  (tx_busy)
    );

    // Instantiate UART Peripheral
    uart u_uart (
        .clk      (PCLK),
        .rst_n    (PRESETn),
        .tx_data  (tx_data),
        .tx_write (tx_write),
        .rx_clear (rx_clear),
        .rx_data  (rx_data),
        .rx_ready (rx_ready),
        .tx_busy  (tx_busy)
    );

endmodule
