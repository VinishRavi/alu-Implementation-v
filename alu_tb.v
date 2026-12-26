`timescale 1ns / 1ps

module alu_tb;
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

    reg [7:0] a;
    reg [7:0] b;
    reg [3:0] opcode;
    wire [7:0] result;
    wire zero;
    wire negative;
    wire carry_out;
    wire borrow_out;
    wire overflow;

    integer test_count;
    integer failure_count;
    integer opcode_index;
    integer a_index;
    integer b_index;
    reg wave_enabled;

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

    task check_case;
        input [8*40-1:0] test_name;
        input [3:0] test_opcode;
        input [7:0] test_a;
        input [7:0] test_b;
        input [7:0] expected_result;
        input expected_zero;
        input expected_negative;
        input expected_carry;
        input expected_borrow;
        input expected_overflow;
        begin
            opcode = test_opcode;
            a = test_a;
            b = test_b;
            #1;
            test_count = test_count + 1;

            if ((result !== expected_result) ||
                (zero !== expected_zero) ||
                (negative !== expected_negative) ||
                (carry_out !== expected_carry) ||
                (borrow_out !== expected_borrow) ||
                (overflow !== expected_overflow)) begin
                $display("FAIL: %0s opcode=%h A=%h B=%h expected R/Z/N/C/B/V=%h/%b/%b/%b/%b/%b got %h/%b/%b/%b/%b/%b",
                         test_name, test_opcode, test_a, test_b,
                         expected_result, expected_zero, expected_negative,
                         expected_carry, expected_borrow, expected_overflow,
                         result, zero, negative, carry_out, borrow_out, overflow);
                failure_count = failure_count + 1;
            end else begin
                $display("PASS: %0s", test_name);
            end
        end
    endtask

    task check_exhaustive_case;
        input [3:0] test_opcode;
        input [7:0] test_a;
        input [7:0] test_b;
        reg [7:0] expected_result;
        reg expected_zero;
        reg expected_negative;
        reg expected_carry;
        reg expected_borrow;
        reg expected_overflow;
        reg [8:0] extended_sum;
        begin
            expected_result = 8'h00;
            expected_carry = 1'b0;
            expected_borrow = 1'b0;
            expected_overflow = 1'b0;
            extended_sum = 9'h000;

            case (test_opcode)
                OP_ADD: begin
                    extended_sum = {1'b0, test_a} + {1'b0, test_b};
                    expected_result = extended_sum[7:0];
                    expected_carry = extended_sum[8];
                    expected_overflow =
                        (~(test_a[7] ^ test_b[7])) &
                        (test_a[7] ^ expected_result[7]);
                end
                OP_SUB: begin
                    expected_result = test_a - test_b;
                    expected_borrow = (test_a < test_b);
                    expected_overflow =
                        (test_a[7] ^ test_b[7]) &
                        (test_a[7] ^ expected_result[7]);
                end
                OP_AND:   expected_result = test_a & test_b;
                OP_OR:    expected_result = test_a | test_b;
                OP_XOR:   expected_result = test_a ^ test_b;
                OP_NOT_A: expected_result = ~test_a;
                OP_SHL: begin
                    expected_result = test_a << test_b[2:0];
                    if (test_b[2:0] != 3'b000)
                        expected_carry = test_a[8 - test_b[2:0]];
                end
                OP_SHR: begin
                    expected_result = test_a >> test_b[2:0];
                    if (test_b[2:0] != 3'b000)
                        expected_carry = test_a[test_b[2:0] - 3'b001];
                end
                OP_EQ:  expected_result = (test_a == test_b) ? 8'h01 : 8'h00;
                OP_LTU: expected_result = (test_a < test_b) ? 8'h01 : 8'h00;
                default: expected_result = 8'h00;
            endcase

            expected_zero = (expected_result == 8'h00);
            expected_negative = expected_result[7];
            opcode = test_opcode;
            a = test_a;
            b = test_b;
            #1;
            test_count = test_count + 1;

            if ((result !== expected_result) ||
                (zero !== expected_zero) ||
                (negative !== expected_negative) ||
                (carry_out !== expected_carry) ||
                (borrow_out !== expected_borrow) ||
                (overflow !== expected_overflow)) begin
                if (failure_count < 20) begin
                    $display("FAIL exhaustive: opcode=%h A=%h B=%h expected R/Z/N/C/B/V=%h/%b/%b/%b/%b/%b got %h/%b/%b/%b/%b/%b",
                             test_opcode, test_a, test_b,
                             expected_result, expected_zero, expected_negative,
                             expected_carry, expected_borrow, expected_overflow,
                             result, zero, negative, carry_out, borrow_out, overflow);
                end
                failure_count = failure_count + 1;
            end
        end
    endtask

    initial begin
        test_count = 0;
        failure_count = 0;
        a = 8'h00;
        b = 8'h00;
        opcode = OP_ADD;
        wave_enabled = $test$plusargs("wave");

        if (wave_enabled) begin
            $dumpfile("alu_wave.vcd");
            $dumpvars(0, alu_tb);
        end

        check_case("add without carry", OP_ADD, 8'h03, 8'h04,
                   8'h07, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0);
        check_case("add with carry", OP_ADD, 8'hFF, 8'h01,
                   8'h00, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0);
        check_case("signed add overflow", OP_ADD, 8'h7F, 8'h01,
                   8'h80, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1);
        check_case("subtract without borrow", OP_SUB, 8'h09, 8'h04,
                   8'h05, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0);
        check_case("subtract with borrow", OP_SUB, 8'h03, 8'h05,
                   8'hFE, 1'b0, 1'b1, 1'b0, 1'b1, 1'b0);
        check_case("signed subtract overflow", OP_SUB, 8'h80, 8'h01,
                   8'h7F, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1);
        check_case("bitwise AND", OP_AND, 8'hF0, 8'h0F,
                   8'h00, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0);
        check_case("bitwise OR", OP_OR, 8'h80, 8'h01,
                   8'h81, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0);
        check_case("bitwise XOR", OP_XOR, 8'hA5, 8'hFF,
                   8'h5A, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0);
        check_case("NOT A", OP_NOT_A, 8'h00, 8'h00,
                   8'hFF, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0);
        check_case("shift left with carry", OP_SHL, 8'h81, 8'h01,
                   8'h02, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0);
        check_case("shift right with carry", OP_SHR, 8'h81, 8'h01,
                   8'h40, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0);
        check_case("shift left by zero", OP_SHL, 8'h55, 8'h00,
                   8'h55, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0);
        check_case("shift right by zero", OP_SHR, 8'hAA, 8'h00,
                   8'hAA, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0);
        check_case("equal comparison true", OP_EQ, 8'h55, 8'h55,
                   8'h01, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0);
        check_case("equal comparison false", OP_EQ, 8'h55, 8'h54,
                   8'h00, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0);
        check_case("unsigned less-than true", OP_LTU, 8'h03, 8'hFE,
                   8'h01, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0);
        check_case("unsigned less-than false", OP_LTU, 8'hFE, 8'h03,
                   8'h00, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0);
        check_case("reserved opcode", 4'b1111, 8'hA5, 8'h5A,
                   8'h00, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0);

        if (wave_enabled)
            $dumpoff;

        for (opcode_index = 0; opcode_index < 16; opcode_index = opcode_index + 1)
            for (a_index = 0; a_index < 256; a_index = a_index + 1)
                for (b_index = 0; b_index < 256; b_index = b_index + 1)
                    check_exhaustive_case(opcode_index[3:0],
                                          a_index[7:0], b_index[7:0]);

        if (failure_count == 0) begin
            $display("PASS: all %0d tests passed.", test_count);
            $finish;
        end else begin
            $fatal(1, "FAIL: %0d of %0d tests failed.",
                   failure_count, test_count);
        end
    end
endmodule
