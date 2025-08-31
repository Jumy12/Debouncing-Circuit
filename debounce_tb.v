`timescale 1ns/1ps

module debounce_tb;

  // DUT signals
  reg clk, rst, sw;
  wire debounced_out;

  // Counters for summary
  integer pass_count = 0;
  integer fail_count = 0;

  // Instantiate DUT
  debounce dut (
    .clk(clk),
    .rst(rst),
    .sw(sw),
    .debounced_out(debounced_out)
  );

  // Clock generation: 20 ns period (50 MHz)
  initial begin
    clk = 0;
    forever #10 clk = ~clk;   // Toggle every 10 ns → 20 ns period
  end

  // Task for checking results
  task check_output;
    input expected;
    input [8*32-1:0] testname;  // up to 32 chars
    begin
      if (debounced_out === expected) begin
        $display(" TEST PASSED: %s at t=%0t ns (debounced_out=%b)", testname, $time, debounced_out);
        pass_count = pass_count + 1;
      end
      else begin
        $display(" TEST FAILED: %s at t=%0t ns (expected=%b, got=%b)", testname, $time, expected, debounced_out);
        fail_count = fail_count + 1;
      end
    end
  endtask

  // Stimulus
  initial begin
    // Initialize
    rst = 1;
    sw  = 0;
    #100;          // Hold reset for 100 ns
    rst = 0;

// === TEST 1: Bouncy press ===
// Goal: input bounces, but final state is stable HIGH → expect debounced_out = 1
#200  sw = 1;   // press
#40   sw = 0;   // bounce
#40   sw = 1;   // bounce up
#40   sw = 0;   // bounce down
#40   sw = 1;   // final stable HIGH
#10000;         // wait enough for 3 m_ticks
check_output(1, "Bouncy press");


// === TEST 2: Bouncy release ===
// Goal: input bounces, but final state is stable LOW → expect debounced_out = 0
#200  sw = 0;   // release
#40   sw = 1;   // bounce
#40   sw = 0;   // bounce down
#40   sw = 1;   // bounce up
#40   sw = 0;   // final stable LOW
#10000;         // wait enough for 3 m_ticks
check_output(0, "Bouncy release");


    // === TEST 3: Clean press ===
    #500 sw = 1;
    #5000;         // wait > debounce window
    check_output(1, "Clean press");

    // === TEST 4: Clean release ===
    #500 sw = 0;
    #5000;         // wait > debounce window
    check_output(0, "Clean release");

    // Final summary
    $display("======================================");
    $display("TEST SUMMARY: %0d PASSED, %0d FAILED", pass_count, fail_count);
    $display("======================================");

    $finish;
  end

  // Dump waves
  initial begin
    $dumpfile("debounce_tb.vcd");
    $dumpvars(0, debounce_tb);
  end

endmodule
