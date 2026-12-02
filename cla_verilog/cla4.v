`timescale 1ns / 1ps

module cla4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
    wire [3:0] p, g;
    wire [4:0] c;

    
    cla4_pg    u_pg    (.a(a), .b(b), .p(p), .g(g));

    
    cla4_carry u_carry (.p(p), .g(g), .c0(cin), .c(c));


    cla4_sum   u_sum   (.p(p), .c(c[3:0]), .s(sum));

    assign cout = c[4];
endmodule


module cla4_top (
    input  wire       clk,
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);

    wire [3:0] a_q, b_q;
    wire       cin_q;
    dff_reg #(.W(9)) u_in_reg (
        .clk(clk),
        .d({cin, b, a}),
        .q({cin_q, b_q, a_q})
    );

    wire [3:0] sum_d;
    wire       cout_d;
    cla4 u_cla4 (
        .a(a_q), .b(b_q), .cin(cin_q),
        .sum(sum_d), .cout(cout_d)
    );

    dff_reg #(.W(5)) u_out_reg (
        .clk(clk),
        .d({cout_d, sum_d}),
        .q({cout, sum})
    );
endmodule
