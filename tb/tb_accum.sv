`timescale 1ns/1ps
// Testbench tu kiem tra cho accum - giang vien phat san, khong sua.
// Buoc 1: xoa; 2: cong khi add = cond = 1; 3: khong cong khi cond = 0 hoac add = 0;
// 4: clr uu tien hon add; 5: tran 2W bit (bo bit nho); 6: 80 chu ky ngau nhien.
module tb_accum;
    localparam int W = 16;

    logic           clk = 0;
    logic           clr, add, cond;
    logic [2*W-1:0] x, acc, e;
    int             errors = 0;
    int             buoc = 0;
    int unsigned    r1, r2;

    accum #(.W(W)) dut (.clk(clk), .clr(clr), .add(add), .cond(cond), .x(x), .acc(acc));

    always #5 clk = ~clk;

    task automatic kiem_tra;
        if (acc !== e) begin
            errors = errors + 1;
            if (errors <= 10)
                $display("LOI buoc %0d: acc=0x%h, mong doi 0x%h (t=%0t)", buoc, acc, e, $time);
        end
    endtask

    task automatic chu_ky(input logic c, input logic ad, input logic cd, input logic [2*W-1:0] v);
        @(negedge clk);
        clr = c; add = ad; cond = cd; x = v;
        @(posedge clk); #1;
        if (c)              e = '0;
        else if (ad && cd)  e = e + v;
        kiem_tra;
    endtask

    initial begin
        $dumpfile("sim/accum.vcd");
        $dumpvars(0, tb_accum);
        clr = 0; add = 0; cond = 0; x = '0;

        buoc = 1; chu_ky(1, 0, 0, 32'h0000_0000);
        buoc = 2; chu_ky(0, 1, 1, 32'h0000_000D);
                  chu_ky(0, 1, 1, 32'h0000_001A);
        buoc = 3; chu_ky(0, 1, 0, 32'h0000_0034);
                  chu_ky(0, 0, 1, 32'h0000_0034);
                  chu_ky(0, 1, 1, 32'h0000_0068);   // 13 x 11: acc = 0x8f
        buoc = 4; chu_ky(1, 1, 1, 32'h1234_5678);
        buoc = 5; chu_ky(0, 1, 1, 32'hFFFF_FFFF);
                  chu_ky(0, 1, 1, 32'h0000_0002);   // 0xFFFFFFFF + 2 = 0x00000001
        buoc = 6;
        repeat (80) begin
            r1 = $urandom;
            r2 = $urandom;
            chu_ky((r1[3:0] == 4'h0), r1[4], r1[5], r2);
        end

        if (errors == 0) $display("PASS: accum xoa, cong co dieu kien va giu dung");
        else             $display("FAIL: accum co %0d loi", errors);
        $finish;
    end
endmodule
