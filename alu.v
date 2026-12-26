`timescale 1ns / 1ps

module alu (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire [2:0] opcode,
    output reg  [3:0] result,
    output reg        carry_or_borrow,
    output wire       zero
);
    localparam [2:0] OP_ADD   = 3'b000;
    localparam [2:0] OP_SUB   = 3'b001;
    localparam [2:0] OP_AND   = 3'b010;
    localparam [2:0] OP_OR    = 3'b011;
    localparam [2:0] OP_XOR   = 3'b100;
    localparam [2:0] OP_NOT_A = 3'b101;

    always @* begin
        result = 4'b0000;
        carry_or_borrow = 1'b0;

        case (opcode)
            OP_ADD: begin
                {carry_or_borrow, result} = {1'b0, a} + {1'b0, b};
            end
            OP_SUB: begin
                result = a - b;
                carry_or_borrow = (a < b);
            end
            OP_AND: result = a & b;
            OP_OR:  result = a | b;
            OP_XOR: result = a ^ b;
            OP_NOT_A: result = ~a;
            default: begin
                result = 4'b0000;
                carry_or_borrow = 1'b0;
            end
        endcase
    end

    assign zero = (result == 4'b0000);
endmodule
