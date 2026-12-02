`timescale 1ns / 1ps


module carry_gate (
    input  wire cout0,        
    input  wire simd_mode,    
    output wire cin1          
);
    wire x4_n = ~cout0;                  
    assign cin1 = ~(x4_n | simd_mode);   
endmodule


module simd_adder8 (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin0,       
    input  wire       simd_mode,  
    output wire [7:0] sum,
    output wire       cout0,      
    output wire       cout1,      
    output wire       cin1        
);

    cla4 CLA0 (
        .a(a[3:0]), .b(b[3:0]), .cin(cin0),
        .sum(sum[3:0]), .cout(cout0)
    );


    carry_gate u_gate (
        .cout0(cout0), .simd_mode(simd_mode), .cin1(cin1)
    );

    cla4 CLA1 (
        .a(a[7:4]), .b(b[7:4]), .cin(cin1),
        .sum(sum[7:4]), .cout(cout1)
    );
endmodule



module simd_adder8_top (
    input  wire       clk,
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin0,
    input  wire       simd_mode,
    output wire [7:0] sum,
    output wire       cout0,
    output wire       cout1
);

    wire [7:0] a_q, b_q;
    wire       cin0_q, mode_q;
    dff_reg #(.W(18)) u_in_reg (
        .clk(clk),.d({simd_mode, cin0, b, a}),
        .q({mode_q, cin0_q, b_q, a_q})
    );

    wire [7:0] sum_d;
    wire       cout0_d, cout1_d, cin1_d;
   
    simd_adder8 u_simd (
        .a(a_q), .b(b_q), .cin0(cin0_q), .simd_mode(mode_q),
        .sum(sum_d), .cout0(cout0_d), .cout1(cout1_d), .cin1(cin1_d)
    );

    
    dff_reg #(.W(11)) u_out_reg (
        .clk(clk),
        .d({cin1_d, cout1_d, cout0_d, sum_d}),
        .q({cin1_q, cout1, cout0, sum})
    );
endmodule

