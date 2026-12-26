`timescale 1ns/1ps
// Bai 5: thanh ghi tich luy 2W bit (giong acc cua mul16).
// Uu tien: clr > cong (khi add = 1 va cond = 1) > giu nguyen.
module accum #(
    parameter int W = 16
) (
    input  logic           clk,
    input  logic           clr,   // 1: acc <= 0
    input  logic           add,   // 1: dang tinh
    input  logic           cond,  // 1: duoc cong (mplier[0] trong mul16)
    input  logic [2*W-1:0] x,
    output logic [2*W-1:0] acc
);
    // TODO (bai 5): viet than module o day.
    always_ff @(posedge clk) begin
    if (clr)
        acc <= '0;
    else if (add && cond)
        acc <= acc + x;
end
endmodule
