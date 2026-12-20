module apb_uart_bridge (
    // APB Slave Interface
    input  wire        PCLK,
    input  wire        PRESETn,
    input  wire        PSEL,
    input  wire        PENABLE,
    input  wire        PWRITE,
    input  wire [7:0]  PADDR,
    input  wire [31:0] PWDATA,
    output reg  [31:0] PRDATA,
    output wire        PREADY,

    // UART Control Interface
    output reg  [7:0]  tx_data,
    output reg         tx_write,
    output reg         rx_clear,
    input  wire [7:0]  rx_data,
    input  wire        rx_ready,
    input  wire        tx_busy
);

    // Zero wait-state APB slave
    assign PREADY = 1'b1;

    // Valid APB Access phase detection
    wire apb_access = PSEL && PENABLE && PREADY;

    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            tx_data  <= 8'h00;
            tx_write <= 1'b0;
            rx_clear <= 1'b0;
            PRDATA   <= 32'h0000_0000;
        end else begin
            // Default single-cycle pulses
            tx_write <= 1'b0;
            rx_clear <= 1'b0;

            if (apb_access) begin
                if (PWRITE) begin
                    // APB Write Transaction
                    if (PADDR == 8'h00) begin
                        tx_data  <= PWDATA[7:0];
                        tx_write <= 1'b1;
                    end
                end else begin
                    // APB Read Transaction
                    case (PADDR)
                        8'h00: begin
                            PRDATA   <= {24'h000000, rx_data};
                            rx_clear <= 1'b1;
                        end
                        8'h04: begin
                            PRDATA   <= {30'd0, tx_busy, rx_ready};
                        end
                        default: begin
                            PRDATA   <= 32'h0000_0000;
                        end
                    endcase
                end
            end
        end
    end

endmodule
