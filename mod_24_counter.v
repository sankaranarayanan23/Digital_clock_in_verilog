`timescale 1ns / 1ps
////////////////////////////////////////////////////////////////////////////////
// Module Name: mod_24_counter
// Description: Counts 0–23. carry_out pulses HIGH for one clock cycle
//              when the counter is at 23 (i.e., it will roll over on the
//              next rising edge).
////////////////////////////////////////////////////////////////////////////////

module mod_24_counter (
    input  wire       clk,
    input  wire       reset,
    input  wire       enable,       // count only when enable is HIGH
    output reg  [4:0] count,
    output wire       carry_out     // 1-cycle pulse: HIGH when count == 23 AND enabled
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            count <= 5'd0;
        else if (enable) begin
            if (count == 5'd23)
                count <= 5'd0;
            else
                count <= count + 1;
        end
    end

    assign carry_out = enable && (count == 5'd23);

endmodule
