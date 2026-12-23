set -e

# Compile Verilog files with Verilator (binary build with VCD tracing)
verilator --binary --trace -Wall ff_no_gating.v ff_with_gating.v ff_tb.v --top-module ff_tb

# Run the compiled simulation to generate dump.vcd
./obj_dir/Vff_tb

# Open the waveform in GTKWave
gtkwave dump.vcd &
