`timescale 1ns / 1ps

module alu_interactive_tb;
    reg [7:0] a;
    reg [7:0] b;
    reg [3:0] opcode;
    wire [7:0] result;
    wire zero;
    wire negative;
    wire carry_out;
    wire borrow_out;
    wire overflow;

    integer stdin_fd;
    integer scan_status;
    integer operand_a;
    integer operand_b;
    reg [8*8-1:0] operation;

    alu dut (
        .a(a),
        .b(b),
        .opcode(opcode),
        .result(result),
        .zero(zero),
        .negative(negative),
        .carry_out(carry_out),
        .borrow_out(borrow_out),
        .overflow(overflow)
    );

    initial begin
        stdin_fd = 32'h80000000;
        a = 8'h00;
        b = 8'h00;
        opcode = 4'hF;

        $display("Interactive 8-bit ALU (enter decimal operands from 0 to 255, for example: ADD 255 1)");
        $display("Operations: ADD SUB AND OR XOR NOT SHL SHR EQ LTU | HELP | QUIT");

        forever begin
            $write("alu> ");
            $fflush();
            scan_status = $fscanf(stdin_fd, "%s", operation);

            if (scan_status != 1) begin
                $display("\nInput ended. Goodbye.");
                $finish;
            end

            if ((operation == "QUIT") || (operation == "EXIT"))
                $finish;

            if (operation == "HELP") begin
                $display("Enter: OP A B, with decimal operands from 0 to 255.");
                $display("Example: ADD 255 1");
                $display("Type QUIT to exit.");
            end else begin
                scan_status = $fscanf(stdin_fd, "%d %d", operand_a, operand_b);
                if (scan_status != 2)
                    $fatal(1, "Expected two decimal byte operands after %0s.", operation);

                if ((operand_a < 0) || (operand_a > 255) ||
                    (operand_b < 0) || (operand_b > 255)) begin
                    $display("Operands must be decimal numbers from 0 to 255.");
                end else begin
                    a = operand_a[7:0];
                    b = operand_b[7:0];

                    case (operation)
                        "ADD": opcode = 4'b0000;
                        "SUB": opcode = 4'b0001;
                        "AND": opcode = 4'b0010;
                        "OR":  opcode = 4'b0011;
                        "XOR": opcode = 4'b0100;
                        "NOT": opcode = 4'b0101;
                        "SHL": opcode = 4'b0110;
                        "SHR": opcode = 4'b0111;
                        "EQ":  opcode = 4'b1000;
                        "LTU": opcode = 4'b1001;
                        default: opcode = 4'hF;
                    endcase

                    if (opcode == 4'hF) begin
                        $display("Unknown operation '%0s'. Type HELP to see the supported operations.", operation);
                    end else begin
                        #1;
                        $display("A=%0d OP=%0s B=%0d -> R=%0d (0x%02h) | Z=%b N=%b C=%b B=%b V=%b",
                                 a, operation, b, result, result, zero, negative,
                                 carry_out, borrow_out, overflow);
                    end
                end
            end
        end
    end
endmodule
