`timescale 1ns/1ps
// Bai 4a: thanh ghi dich phai co nap song song (giong mplier cua mul16).
// Uu tien: load > shift > giu nguyen.
module shr_load #(
    parameter int W = 16
) (
    input  logic         clk,
    input  logic         load,  // 1: q <= din
    input  logic         shift, // 1: q dich phai 1 bit, bit cao them 0
    input  logic [W-1:0] din,
    output logic [W-1:0] q
);
    // TODO (bai 4a): viet than module o day.
    always_ff @(posedge clk) begin
    if (load)
        q <= din;
    else if (shift)
        q <= q >> 1;
end
endmodule
