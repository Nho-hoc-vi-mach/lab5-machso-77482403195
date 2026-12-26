`timescale 1ns/1ps
// Testbench tu kiem tra cho shift3 - giang vien phat san, khong sua.
// Sau moi canh len: q1 = din cua 1 chu ky truoc, q2 = 2 chu ky truoc, q3 = 3 chu ky truoc.
module tb_shift3;
    localparam int W = 8;

    logic         clk = 0;
    logic         rst;
    logic [W-1:0] din, q1, q2, q3;
    logic [W-1:0] e1, e2, e3;      // gia tri mong doi
    int           errors = 0;
    int           chu_ky = 0;
    int unsigned  r;

    shift3 #(.W(W)) dut (.clk(clk), .rst(rst), .din(din), .q1(q1), .q2(q2), .q3(q3));

    always #5 clk = ~clk;

    task automatic kiem_tra;
        if (q1 !== e1 || q2 !== e2 || q3 !== e3) begin
            errors = errors + 1;
            if (errors <= 10)
                $display("LOI chu ky %0d: q1=0x%h q2=0x%h q3=0x%h, mong doi 0x%h 0x%h 0x%h",
                         chu_ky, q1, q2, q3, e1, e2, e3);
        end
    endtask

    initial begin
        $dumpfile("sim/shift3.vcd");
        $dumpvars(0, tb_shift3);

        rst = 1; din = 8'hFF;
        @(posedge clk); #1;
        e1 = '0; e2 = '0; e3 = '0;
        kiem_tra;

        @(negedge clk); rst = 0;
        din = 8'h11;
        repeat (30) begin
            @(posedge clk); #1;
            chu_ky = chu_ky + 1;
            e3 = e2;
            e2 = e1;
            e1 = din;
            kiem_tra;
            @(negedge clk);
            r   = $urandom;
            din = r[7:0];
        end

        if (errors == 0) $display("PASS: shift3 tre dung 1, 2, 3 chu ky");
        else             $display("FAIL: shift3 co %0d loi", errors);
        $finish;
    end
endmodule
