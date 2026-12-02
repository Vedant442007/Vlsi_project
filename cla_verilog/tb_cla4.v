`timescale 1ns / 1ps

module tb_cla4;

    reg  [3:0] ca, cb;
    reg        ccin;
    wire [3:0] csum;
    wire       ccout;

    cla4 dut_comb (.a(ca), .b(cb), .cin(ccin),
                   .sum(csum), .cout(ccout));

    reg        clk = 1'b0;
    reg  [3:0] a   = 4'h0;
    reg  [3:0] b   = 4'h0;
    reg        cin = 1'b0;
    wire [3:0] sum;
    wire       cout;

    cla4_top dut (.clk(clk), 
                  .a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    always #5 clk = ~clk;         


    integer errors = 0;
    integer checks = 0;
    integer i;         
    reg [8*44-1:0] name_in = "reset";

    

    task apply;
        input [3:0]      ta;
        input [3:0]      tb;
        input            tc;
        input [8*44-1:0] nm;
        begin
            @(negedge clk);
            a = ta; b = tb; cin = tc;
            name_in = nm; 
        end
    endtask


    initial begin
        $dumpfile("tb_cla4.vcd");
        $dumpvars(0, tb_cla4);

        $display("\n=== combinational cla4, exhaustive (512 vectors) ===");
        for (i = 0; i < 512; i = i + 1) begin
            {ccin, cb, ca} = i[8:0];
            #1;
            checks = checks + 1;
            if ({ccout, csum} !== (ca + cb + ccin)) begin
                errors = errors + 1;
            end
        end
        $display("512 vectors, errors so far = %0d", errors);

    
        $display("\n=== PART B4 : worst-case toggle A=F, B=0, Cin 0->1->0->1 ===");
        apply(4'hF, 4'h0, 1'b0, "W1  worst toggle   F+0+0",          1'b1);
        apply(4'hF, 4'h0, 1'b1, "W2  worst toggle   F+0+1",          1'b1);
        apply(4'hF, 4'h0, 1'b0, "W3  worst toggle   F+0+0",          1'b1);
        apply(4'hF, 4'h0, 1'b1, "W4  worst toggle   F+0+1",          1'b1);
        apply(4'h0, 4'h0, 1'b0, "flush",                             1'b0);
        apply(4'h0, 4'h0, 1'b0, "flush",                             1'b0);


        $display("\n=== all 512 vectors streamed through the registers ===");
       for (i = 0; i < 512; i = i + 1) begin
            apply(i[3:0], i[7:4], i[8], "S   sweep");
            repeat (2) @(posedge clk);
            #1;
            checks = checks + 1;
            if ({cout, sum} !== (a + b + cin)) begin
                errors = errors + 1;
            end
        end
        repeat (3) apply(4'h0, 4'h0, 1'b0, "flush");

        $display("\n==============================================================");
        $display(" tb_cla4 : %0d checks, %0d errors  ->  %s",
                 checks, errors, (errors == 0) ? "ALL TESTS PASSED" : "FAILED");
        $display("==============================================================\n");
        $finish;
    end

endmodule