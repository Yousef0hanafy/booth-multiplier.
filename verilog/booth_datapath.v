// ============================================================
//  Booth's Multiplier - Datapath
//  Registers : A (accumulator, N+1 bits incl. guard bit), Q (multiplier), Q_1 (extra bit),
//              M (multiplicand), COUNT (steps left)
//  Units     : (N+1)-bit adder/subtractor, arithmetic shift right
//  Why N+1 bits for A?  If M = -2^(N-1) (e.g. -128 for N=8) then A - M
//  needs one extra bit, otherwise it overflows. The guard bit fixes it.
// ============================================================
module booth_datapath #(
    parameter N = 8
)(
    input  wire                 clk,
    input  wire                 rst,
    // control signals (from controller)
    input  wire                 load,    // A<=0, Q<=multiplier, Q_1<=0, M<=multiplicand, COUNT<=N
    input  wire                 add,     // A <= A + M
    input  wire                 sub,     // A <= A - M
    input  wire                 shift,   // arithmetic shift right [A,Q,Q_1], COUNT <= COUNT-1
    // data inputs
    input  wire signed [N-1:0]  multiplicand,
    input  wire signed [N-1:0]  multiplier,
    // status signals (to controller)
    output wire [1:0]           q0_q1,   // {Q[0], Q_1}
    output wire                 count_zero,
    // registers exposed for debug / display
    output reg  signed [N:0]    A,       // N+1 bits (guard bit)
    output reg  signed [N-1:0]  Q,
    output reg                  Q_1,
    output reg  signed [N-1:0]  M,
    output reg  [$clog2(N+1)-1:0] COUNT,
    output wire signed [2*N-1:0] product
);
    // adder / subtractor : A + M  or  A + (~M + 1)
    wire [N:0] M_ext   = {M[N-1], M};                 // sign-extend M to N+1 bits
    wire [N:0] operand = sub ? ~M_ext : M_ext;
    wire [N:0] alu_out = A + operand + {{N{1'b0}}, sub};

    assign q0_q1      = {Q[0], Q_1};
    assign count_zero = (COUNT == 0);
    assign product    = {A[N-1:0], Q};   // 2N-bit result

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            A <= 0; Q <= 0; Q_1 <= 1'b0; M <= 0; COUNT <= 0;
        end else if (load) begin
            A     <= 0;
            Q     <= multiplier;
            Q_1   <= 1'b0;
            M     <= multiplicand;
            COUNT <= N;
        end else if (add || sub) begin
            A <= alu_out;
        end else if (shift) begin
            // arithmetic shift right of the combined register [A | Q | Q_1]
            A     <= {A[N], A[N:1]};       // sign bit is kept
            Q     <= {A[0], Q[N-1:1]};
            Q_1   <= Q[0];
            COUNT <= COUNT - 1'b1;
        end
    end
endmodule
