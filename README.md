# Verilog-RTL-lab-NIELIT

RTL Design and functional verification labs using Verilog, Verilator, and GTKWave completed during my internship/training program at **NIELIT Noida**.

## Completed Labs

| Category | Module | Directory | Description |
| :--- | :--- | :--- | :--- |
| **Combinational** | 2-Input AND Gate | `01_combinational/and_gate/` | Basic gate-level/behavioral modeling and testbench |
| **Combinational** | 4x1 Multiplexer | `01_combinational/mux4x1/` | 4-to-1 behavioral multiplexer with 2-bit select line |
| **Sequential** | Ripple Counter | `02_sequential/ripple_counter/` | 4-bit asynchronous ripple counter with reset |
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
