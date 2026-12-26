`timescale 1ns / 1ps

module alu_tb;
    reg [3:0] a;
    reg [3:0] b;
    reg [2:0] opcode;
    wire [3:0] result;
    wire carry_or_borrow;
    wire zero;

    integer test_count;
    integer failure_count;

    alu dut (
        .a(a),
        .b(b),
        .opcode(opcode),
        .result(result),
        .carry_or_borrow(carry_or_borrow),
        .zero(zero)
    );

    task check_case;
        input [8*32-1:0] test_name;
        input [2:0] test_opcode;
        input [3:0] test_a;
        input [3:0] test_b;
        input [3:0] expected_result;
        input expected_flag;
        input expected_zero;
        begin
            opcode = test_opcode;
            a = test_a;
            b = test_b;
            #1;
            test_count = test_count + 1;

            if ((result !== expected_result) ||
                (carry_or_borrow !== expected_flag) ||
                (zero !== expected_zero)) begin
                $display("FAIL: %0s: A=%h B=%h opcode=%b expected result=%h flag=%b zero=%b, got result=%h flag=%b zero=%b",
                         test_name, test_a, test_b, test_opcode,
                         expected_result, expected_flag, expected_zero,
                         result, carry_or_borrow, zero);
                failure_count = failure_count + 1;
            end else begin
                $display("PASS: %0s", test_name);
            end
        end
    endtask

    initial begin
        test_count = 0;
        failure_count = 0;
        a = 4'b0000;
        b = 4'b0000;
        opcode = 3'b000;

        $dumpfile("alu_wave.vcd");
        $dumpvars(0, alu_tb);

        check_case("add without carry", 3'b000, 4'h3, 4'h4, 4'h7, 1'b0, 1'b0);
        check_case("add with carry",    3'b000, 4'hF, 4'h1, 4'h0, 1'b1, 1'b1);
        check_case("subtract",          3'b001, 4'h9, 4'h4, 4'h5, 1'b0, 1'b0);
        check_case("subtract borrow",   3'b001, 4'h3, 4'h5, 4'hE, 1'b1, 1'b0);
        check_case("zero minus zero",   3'b001, 4'h0, 4'h0, 4'h0, 1'b0, 1'b1);
        check_case("bitwise AND",       3'b010, 4'hF, 4'h5, 4'h5, 1'b0, 1'b0);
        check_case("AND gives zero",    3'b010, 4'h3, 4'h4, 4'h0, 1'b0, 1'b1);
        check_case("bitwise OR",        3'b011, 4'h8, 4'h3, 4'hB, 1'b0, 1'b0);
        check_case("bitwise XOR",       3'b100, 4'hA, 4'h5, 4'hF, 1'b0, 1'b0);
        check_case("XOR gives zero",    3'b100, 4'hC, 4'hC, 4'h0, 1'b0, 1'b1);
        check_case("NOT A",             3'b101, 4'hA, 4'h0, 4'h5, 1'b0, 1'b0);
        check_case("NOT zero",          3'b101, 4'h0, 4'h0, 4'hF, 1'b0, 1'b0);
        check_case("reserved opcode",   3'b110, 4'hA, 4'h5, 4'h0, 1'b0, 1'b1);

        if (failure_count == 0) begin
            $display("PASS: all %0d ALU tests passed.", test_count);
            $finish;
        end else begin
            $fatal(1, "FAIL: %0d of %0d ALU tests failed.",
                   failure_count, test_count);
        end
    end
endmodule
