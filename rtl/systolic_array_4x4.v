module systolic_array_4x4 (
    input clk,
    input rst_n,

    input signed [7:0] a0, a1, a2, a3,
    input signed [7:0] b0, b1, b2, b3,

    output signed [31:0] c00, c01, c02, c03,
    output signed [31:0] c10, c11, c12, c13,
    output signed [31:0] c20, c21, c22, c23,
    output signed [31:0] c30, c31, c32, c33
);

    // A flow →
    wire signed [7:0] a01,a02,a03,a11,a12,a13,a21,a22,a23,a31,a32,a33;

    // B flow ↓
    wire signed [7:0] b10,b11,b12,b13,b20,b21,b22,b23,b30,b31,b32,b33;

    // ======================
    // ROW 0
    // ======================
    pe pe00 (.clk(clk), .rst_n(rst_n), .a_in(a0),  .b_in(b0),  .a_out(a01), .b_out(b10), .acc_out(c00));
    pe pe01 (.clk(clk), .rst_n(rst_n), .a_in(a01), .b_in(b1),  .a_out(a02), .b_out(b11), .acc_out(c01));
    pe pe02 (.clk(clk), .rst_n(rst_n), .a_in(a02), .b_in(b2),  .a_out(a03), .b_out(b12), .acc_out(c02));
    pe pe03 (.clk(clk), .rst_n(rst_n), .a_in(a03), .b_in(b3),  .a_out(),    .b_out(b13), .acc_out(c03));

    // ======================
    // ROW 1
    // ======================
    pe pe10 (.clk(clk), .rst_n(rst_n), .a_in(a1),  .b_in(b10), .a_out(a11), .b_out(b20), .acc_out(c10));
    pe pe11 (.clk(clk), .rst_n(rst_n), .a_in(a11), .b_in(b11), .a_out(a12), .b_out(b21), .acc_out(c11));
    pe pe12 (.clk(clk), .rst_n(rst_n), .a_in(a12), .b_in(b12), .a_out(a13), .b_out(b22), .acc_out(c12));
    pe pe13 (.clk(clk), .rst_n(rst_n), .a_in(a13), .b_in(b13), .a_out(),    .b_out(b23), .acc_out(c13));

    // ======================
    // ROW 2
    // ======================
    pe pe20 (.clk(clk), .rst_n(rst_n), .a_in(a2),  .b_in(b20), .a_out(a21), .b_out(b30), .acc_out(c20));
    pe pe21 (.clk(clk), .rst_n(rst_n), .a_in(a21), .b_in(b21), .a_out(a22), .b_out(b31), .acc_out(c21));
    pe pe22 (.clk(clk), .rst_n(rst_n), .a_in(a22), .b_in(b22), .a_out(a23), .b_out(b32), .acc_out(c22));
    pe pe23 (.clk(clk), .rst_n(rst_n), .a_in(a23), .b_in(b23), .a_out(),    .b_out(b33), .acc_out(c23));

    // ======================
    // ROW 3
    // ======================
    pe pe30 (.clk(clk), .rst_n(rst_n), .a_in(a3),  .b_in(b30), .a_out(a31), .b_out(),    .acc_out(c30));
    pe pe31 (.clk(clk), .rst_n(rst_n), .a_in(a31), .b_in(b31), .a_out(a32), .b_out(),    .acc_out(c31));
    pe pe32 (.clk(clk), .rst_n(rst_n), .a_in(a32), .b_in(b32), .a_out(a33), .b_out(),    .acc_out(c32));
    pe pe33 (.clk(clk), .rst_n(rst_n), .a_in(a33), .b_in(b33), .a_out(),    .b_out(),    .acc_out(c33));

endmodule