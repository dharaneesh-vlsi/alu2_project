`timescale 1ns/1ps

module alu2 (
    input  [15:0] A,
    input  [15:0] B,
    input  [3:0]  SEL,
    output reg [15:0] Y,
    output reg CARRY,
    output ZERO
);

// ZERO flag
assign ZERO = (Y == 16'd0);

always @(*) begin

    // Default assignments (Very important in industry)
    Y     = 16'd0;
    CARRY = 1'b0;

    case (SEL)

        4'b0000: {CARRY, Y} = A + B;   // ADD

        4'b0001: {CARRY, Y} = A - B;   // SUB

        4'b0010: Y = A & B;            // AND

        4'b0011: Y = A | B;            // OR

        4'b0100: Y = A ^ B;            // XOR

        4'b0101: Y = ~A;               // NOT

        4'b0110: Y = A << 1;           // SHIFT LEFT

        4'b0111: Y = A >> 1;           // SHIFT RIGHT

        default: begin
            Y     = 16'd0;
            CARRY = 1'b0;
        end

    endcase

end

endmodule
