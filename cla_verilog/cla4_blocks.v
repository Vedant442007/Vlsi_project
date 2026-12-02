`timescale 1ns / 1ps

module cla4_pg (
    input  wire [3:0] a,
    input  wire [3:0] b,
    output wire [3:0] p,      
    output wire [3:0] g      
);
    assign p = a ^ b;
    assign g = a & b;
endmodule


module cla4_carry (
    input  wire [3:0] p,
    input  wire [3:0] g,
    input  wire       c0,  
    output wire [4:0] c    
);
    assign c[0] = c0;

    assign c[1] =  g[0]
                | (p[0] & c0);

    assign c[2] =  g[1]
                | (p[1] & g[0])
                | (p[1] & p[0] & c0);

    assign c[3] =  g[2]
                | (p[2] & g[1])
                | (p[2] & p[1] & g[0])
                | (p[2] & p[1] & p[0] & c0);

    assign c[4] =  g[3]
                | (p[3] & g[2])
                | (p[3] & p[2] & g[1])
                | (p[3] & p[2] & p[1] & g[0])
                | (p[3] & p[2] & p[1] & p[0] & c0);

endmodule



module cla4_sum (
    input  wire [3:0] p,
    input  wire [3:0] c,      
    output wire [3:0] s
);
    assign s = p ^ c;
endmodule


module dff_reg #(
    parameter W = 1
) (
    input  wire         clk,
    input  wire [W-1:0] d,
    output reg  [W-1:0] q
);
    always @(posedge clk) begin
        
            q <= d;
    end
endmodule
