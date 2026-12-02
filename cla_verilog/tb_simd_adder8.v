`timescale 1ns / 1ps

module tb_simd_adder8;

    function [10:0] ref8;
        input [7:0] ra, rb;
        input       rc0, rm;
        reg   [4:0] lo, hi;
        reg   [8:0] full;
        begin
            lo   = ra[3:0] + rb[3:0] + rc0;
            full = ra + rb + rc0;
            hi   = ra[7:4] + rb[7:4];
            if (!rm) ref8 = {lo[4],  full[8], lo[4], full[7:0]};
            else     ref8 = {1'b0,   hi[4],   lo[4], hi[3:0], lo[3:0]};
        end
    endfunction

    reg  [7:0] ca, cb;
    reg        cc0, cm;
    wire [7:0] csum, bsum;
    wire       ccout0, ccout1, ccin1, bcout;

    simd_adder8 dut_comb (.a(ca), .b(cb), .cin0(cc0), .simd_mode(cm),
                          .sum(csum), .cout0(ccout0), .cout1(ccout1), .cin1(ccin1));


    reg        clk  = 1'b0;
    reg  [7:0] a    = 8'h00;
    reg  [7:0] b    = 8'h00;
    reg        cin0 = 1'b0;
    reg        simd_mode = 1'b0;
    wire [7:0] sum;
    wire       cout0, cout1;

    simd_adder8_top dut (.clk(clk),
                         .a(a), .b(b), .cin0(cin0), .simd_mode(simd_mode),
                         .sum(sum), .cout0(cout0), .cout1(cout1));

    always #5 clk = ~clk;         

    
    integer errors = 0;
    integer checks = 0;
    integer i;
    
    reg [8*48-1:0] name_in = "reset";


   
    task apply;
        input [7:0]      ta;
        input [7:0]      tb;
        input            tc;
        input            tm;
        input [8*48-1:0] nm;
        
        begin
            @(negedge clk);
            a = ta; b = tb; cin0 = tc; simd_mode = tm;
            name_in = nm;
        end
    endtask

    task flush;
        begin
            apply(8'h00, 8'h00, 1'b0, simd_mode, "flush");
            apply(8'h00, 8'h00, 1'b0, simd_mode, "flush");
        end
    endtask

   
    reg [10:0] r;
    integer    seed = 2026;

    initial begin
        $dumpfile("tb_simd_adder8.vcd");
        $dumpvars(0, tb_simd_adder8);
        $dumpoff;                       

       
        $display("\n=== PART A : combinational, exhaustive in both modes (262,144 vectors) ===");
        for (i = 0; i < (1 << 18); i = i + 1) begin
            {cm, cc0, cb, ca} = i[17:0];
            #1;
            r = ref8(ca, cb, cc0, cm);
            checks = checks + 1;
            if ({ccin1, ccout1, ccout0, csum} !== r) begin
                errors = errors + 1;
                
            end
            
        end
        $display("PART A done: errors so far = %0d", errors);

        $dumpon;

        $display("\n=== PART B4 : worst case A=FF, B=00, Cin0 0->1->0->1 ===");
        apply(8'hFF, 8'h00, 1'b0, 1'b0, "W1  8-bit worst case  Cin0=0",     1'b1);
        apply(8'hFF, 8'h00, 1'b1, 1'b0, "W2  8-bit worst case  Cin0=1",     1'b1);
        apply(8'hFF, 8'h00, 1'b0, 1'b0, "W3  8-bit worst case  Cin0=0",     1'b1);
        apply(8'hFF, 8'h00, 1'b1, 1'b0, "W4  8-bit worst case  Cin0=1",     1'b1);
        apply(8'hFF, 8'h00, 1'b0, 1'b1, "W5  dual 4-bit        Cin0=0",     1'b1);
        apply(8'hFF, 8'h00, 1'b1, 1'b1, "W6  dual 4-bit        Cin0=1",     1'b1);
        apply(8'hFF, 8'h00, 1'b0, 1'b1, "W7  dual 4-bit        Cin0=0",     1'b1);
        apply(8'hFF, 8'h00, 1'b1, 1'b1, "W8  dual 4-bit        Cin0=1",     1'b1);
        flush;

        $display("\n=== PART B5 : dynamic mode switching, data fixed at 0F+01 ===");
        apply(8'h0F, 8'h01, 1'b0, 1'b0, "M1  mode 0");
        apply(8'h0F, 8'h01, 1'b0, 1'b1, "M2  mode 1");
        apply(8'h0F, 8'h01, 1'b0, 1'b0, "M3  mode 0");
        apply(8'h0F, 8'h01, 1'b0, 1'b1, "M4  mode 1");
        flush;

        $display("\n=== PART B6 : 5,000 random vectors, random mode ===");
        for (i = 0; i < 5000; i = i + 1) begin
            apply($random(seed), $random(seed), $random(seed), $random(seed), "R   random");
            repeat (2) @(posedge clk); #1;
            r = ref8(a, b, cin0, simd_mode);
            checks = checks + 1;
            if ({cout1, cout0, sum} !== r[9:0]) errors = errors + 1;
        end
        flush;

        $display("\n==============================================================");
        $display(" tb_simd_adder8 : %0d checks, %0d errors  ->  %s",
                 checks, errors, (errors == 0) ? "ALL TESTS PASSED" : "FAILED");
        $display("==============================================================\n");
        $finish;
    end

endmodule
