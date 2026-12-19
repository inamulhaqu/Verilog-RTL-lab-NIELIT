module apb_timer #(
    parameter WIDTH = 8 // Counter width
)(
    // APB Interface Signals
    input  wire        PCLK,
    input  wire        PRESETn,
    input  wire        PSEL,
    input  wire        PENABLE,
    input  wire        PWRITE,
    input  wire [7:0]  PADDR,
    input  wire [31:0] PWDATA,
    output reg  [31:0] PRDATA,

    // Timer Status Output
    output wire        timer_done
);

    // Internal Registers
    reg [WIDTH-1:0] load_reg;      // 0x00: Stores initial countdown value
    reg             ctrl_start;    // 0x04: bit[0] -> 1 = start, 0 = stop
    reg             status_done;   // 0x08: bit[0] -> 1 = countdown finished
    reg [WIDTH-1:0] count;         // Internal down-counter

    // Connect internal status flag to top-level output pin
    assign timer_done = status_done;

    // ---------------------------------------------------------
    // 1. APB Write Logic & Countdown Timer Operation
    // ---------------------------------------------------------
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            load_reg    <= {WIDTH{1'b0}};
            ctrl_start  <= 1'b0;
            status_done <= 1'b0;
            count       <= {WIDTH{1'b0}};
        end else begin
            // APB Write Transaction (Access Phase: PSEL & PENABLE & PWRITE)
            if (PSEL && PENABLE && PWRITE) begin
                case (PADDR)
                    8'h00: begin
                        load_reg <= PWDATA[WIDTH-1:0];
                        count    <= PWDATA[WIDTH-1:0]; // Preload counter
                    end
                    8'h04: begin
                        ctrl_start <= PWDATA[0];
                        // Clear done flag and reload if starting fresh
                        if (PWDATA[0] && status_done) begin
                            status_done <= 1'b0;
                            count       <= load_reg;
                        end
                    end
                    8'h08: begin
                        // Allow software to clear timer_done by writing 0
                        if (PWDATA[0] == 1'b0)
                            status_done <= 1'b0;
                    end
                    default: ; // Ignore writes to unmapped addresses
                endcase
            end 
            // Timer Countdown Logic (runs when enabled and not currently being written)
            else if (ctrl_start) begin
                if (count > 0) begin
                    count       <= count - 1'b1;
                    status_done <= 1'b0;
                end else begin
                    status_done <= 1'b1; // Reached 0 -> assert done
                    ctrl_start  <= 1'b0; // Stop timer automatically
                end
            end
        end
    end

    // ---------------------------------------------------------
    // 2. APB Read Logic
    // ---------------------------------------------------------
    always @(*) begin
        if (PSEL && !PWRITE) begin
            case (PADDR)
                8'h00:   PRDATA = {{(32-WIDTH){1'b0}}, load_reg};
                8'h04:   PRDATA = {31'b0, ctrl_start};
                8'h08:   PRDATA = {31'b0, status_done};
                default: PRDATA = 32'h0000_0000;
            endcase
        end else begin
            PRDATA = 32'h0000_0000;
        end
    end

endmodule
