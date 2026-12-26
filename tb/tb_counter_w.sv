`timescale 1ns/1ps
// Testbench tu kiem tra cho counter_w - giang vien phat san, khong sua.
// Ba bo dem chay cung luc: W = 16 (dem 0..15), W = 10 (0..9), W = 5 (0..4).
// en ngau nhien (3/4 so chu ky bang 1). Kiem tra cnt va last sau moi canh len.
module tb_counter_w;
    localparam int W1 = 16, W2 = 10, W3 = 5;
    localparam int C1 = $clog2(W1), C2 = $clog2(W2), C3 = $clog2(W3);

    logic          clk = 0;
    logic          rst, en;
    logic [C1-1:0] cnt1;
    logic [C2-1:0] cnt2;
    logic [C3-1:0] cnt3;
    logic          last1, last2, last3;
    int            m1, m2, m3;          // mo hinh: gia tri dem mong doi
    int            errors = 0;
    int            chu_ky = 0;
    int unsigned   r;

    counter_w #(.W(W1)) u1 (.clk(clk), .rst(rst), .en(en), .cnt(cnt1), .last(last1));
    counter_w #(.W(W2)) u2 (.clk(clk), .rst(rst), .en(en), .cnt(cnt2), .last(last2));
    counter_w #(.W(W3)) u3 (.clk(clk), .rst(rst), .en(en), .cnt(cnt3), .last(last3));

    always #5 clk = ~clk;

    task automatic kiem_tra;
        if (cnt1 !== m1[C1-1:0] || last1 !== (m1 == W1 - 1)) begin
            errors = errors + 1;
            if (errors <= 10)
                $display("LOI W=16 chu ky %0d: cnt=%0d last=%b, mong doi cnt=%0d last=%b",
                         chu_ky, cnt1, last1, m1, (m1 == W1 - 1));
        end
        if (cnt2 !== m2[C2-1:0] || last2 !== (m2 == W2 - 1)) begin
            errors = errors + 1;
            if (errors <= 10)
                $display("LOI W=10 chu ky %0d: cnt=%0d last=%b, mong doi cnt=%0d last=%b",
                         chu_ky, cnt2, last2, m2, (m2 == W2 - 1));
        end
        if (cnt3 !== m3[C3-1:0] || last3 !== (m3 == W3 - 1)) begin
            errors = errors + 1;
            if (errors <= 10)
                $display("LOI W=5 chu ky %0d: cnt=%0d last=%b, mong doi cnt=%0d last=%b",
                         chu_ky, cnt3, last3, m3, (m3 == W3 - 1));
        end
    endtask

    initial begin
        $dumpfile("sim/counter_w.vcd");
        $dumpvars(0, tb_counter_w);

        rst = 1; en = 1;
        @(posedge clk); #1;
        m1 = 0; m2 = 0; m3 = 0;
        kiem_tra;

        @(negedge clk); rst = 0;
        repeat (80) begin
            r  = $urandom;
            en = (r[1:0] != 2'b00);
            @(posedge clk); #1;
            chu_ky = chu_ky + 1;
            if (en) begin
                m1 = (m1 == W1 - 1) ? 0 : m1 + 1;
                m2 = (m2 == W2 - 1) ? 0 : m2 + 1;
                m3 = (m3 == W3 - 1) ? 0 : m3 + 1;
            end
            kiem_tra;
            @(negedge clk);
        end

        // reset giua chung: ca ba ve 0
        rst = 1;
        @(posedge clk); #1;
        m1 = 0; m2 = 0; m3 = 0;
        kiem_tra;

        if (errors == 0) $display("PASS: counter_w dung voi W = 16, 10, 5");
        else             $display("FAIL: counter_w co %0d loi", errors);
        $finish;
    end
endmodule
