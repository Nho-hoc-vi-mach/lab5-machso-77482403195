`timescale 1ns/1ps
// Bai 1b: thanh ghi W bit, reset KHONG DONG BO muc cao, co enable.
module dff_arst #(
    parameter int W = 8
) (
    input  logic         clk,
    input  logic         rst,   // reset khong dong bo, muc cao
    input  logic         en,    // 1: nap d vao q
    input  logic [W-1:0] d,
    output logic [W-1:0] q
);
    // TODO (bai 1b): viet than module o day.
    always_ff @(posedge clk or posedge rst) begin
    if (rst) q <= '0;
    else if (en) q <= d;
end

endmodule
