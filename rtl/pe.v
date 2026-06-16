module pe #(
    parameter DATA_WIDTH = 8,
    parameter ACC_WIDTH  = 32
)(
    input clk,
    input rst_n,

    input  signed [DATA_WIDTH-1:0] a_in,
    input  signed [DATA_WIDTH-1:0] b_in,

    output reg signed [DATA_WIDTH-1:0] a_out,
    output reg signed [DATA_WIDTH-1:0] b_out,

    output reg signed [ACC_WIDTH-1:0] acc_out,
    output reg overflow
);

    // =========================
    // PIPELINE REGISTERS
    // =========================
    reg signed [DATA_WIDTH-1:0] a_reg, b_reg;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_reg <= 0;
            b_reg <= 0;
        end else begin
            a_reg <= a_in;
            b_reg <= b_in;
        end
    end

    // =========================
    // MULTIPLY
    // =========================
    wire signed [(2*DATA_WIDTH)-1:0] mult_out;
    assign mult_out = a_reg * b_reg;

    // =========================
    // EXTEND TO ACC WIDTH
    // =========================
    wire signed [ACC_WIDTH-1:0] mult_ext;
    assign mult_ext = {{(ACC_WIDTH-(2*DATA_WIDTH)){mult_out[(2*DATA_WIDTH)-1]}}, mult_out};

    wire signed [ACC_WIDTH-1:0] acc_next;
    assign acc_next = acc_out + mult_ext;

    // =========================
    // OVERFLOW DETECTION
    // =========================
    wire overflow_pos = (~acc_out[ACC_WIDTH-1] & ~mult_ext[ACC_WIDTH-1] & acc_next[ACC_WIDTH-1]);
    wire overflow_neg = (acc_out[ACC_WIDTH-1] & mult_ext[ACC_WIDTH-1] & ~acc_next[ACC_WIDTH-1]);

    wire overflow_detected = overflow_pos | overflow_neg;

    // =========================
    // SATURATION LIMITS
    // =========================
    localparam signed [ACC_WIDTH-1:0] MAX_VAL = {1'b0, {(ACC_WIDTH-1){1'b1}}};
    localparam signed [ACC_WIDTH-1:0] MIN_VAL = {1'b1, {(ACC_WIDTH-1){1'b0}}};

    // =========================
    // ACCUMULATOR
    // =========================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            acc_out <= 0;
            overflow <= 0;
        end else begin
            if (overflow_detected) begin
                overflow <= 1;
                acc_out <= overflow_pos ? MAX_VAL : MIN_VAL;
            end else begin
                acc_out <= acc_next;
                overflow <= 0;
            end
        end
    end

    // =========================
    // PROPAGATION
    // =========================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_out <= 0;
            b_out <= 0;
        end else begin
            a_out <= a_reg;
            b_out <= b_reg;
        end
    end

endmodule