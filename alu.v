`timescale 1ns / 1ps

module alu (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [3:0] opcode,
    output reg  [7:0] result,
    output reg        zero,
    output reg        negative,
    output reg        carry_out,
    output reg        borrow_out,
    output reg        overflow
);
    localparam [3:0] OP_ADD   = 4'b0000;
    localparam [3:0] OP_SUB   = 4'b0001;
    localparam [3:0] OP_AND   = 4'b0010;
    localparam [3:0] OP_OR    = 4'b0011;
    localparam [3:0] OP_XOR   = 4'b0100;
    localparam [3:0] OP_NOT_A = 4'b0101;
    localparam [3:0] OP_SHL   = 4'b0110;
    localparam [3:0] OP_SHR   = 4'b0111;
    localparam [3:0] OP_EQ    = 4'b1000;
    localparam [3:0] OP_LTU   = 4'b1001;

    always @* begin
        result = 8'h00;
        carry_out = 1'b0;
        borrow_out = 1'b0;
        overflow = 1'b0;

        case (opcode)
            OP_ADD: begin
                {carry_out, result} = {1'b0, a} + {1'b0, b};
                overflow = (~(a[7] ^ b[7])) & (a[7] ^ result[7]);
            end
            OP_SUB: begin
                result = a - b;
                borrow_out = (a < b);
                overflow = (a[7] ^ b[7]) & (a[7] ^ result[7]);
            end
            OP_AND: result = a & b;
            OP_OR:  result = a | b;
            OP_XOR: result = a ^ b;
            OP_NOT_A: result = ~a;
            OP_SHL: begin
                result = a << b[2:0];
                if (b[2:0] != 3'b000)
                    carry_out = a[8 - b[2:0]];
            end
            OP_SHR: begin
                result = a >> b[2:0];
                if (b[2:0] != 3'b000)
                    carry_out = a[b[2:0] - 3'b001];
            end
            OP_EQ:  result = {7'b0000000, (a == b)};
            OP_LTU: result = {7'b0000000, (a < b)};
            default: begin
                result = 8'h00;
            end
        endcase

        zero = (result == 8'h00);
        negative = result[7];
    end
endmodule
