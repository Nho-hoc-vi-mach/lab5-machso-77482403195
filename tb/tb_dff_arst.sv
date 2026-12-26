`timescale 1ns/1ps
// Testbench tu kiem tra cho dff_arst - giang vien phat san, khong sua.
// Buoc 1: reset; 2: nap khi en = 1; 3: giu khi en = 0; 4: nap lai;
// 5: rst len 1 giua chu ky (khong dong bo: q ve 0 ngay);
// 6: sau canh len ke tiep q = 0; 7: rst uu tien hon en; 8: 50 chu ky ngau nhien.
module tb_dff_arst;
    localparam int W = 8;

    logic         clk = 0;
    logic         rst, en;
    logic [W-1:0] d, q, exp_q;
    int           errors = 0;
    int unsigned  r;

    dff_arst #(.W(W)) dut (.clk(clk), .rst(rst), .en(en), .d(d), .q(q));

    always #5 clk = ~clk;   // chu ky 10 ns

    task automatic kiem_tra(input int buoc);
        if (q !== exp_q) begin
            errors = errors + 1;
            if (errors <= 10)
                $display("LOI buoc %0d: q=0x%h, mong doi 0x%h (t=%0t)", buoc, q, exp_q, $time);
        end
    endtask

    initial begin
        $dumpfile("sim/dff_arst.vcd");
        $dumpvars(0, tb_dff_arst);

        rst = 1; en = 0; d = 8'h55;
        @(posedge clk); #1; exp_q = '0;    kiem_tra(1);

        @(negedge clk); rst = 0; en = 1; d = 8'h3C;
        @(posedge clk); #1; exp_q = 8'h3C; kiem_tra(2);

        @(negedge clk); en = 0; d = 8'hFF;
        @(posedge clk); #1; exp_q = 8'h3C; kiem_tra(3);

        @(negedge clk); en = 1; d = 8'hA5;
        @(posedge clk); #1; exp_q = 8'hA5; kiem_tra(4);

        @(negedge clk); en = 0;
        #2 rst = 1;
        #1; exp_q = '0; kiem_tra(5);
        @(posedge clk); #1; exp_q = '0;    kiem_tra(6);

        @(negedge clk); rst = 1; en = 1; d = 8'h77;
        @(posedge clk); #1; exp_q = '0;    kiem_tra(7);

        @(negedge clk); rst = 0; en = 0;
        repeat (50) begin
            @(negedge clk);
            r = $urandom;
            en = r[0];
            d  = r[15:8];
            @(posedge clk); #1;
            if (en) exp_q = d;
            kiem_tra(8);
        end

        if (errors == 0) $display("PASS: dff_arst dung o ca 8 buoc kiem tra");
        else             $display("FAIL: dff_arst co %0d loi", errors);
        $finish;
    end
endmodule
