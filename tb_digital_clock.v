`timescale 1ns / 1ps
////////////////////////////////////////////////////////////////////////////////
// Module Name: tb_digital_clock
// Description: Testbench for the digital clock.
//              Clock period = 1000 ns (1 µs), so 1 simulated second = 1 cycle.
//              Full 24-hour wrap = 86400 cycles = 86,400,000 ns.
////////////////////////////////////////////////////////////////////////////////

module tb_digital_clock;
    reg        clk;
    reg        reset;
    wire [5:0] seconds;
    wire [5:0] minutes;
    wire [4:0] hours;

    // Instantiate DUT
    digital_clock uut (
        .clk    (clk),
        .reset  (reset),
        .seconds(seconds),
        .minutes(minutes),
        .hours  (hours)
    );

    // Clock: period = 1000 ns
    initial clk = 0;
    always #500 clk = ~clk;

    // Reset: assert for 2 full clock cycles then deassert
    initial begin
        reset = 1;
        #2000;          // hold reset for 2 cycles
        reset = 0;
    end

    // Monitor: print every time any output changes
    initial begin
        $monitor("Time=%0t ns | Hours=%02d | Minutes=%02d | Seconds=%02d",
                 $time, hours, minutes, seconds);
    end

    // Validation: wait for reset to clear, then check key transitions
    initial begin
        // Wait for reset to deassert
        @(negedge reset);
        @(posedge clk); // align to next rising edge after reset

        // ---- Check: first minute rollover ----
        // Seconds counts 0..59 = 60 cycles; minutes should be 1 after 60 posedges
        repeat (59) @(posedge clk);
        #1; // small delay for signals to settle
        if (minutes == 6'd1 && seconds == 6'd0)
            $display("PASS: minutes incremented to 1 correctly.");
        else
            $display("FAIL: first minute tick — expected min=1,sec=0 got min=%0d,sec=%0d",
                     minutes, seconds);

        // ---- Check: first hour rollover ----
        // 60 minutes * 60 seconds = 3600 cycles total; we've done 60 so far
        repeat (3540) @(posedge clk);
        #1;
        if (hours == 5'd1 && minutes == 6'd0 && seconds == 6'd0)
            $display("PASS: hours incremented to 1 correctly.");
        else
            $display("FAIL: first hour tick — expected h=1,m=0,s=0 got h=%0d,m=%0d,s=%0d",
                     hours, minutes, seconds);

        // ---- Check: 24-hour rollover ----
        // 24 hours = 86400 cycles total; we've done 3600 so far
        repeat (82800) @(posedge clk);
        #1;
        if (hours == 5'd0 && minutes == 6'd0 && seconds == 6'd0)
            $display("PASS: 24-hour wrap-around correct.");
        else
            $display("FAIL: 24-hour wrap — expected h=0,m=0,s=0 got h=%0d,m=%0d,s=%0d",
                     hours, minutes, seconds);

        $finish;
    end

endmodule
