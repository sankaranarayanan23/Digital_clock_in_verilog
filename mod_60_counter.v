`timescale 1ns / 1ps
////////////////////////////////////////////////////////////////////////////////
// Module Name: mod_60_counter
// Description: Counts 0–59. carry_out pulses HIGH for one clock cycle
//              when the counter is at 59 (i.e., it will roll over on the
//              next rising edge). This gives a clean, glitch-free enable
//              pulse for the downstream counter.
////////////////////////////////////////////////////////////////////////////////

module mod_60_counter (
    input  wire       clk,
    input  wire       reset,
    input  wire       enable,       // count only when enable is HIGH
    output reg  [5:0] count,
    output wire       carry_out     // 1-cycle pulse: HIGH when count == 59 AND enabled
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            count <= 6'd0;
        else if (enable) begin
            if (count == 6'd59)
                count <= 6'd0;
            else
                count <= count + 1;
        end
    end

    // carry_out is HIGH for exactly one cycle: when count hits 59 and enable is active.
    // Downstream logic uses this as its enable signal.
    assign carry_out = enable && (count == 6'd59);

endmodule
