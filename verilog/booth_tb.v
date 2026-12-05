// ============================================================
//  Booth's Multiplier - Testbench
//  1) Worked example with a step-by-step trace (like the lecture table)
//  2) Exhaustive test: every pair of N-bit signed numbers
//  3) Writes trace.txt so the web simulator can be cross-checked
// ============================================================
`timescale 1ns/1ps
module booth_tb;
    parameter N = 8;

    reg clk = 0, rst = 1, start = 0;
    reg  signed [N-1:0] Min, Qin;
    wire signed [2*N-1:0] product;
    wire done, Q_1;
    wire signed [N:0] A;
    wire signed [N-1:0] Q;
    wire [2:0] state;

    booth_multiplier #(.N(N)) uut (
        .clk(clk), .rst(rst), .start(start),
        .multiplicand(Min), .multiplier(Qin),
        .product(product), .done(done),
        .A(A), .Q(Q), .Q_1(Q_1), .state(state)
    );

    always #5 clk = ~clk;

    integer i, j, errors, tests, f, cycles;
    reg signed [2*N-1:0] expected;
    reg trace_on;

    // log every shift (one Booth step) when tracing
    always @(posedge clk)
        if (trace_on && uut.shift)
            #1 $fdisplay(f, "  step  A=%b Q=%b Q_1=%b", A, Q, Q_1);

    task run(input signed [N-1:0] m, input signed [N-1:0] q);
        begin
            Min = m; Qin = q;
            @(negedge clk) start = 1;
            @(negedge clk) start = 0;
            cycles = 0;
            while (!done) begin @(negedge clk); cycles = cycles + 1; end
            @(negedge clk);   // DONE -> IDLE
        end
    endtask

    initial begin
        $dumpfile("booth.vcd");
        $dumpvars(0, booth_tb);
        f = $fopen("trace.txt", "w");
        trace_on = 0; errors = 0; tests = 0;
        repeat (2) @(negedge clk);
        rst = 0;

        // ---------- 1) worked example ----------
        $display("\n=== Worked example: (-7) x 3 , N=%0d ===", N);
        trace_on = 1;
        $fdisplay(f, "M=%0d Q=%0d", -7, 3);
        run(-7, 3);
        $fdisplay(f, "  product=%0d", product);
        trace_on = 0;
        $display("Product = %b = %0d (expected %0d)  cycles=%0d", product, product, -21, cycles);
        $dumpoff;

        // ---------- 2) exhaustive test ----------
        $display("\n=== Exhaustive test: all %0d x %0d pairs ===", 1<<N, 1<<N);
        for (i = 0; i < (1<<N); i = i + 1)
            for (j = 0; j < (1<<N); j = j + 1) begin
                trace_on = (j % 37 == 0) && (i % 29 == 0);   // keep a sample of traces
                if (trace_on) $fdisplay(f, "M=%0d Q=%0d", $signed(i[N-1:0]), $signed(j[N-1:0]));
                run(i[N-1:0], j[N-1:0]);
                if (trace_on) $fdisplay(f, "  product=%0d", product);
                expected = $signed(i[N-1:0]) * $signed(j[N-1:0]);
                tests = tests + 1;
                if (product !== expected) begin
                    errors = errors + 1;
                    if (errors < 10)
                        $display("FAIL: %0d x %0d = %0d (got %0d)",
                                 $signed(i[N-1:0]), $signed(j[N-1:0]), expected, product);
                end
            end
        trace_on = 0;

        $display("Tests run : %0d", tests);
        $display("Errors    : %0d", errors);
        if (errors == 0) $display("RESULT    : ALL PASSED");
        else             $display("RESULT    : FAILED");
        $fclose(f);
        $finish;
    end
endmodule
