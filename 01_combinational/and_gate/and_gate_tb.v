`timescale 1ns/1ps

module and_gate_tb;
    reg a;
    reg b;
    wire y;

    // Connect to the AND gate design
    and_gate uut (
        .a(a),
        .b(b),
        .y(y)
    );

    initial begin
        // Create waveform file for GTKWave
        $dumpfile("and_gate.vcd");
        $dumpvars(0, and_gate_tb);

        // Test all 4 input combinations
        a = 0; b = 0; #10;
        a = 0; b = 1; #10;
        a = 1; b = 0; #10;
        a = 1; b = 1; #10;

        $finish;
    end
endmodule

