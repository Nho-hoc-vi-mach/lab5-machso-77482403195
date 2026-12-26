`timescale 1ns/1ps
// Testbench tu kiem tra cho shr_load - giang vien phat san, khong sua.
// Buoc 1: nap b = 0xB00B roi dich 16 lan (kiem tra tung lan); buoc 2: load va shift cung luc
// (load thang); buoc 3: giu khi load = shift = 0; buoc 4: 60 chu ky ngau nhien.
module tb_shr_load;
    localparam int W = 16;

    logic         clk = 0;
    logic         load, shift;
    logic [W-1:0] din, q, e;
    int           errors = 0;
    int           buoc = 0;
    int unsigned  r;

    shr_load #(.W(W)) dut (.clk(clk), .load(load), .shift(shift), .din(din), .q(q));

    always #5 clk = ~clk;

    task automatic kiem_tra;
        if (q !== e) begin
            errors = errors + 1;
            if (errors <= 10)
                $display("LOI buoc %0d: q=0x%h, mong doi 0x%h (t=%0t)", buoc, q, e, $time);
        end
    endtask

    // mot chu ky: dat ngo vao o canh xuong, cap nhat mo hinh va kiem tra sau canh len
    task automatic chu_ky(input logic ld, input logic sh, input logic [W-1:0] x);
        @(negedge clk);
        load = ld; shift = sh; din = x;
        @(posedge clk); #1;
        if (ld)      e = x;
        else if (sh) e = e >> 1;
        kiem_tra;
    endtask

    initial begin
        $dumpfile("sim/shr_load.vcd");
        $dumpvars(0, tb_shr_load);
        load = 0; shift = 0; din = '0;

        buoc = 1;
        chu_ky(1, 0, 16'hB00B);
        repeat (W) chu_ky(0, 1, 16'h0000);

        buoc = 2;
        chu_ky(1, 1, 16'h8001);

        buoc = 3;
        repeat (3) chu_ky(0, 0, 16'hFFFF);

        buoc = 4;
        repeat (60) begin
            r = $urandom;
            chu_ky((r[2:0] == 3'b000), r[3], r[31:16]);
        end

        if (errors == 0) $display("PASS: shr_load nap, dich phai va giu dung");
        else             $display("FAIL: shr_load co %0d loi", errors);
        $finish;
    end
endmodule
