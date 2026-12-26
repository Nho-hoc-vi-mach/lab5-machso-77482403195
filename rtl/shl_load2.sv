`timescale 1ns/1ps
// Bai 4b: thanh ghi 2W bit dich trai co nap song song (giong mcand cua mul16).
// Nap: din W bit mo rong 0 len 2W bit. Uu tien: load > shift > giu nguyen.
module shl_load2 #(
    parameter int W = 16
) (
    input  logic           clk,
    input  logic           load,  // 1: q <= din mo rong 0
    input  logic           shift, // 1: q dich trai 1 bit, bit thap them 0
    input  logic [W-1:0]   din,
    output logic [2*W-1:0] q
);
    // TODO (bai 4b): viet than module o day.
    always_ff @(posedge clk) begin
    if (load)
        q <= {{W{1'b0}}, din};
    else if (shift)
        q <= q << 1;
end
endmodule
