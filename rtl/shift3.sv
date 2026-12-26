`timescale 1ns/1ps
// Bai 2: thanh ghi dich 3 tang, moi tang W bit: din -> q1 -> q2 -> q3.
module shift3 #(
    parameter int W = 8
) (
    input  logic         clk,
    input  logic         rst,   // reset dong bo, muc cao
    input  logic [W-1:0] din,
    output logic [W-1:0] q1,
    output logic [W-1:0] q2,
    output logic [W-1:0] q3
);
    // TODO (bai 2): viet than module o day.
    always_ff @(posedge clk) begin
    if (rst) begin
        q1 <= '0;
        q2 <= '0;
        q3 <= '0;
    end else begin
        q1 <= din;
        q2 <= q1;
        q3 <= q2;
    end
end
endmodule
