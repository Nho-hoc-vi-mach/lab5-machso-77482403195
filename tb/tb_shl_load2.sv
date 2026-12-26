`timescale 1ns/1ps
// Testbench tu kiem tra cho shl_load2 - giang vien phat san, khong sua.
// Buoc 1: nap a = 0xFFFF roi dich 16 lan (kiem tra tung lan, bit cao khong duoc mat);
// buoc 2: load va shift cung luc (load thang); buoc 3: giu; buoc 4: 60 chu ky ngau nhien.
module tb_shl_load2;
    localparam int W = 16;

    logic           clk = 0;
    logic           load, shift;
    logic [W-1:0]   din;
    logic [2*W-1:0] q, e;
    int             errors = 0;
    int             buoc = 0;
    int unsigned    r;

    shl_load2 #(.W(W)) dut (.clk(clk), .load(load), .shift(shift), .din(din), .q(q));

    always #5 clk = ~clk;

    task automatic kiem_tra;
        if (q !== e) begin
            errors = errors + 1;
            if (errors <= 10)
                $display("LOI buoc %0d: q=0x%h, mong doi 0x%h (t=%0t)", buoc, q, e, $time);
        end
    endtask

    task automatic chu_ky(input logic ld, input logic sh, input logic [W-1:0] x);
        @(negedge clk);
        load = ld; shift = sh; din = x;
        @(posedge clk); #1;
        if (ld)      e = {{W{1'b0}}, x};
        else if (sh) e = e << 1;
        kiem_tra;
    endtask

    initial begin
        $dumpfile("sim/shl_load2.vcd");
        $dumpvars(0, tb_shl_load2);
        load = 0; shift = 0; din = '0;

        buoc = 1;
        chu_ky(1, 0, 16'hFFFF);
        repeat (W) chu_ky(0, 1, 16'h0000);

        buoc = 2;
        chu_ky(1, 1, 16'h8001);

        buoc = 3;
        repeat (3) chu_ky(0, 0, 16'h1234);

        buoc = 4;
        repeat (60) begin
            r = $urandom;
            chu_ky((r[2:0] == 3'b000), r[3], r[31:16]);
        end

        if (errors == 0) $display("PASS: shl_load2 nap, dich trai va giu dung");
        else             $display("FAIL: shl_load2 co %0d loi", errors);
        $finish;
    end
endmodule
