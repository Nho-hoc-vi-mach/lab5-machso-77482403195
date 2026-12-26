`timescale 1ns/1ps
// Bai 1a: thanh ghi W bit, reset DONG BO muc cao, co enable.
module dff_en #(
    parameter int W = 8
) (
    input  logic         clk,
    input  logic         rst,   // reset dong bo, muc cao
    input  logic         en,    // 1: nap d vao q
    input  logic [W-1:0] d,
    output logic [W-1:0] q
);
    // TODO (bai 1a): viet than module o day.
    always_ff @(posedge clk) begin
	    if (rst) q <= '0;
	    else if (en) q <= d;
    end
endmodule
