// ============================================================
//  Booth's Multiplier - Controller (FSM)
//  IDLE -> LOAD -> CHECK -> (ADD | SUB | -) -> SHIFT -> CHECK ... -> DONE
// ============================================================
module booth_controller (
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire [1:0] q0_q1,
    input  wire       count_zero,
    output reg        load,
    output reg        add,
    output reg        sub,
    output reg        shift,
    output reg        done,
    output reg  [2:0] state
);
    localparam IDLE  = 3'd0,
               LOAD  = 3'd1,
               CHECK = 3'd2,
               ADD   = 3'd3,
               SUB   = 3'd4,
               SHIFT = 3'd5,
               DONE  = 3'd6;

    reg [2:0] next;

    // state register
    always @(posedge clk or posedge rst)
        if (rst) state <= IDLE;
        else     state <= next;

    // next-state logic
    always @(*) begin
        case (state)
            IDLE  : next = start ? LOAD : IDLE;
            LOAD  : next = CHECK;
            CHECK : begin
                        if (count_zero)          next = DONE;
                        else if (q0_q1 == 2'b10) next = SUB;    // A = A - M
                        else if (q0_q1 == 2'b01) next = ADD;    // A = A + M
                        else                     next = SHIFT;  // 00 or 11: shift only
                    end
            ADD   : next = SHIFT;
            SUB   : next = SHIFT;
            SHIFT : next = CHECK;
            DONE  : next = start ? DONE : IDLE;   // wait for start to be released
            default: next = IDLE;
        endcase
    end

    // output logic (Moore)
    always @(*) begin
        load  = (state == LOAD);
        add   = (state == ADD);
        sub   = (state == SUB);
        shift = (state == SHIFT);
        done  = (state == DONE);
    end
endmodule
