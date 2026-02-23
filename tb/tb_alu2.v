`timescale 1ns/1ps

module tb_alu2;

reg  [15:0] A, B;
reg  [3:0]  SEL;
wire [15:0] Y;
wire CARRY;
wire ZERO;

integer i;
integer errors = 0;

reg [16:0] temp;   // 17-bit temporary for carry handling

alu2 dut (
    .A(A),
    .B(B),
    .SEL(SEL),
    .Y(Y),
    .CARRY(CARRY),
    .ZERO(ZERO)
);

// Self-check task
task check_result;
    input [15:0] exp_Y;
    input exp_CARRY;
begin
    #1;
    if (Y !== exp_Y || CARRY !== exp_CARRY) begin
        $display("❌ ERROR: SEL=%b A=%d B=%d | Expected Y=%d C=%b | Got Y=%d C=%b",
                  SEL, A, B, exp_Y, exp_CARRY, Y, CARRY);
        errors = errors + 1;
    end
end
endtask


initial begin
    $dumpfile("alu2.vcd");
    $dumpvars(0, tb_alu2);

    // 100 Random Tests
    for (i = 0; i < 100; i = i + 1) begin
        
        A   = $random;
        B   = $random;
        SEL = $random % 8;   // limit to valid operations

        #5;

        case (SEL)

            // ADD
            4'b0000: begin
                temp = A + B;
                check_result(temp[15:0], temp[16]);
            end

            // SUB
            4'b0001: begin
                temp = A - B;
                check_result(temp[15:0], temp[16]); 
            end

            // AND
            4'b0010: check_result(A & B, 0);

            // OR
            4'b0011: check_result(A | B, 0);

            // XOR
            4'b0100: check_result(A ^ B, 0);

            // NOT
            4'b0101: check_result(~A, 0);

            // Shift Left
            4'b0110: check_result(A << 1, 0);

            // Shift Right
            4'b0111: check_result(A >> 1, 0);

        endcase

    end

    if (errors == 0)
        $display("\n🎉 ALL 100 RANDOM TESTS PASSED");
    else
        $display("\n🚨 TEST FAILED with %0d errors", errors);

    $finish;
end

endmodule
