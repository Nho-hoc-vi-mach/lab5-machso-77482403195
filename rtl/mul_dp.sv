`timescale 1ns/1ps
// Bai 6: datapath bo nhan dich-va-cong ghep tu cac module bai 3, 4, 5.
// Testbench dong vai bo dieu khien: load = 1 mot chu ky, roi calc = 1 dung W chu ky.
module mul_dp #(
    parameter int W  = 16,
    parameter int CW = (W > 1) ? $clog2(W) : 1
) (
    input  logic           clk,
    input  logic           load,    // nap a, b; xoa acc va cnt
    input  logic           calc,    // tinh mot buoc
    input  logic [W-1:0]   a,
    input  logic [W-1:0]   b,
    output logic [2*W-1:0] p,       // tich
    output logic [W-1:0]   mplier,  // phan con lai cua b
    output logic [CW-1:0]  cnt,     // so buoc da tinh
    output logic           last     // 1 o buoc cuoi
);
    logic [2*W-1:0] mcand;   // noi u_mcand.q voi u_acc.x

    // TODO (bai 6): goi 4 module con u_mplier, u_mcand, u_acc, u_cnt va noi day.
    shr_load #(.W(W)) u_mplier (
    .clk(clk),
    .load(load),
    .shift(calc),
    .din(b),
    .q(mplier)
);

shl_load2 #(.W(W)) u_mcand (
    .clk(clk),
    .load(load),
    .shift(calc),
    .din(a),
    .q(mcand)
);

accum #(.W(W)) u_acc (
    .clk(clk),
    .clr(load),
    .add(calc),
    .cond(mplier[0]),
    .x(mcand),
    .acc(p)
);

counter_w #(.W(W), .CW(CW)) u_cnt (
    .clk(clk),
    .rst(load),
    .en(calc),
    .cnt(cnt),
    .last(last)
);
endmodule
