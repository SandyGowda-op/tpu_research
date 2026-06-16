module systolic_array_stream #(
    parameter N = 16,
    parameter DATA_WIDTH = 8,
    parameter ACC_WIDTH  = 32
)(
    input clk,
    input rst_n,

    // A inputs (rows)
    input signed [DATA_WIDTH-1:0] a_in [0:N-1],

    // B inputs (cols)
    input signed [DATA_WIDTH-1:0] b_in [0:N-1],

    // Outputs
    output signed [ACC_WIDTH-1:0] c_out [0:N*N-1],
    output overflow_out [0:N*N-1]
);

    // =========================
    // INTERNAL WIRES
    // =========================
    wire signed [DATA_WIDTH-1:0] a_wire [0:N-1][0:N-1];
    wire signed [DATA_WIDTH-1:0] b_wire [0:N-1][0:N-1];

    genvar i, j;

    generate
        for (i = 0; i < N; i = i + 1) begin : ROW
            for (j = 0; j < N; j = j + 1) begin : COL

                wire signed [DATA_WIDTH-1:0] a_src;
                wire signed [DATA_WIDTH-1:0] b_src;

                // SAFE boundary handling (no negative index usage)
                assign a_src = (j == 0) ? a_in[i] : a_wire[i][j-1];
                assign b_src = (i == 0) ? b_in[j] : b_wire[i-1][j];

                pe #(
                    .DATA_WIDTH(DATA_WIDTH),
                    .ACC_WIDTH(ACC_WIDTH)
                ) pe_inst (
                    .clk(clk),
                    .rst_n(rst_n),

                    .a_in(a_src),
                    .b_in(b_src),

                    .a_out(a_wire[i][j]),
                    .b_out(b_wire[i][j]),

                    .acc_out(c_out[i*N + j]),
                    .overflow(overflow_out[i*N + j])
                );

            end
        end
    endgenerate

endmodule