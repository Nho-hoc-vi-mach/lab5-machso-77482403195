`timescale 1ns/1ps
// Testbench tu kiem tra cho mul_dp - giang vien phat san, khong sua.
// Testbench dong vai bo dieu khien: load = 1 trong 1 chu ky, roi calc = 1 dung W chu ky.
// Truoc moi canh len cua pha tinh: cnt = so buoc da tinh, last = 1 chi o buoc cuoi.
// Sau W buoc: p = a * b, mplier = 0. 6 phep nhan co chu dich + 50 phep ngau nhien.
module tb_mul_dp;
    localparam int W  = 16;
    localparam int CW = $clog2(W);

    logic           clk = 0;
    logic           load, calc;
    logic [W-1:0]   a, b, mplier;
    logic [2*W-1:0] p, expected;
    logic [CW-1:0]  cnt;
    logic           last;
    int             errors = 0;
    int             n = 0;
    int unsigned    r;

    mul_dp #(.W(W)) dut (
        .clk(clk), .load(load), .calc(calc), .a(a), .b(b),
        .p(p), .mplier(mplier), .cnt(cnt), .last(last)
    );

    always #5 clk = ~clk;

    task automatic loi(input logic [W-1:0] x, input logic [W-1:0] y, input int k);
        errors = errors + 1;
        if (errors <= 10)
            $display("LOI a=0x%h b=0x%h buoc %0d: cnt=%0d last=%b p=0x%h mplier=0x%h",
                     x, y, k, cnt, last, p, mplier);
    endtask

    task automatic nhan(input logic [W-1:0] x, input logic [W-1:0] y);
        @(negedge clk);
        a = x; b = y; load = 1; calc = 0;
        @(negedge clk);
        load = 0; calc = 1;
        for (int k = 0; k < W; k++) begin
            if (cnt !== k[CW-1:0] || last !== (k == W - 1)) loi(x, y, k);
            @(negedge clk);
        end
        calc = 0;
        expected = {{W{1'b0}}, x} * {{W{1'b0}}, y};
        n = n + 1;
        if (p !== expected || mplier !== '0) begin
            errors = errors + 1;
            if (errors <= 10)
                $display("LOI: a=0x%h b=0x%h p=0x%h mong doi 0x%h (mplier=0x%h)",
                         x, y, p, expected, mplier);
        end
    endtask

    initial begin
        $dumpfile("sim/mul_dp.vcd");
        $dumpvars(0, tb_mul_dp);
        load = 0; calc = 0; a = '0; b = '0;
        repeat (2) @(posedge clk);

        nhan(16'd13,    16'd11);
        nhan(16'd0,     16'd0);
        nhan(16'd1,     16'd1);
        nhan(16'hFFFF,  16'hFFFF);
        nhan(16'h8000,  16'd2);
        nhan(16'd3,     16'h8001);
        repeat (50) begin
            r = $urandom;
            nhan(r[15:0], r[31:16]);
        end

        if (errors == 0) $display("PASS: mul_dp %0d/%0d phep nhan dung", n, n);
        else             $display("FAIL: mul_dp co %0d loi trong %0d phep nhan", errors, n);
        $finish;
    end
endmodule
