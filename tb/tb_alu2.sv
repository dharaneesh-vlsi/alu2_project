`timescale 1ns/1ps

module tb_alu2;

reg  [15:0] A;
reg  [15:0] B;
reg  [3:0]  SEL;

wire [15:0] Y;
wire CARRY;
wire ZERO;

integer i;
integer error_count = 0;

// Coverage counters
integer op_count [0:7];
integer zero_A_count = 0;
integer max_A_count  = 0;
integer zero_B_count = 0;
integer max_B_count  = 0;

// DUT Instantiation (Must match RTL exactly)
alu2 dut (
    .A(A),
    .B(B),
    .SEL(SEL),
    .Y(Y),
    .CARRY(CARRY),
    .ZERO(ZERO)
);

// -------------------------
// Scoreboard
// -------------------------
task scoreboard_check;
    reg [16:0] expected;

    begin
        case(SEL)

            4'b0000: expected = A + B;
            4'b0001: expected = A - B;
            4'b0010: expected = A & B;
            4'b0011: expected = A | B;
            4'b0100: expected = A ^ B;
            4'b0101: expected = ~A;
            4'b0110: expected = A << 1;
            4'b0111: expected = A >> 1;
            default: expected = 0;

        endcase

        // Result check
        if(Y !== expected[15:0]) begin
            $display("ERROR: SEL=%0d A=%0d B=%0d Expected=%0d Got=%0d",
                     SEL, A, B, expected[15:0], Y);
            error_count = error_count + 1;
        end

        // Carry check (only ADD & SUB)
        if((SEL == 4'b0000) || (SEL == 4'b0001)) begin
            if(CARRY !== expected[16]) begin
                $display("CARRY ERROR: SEL=%0d A=%0d B=%0d",
                         SEL, A, B);
                error_count = error_count + 1;
            end
        end

        // ZERO flag assertion
        if(Y == 16'd0) begin
            if(ZERO !== 1'b1) begin
                $display("ZERO FLAG ERROR: Y=%0d but ZERO not set", Y);
                error_count = error_count + 1;
            end
        end
        else begin
            if(ZERO !== 1'b0) begin
                $display("ZERO FLAG ERROR: Y=%0d but ZERO incorrect", Y);
                error_count = error_count + 1;
            end
        end

    end
endtask


// -------------------------
// Test Procedure
// -------------------------
initial begin

    $dumpfile("alu2.vcd");
    $dumpvars(0, tb_alu2);

    // Initialize coverage counters
    for(i=0; i<8; i=i+1)
        op_count[i] = 0;

    // -------- Corner Case Tests --------
    A = 16'h0000; B = 16'h0000; SEL = 4'b0000; #10; scoreboard_check();
    A = 16'hFFFF; B = 16'h0001; SEL = 4'b0000; #10; scoreboard_check();
    A = 16'h8000; B = 16'h8000; SEL = 4'b0000; #10; scoreboard_check();
    A = 16'h0000; B = 16'hFFFF; SEL = 4'b0001; #10; scoreboard_check();

    // -------- Constrained Random Testing --------
    for(i=0; i<200; i=i+1) begin

        A   = $random;
        B   = $random;
        SEL = $random % 8;   // Only valid operations

        #10;

        scoreboard_check();

        // Functional coverage
        op_count[SEL] = op_count[SEL] + 1;

        if(A == 0)          zero_A_count = zero_A_count + 1;
        if(A == 16'hFFFF)   max_A_count  = max_A_count + 1;
        if(B == 0)          zero_B_count = zero_B_count + 1;
        if(B == 16'hFFFF)   max_B_count  = max_B_count + 1;

    end

    // -------- Coverage Report --------
    $display("\n===== COVERAGE REPORT =====");

    for(i=0; i<8; i=i+1)
        $display("Operation %0d executed %0d times", i, op_count[i]);

    $display("A == 0 occurred %0d times", zero_A_count);
    $display("A == FFFF occurred %0d times", max_A_count);
    $display("B == 0 occurred %0d times", zero_B_count);
    $display("B == FFFF occurred %0d times", max_B_count);

    $display("\nTotal Errors = %0d", error_count);

    $finish;

end

endmodule
