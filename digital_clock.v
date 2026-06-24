`timescale 1ns / 1ps
////////////////////////////////////////////////////////////////////////////////
// Module Name: digital_clock
// Description: Digital clock using a single shared clock and enable-based
//              chaining instead of ripple clocking.
//              All three counters share the same clk and reset.
//              carry signals are used as ENABLES, not as clocks.
////////////////////////////////////////////////////////////////////////////////

module digital_clock (
    input  wire       clk,
    input  wire       reset,
    output wire [5:0] seconds,
    output wire [5:0] minutes,
    output wire [4:0] hours
);
    wire carry_sec;   // HIGH for 1 cycle when seconds == 59
    wire carry_min;   // HIGH for 1 cycle when minutes == 59 (and carry_sec is active)

    // Seconds: always enabled (ticks every clock cycle)
    mod_60_counter seconds_counter (
        .clk      (clk),
        .reset    (reset),
        .enable   (1'b1),        // always counting
        .count    (seconds),
        .carry_out(carry_sec)
    );

    // Minutes: enabled only when seconds carry fires
    mod_60_counter minutes_counter (
        .clk      (clk),
        .reset    (reset),
        .enable   (carry_sec),   // advances once per minute
        .count    (minutes),
        .carry_out(carry_min)
    );

    // Hours: enabled only when minutes carry fires
    mod_24_counter hours_counter (
        .clk      (clk),
        .reset    (reset),
        .enable   (carry_min),   // advances once per hour
        .count    (hours),
        .carry_out()             // not used (24-hour wrap handled internally)
    );

endmodule
