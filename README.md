# Verilog-RTL-lab-NIELIT

RTL Design and functional verification labs using Verilog, Verilator, and GTKWave completed during my internship/training program at **NIELIT Noida**.

## Completed Labs

| Category | Module | Directory | Description |
| :--- | :--- | :--- | :--- |
| **Combinational** | 2-Input AND Gate | `01_combinational/and_gate/` | Basic gate-level/behavioral modeling and testbench |
| **Combinational** | 4x1 Multiplexer | `01_combinational/mux4x1/` | 4-to-1 behavioral multiplexer with 2-bit select line |
| **Sequential** | Ripple Counter | `02_sequential/ripple_counter/` | 4-bit asynchronous ripple counter with reset |
| **Sequential** | 2-Stage CDC Synchronizer | `02_sequential/cdc_synchronizer/` | Dual flip-flop synchronizer to prevent metastability across clock domains |
| **Sequential** | 2-Stage CDC Synchronizer | `02_sequential/cdc_synchronizer/` | Dual flip-flop synchronizer to prevent metastability across clock domains |
| **Memory / Datapath** | Register File | `03_memory/regfile_lab/` | Synchronous multi-port register file design and waveform verification |
| **Communication** | UART Receiver | `04_communication/uart_receiver/` | Serial UART RX module with 2-FF synchronizer and midpoint sampling |
| **Bus Protocols** | APB Timer | `05_bus_protocols/apb_timer/` | Memory-mapped APB countdown timer with Verilator testbench |

## Simulation Flow

Navigate to any module folder and compile with Verilator:

```bash
verilator --binary -j 0 -Wall --trace <design>.v <testbench>.v
./obj_dir/V<top_module>
gtkwave <waveform>.vcd
```

### 06. Memory Architectures
* **64KB (64k x 8-bit) Single-Port SRAM** (`06_memory/sram_64kx8/`)
  * **Architecture:** 256 rows × 256 columns (words), 8-bit word length (512 Kbits total).
  * **Features:** 8-bit row address, 8-bit column address with a 256-to-1 column multiplexer, 8-bit write port, and mutually exclusive single-port read/write controls.
  * **Files:** `sram_64kx8.v` (RTL), `sram_64kx8_tb.v` (Testbench).

### AMBA APB-to-UART Bridge (`05_bus_protocols/apb_uart`)
- **Files:** `uart.v`, `apb_uart_bridge.v`, `apb_uart_top.v`, `apb_uart_tb.v`
- **Description:** Designed, integrated, and verified an AMBA APB slave-to-UART peripheral bridge in Verilog RTL. Decodes two-phase APB Setup/Access bus transfers (`PSEL`, `PENABLE`, `PWRITE`, `PADDR`) to manage memory-mapped TX/RX data (`0x00`) and status flags (`0x04`). Verified loopback byte transfers (`0xA5` and `0x3C`) and flag clearing (`rx_ready`, `rx_clear`) using Verilator and GTKWave.

### Clock Gating Lab (`clock_gating_lab`)
Designed and verified a clock-gated D flip-flop (`ff_with_gating`) alongside a standard D flip-flop (`ff_no_gating`) in Verilog using Verilator and GTKWave. Simulation waveforms confirm that gating the clock when `enable = 0` halts unnecessary flip-flop toggling while preserving state, demonstrating how clock gating cuts dynamic switching power during idle cycles.

### Clock Gating Lab (`clock_gating_lab`)
Designed and verified a clock-gated D flip-flop (`ff_with_gating`) alongside a standard D flip-flop (`ff_no_gating`) in Verilog using Verilator and GTKWave. Simulation waveforms confirm that gating the clock when `enable = 0` halts unnecessary flip-flop toggling while preserving state, demonstrating how clock gating cuts dynamic switching power during idle cycles.
