// ============================================================
//  Booth's Multiplier - Top Level
//  Signed (two's complement) N x N -> 2N bit multiplication
// ============================================================
module booth_multiplier #(
    parameter N = 8
)(
    input  wire                  clk,
    input  wire                  rst,
    input  wire                  start,
    input  wire signed [N-1:0]   multiplicand,   // M
    input  wire signed [N-1:0]   multiplier,     // Q
    output wire signed [2*N-1:0] product,
    output wire                  done,
    // debug outputs
    output wire signed [N:0]     A,      // N+1 bits (guard bit)
    output wire signed [N-1:0]   Q,
    output wire                  Q_1,
    output wire [2:0]            state
);
    wire load, add, sub, shift, count_zero;
    wire [1:0] q0_q1;
    wire signed [N-1:0] M;
    wire [$clog2(N+1)-1:0] COUNT;

    booth_controller ctrl (
        .clk(clk), .rst(rst), .start(start),
        .q0_q1(q0_q1), .count_zero(count_zero),
        .load(load), .add(add), .sub(sub), .shift(shift),
        .done(done), .state(state)
    );

    booth_datapath #(.N(N)) dp (
        .clk(clk), .rst(rst),
        .load(load), .add(add), .sub(sub), .shift(shift),
        .multiplicand(multiplicand), .multiplier(multiplier),
        .q0_q1(q0_q1), .count_zero(count_zero),
        .A(A), .Q(Q), .Q_1(Q_1), .M(M), .COUNT(COUNT),
        .product(product)
    );
endmodule
