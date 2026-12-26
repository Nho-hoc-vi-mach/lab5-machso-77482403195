`timescale 1ns/1ps
// Bai 3: bo dem 0, 1, ..., W-1, 0, ... khi en = 1. last = 1 khi cnt = W-1.
module counter_w #(
    parameter int W  = 16,
    parameter int CW = (W > 1) ? $clog2(W) : 1
) (
    input  logic          clk,
    input  logic          rst,   // reset dong bo, muc cao
    input  logic          en,    // 1: dem
    output logic [CW-1:0] cnt,
    output logic          last   // 1 khi cnt = W-1
);
    // TODO (bai 3): viet than module o day.
    localparam int LAST = W - 1;

assign last = (cnt == LAST[CW-1:0]);

always_ff @(posedge clk) begin
    if (rst)
        cnt <= '0;
    else if (en) begin
        if (last)
            cnt <= '0;
        else
            cnt <= cnt + 1'b1;
    end
end
endmodule
