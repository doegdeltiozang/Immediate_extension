// SPDX-License-Identifier: Apache-2.0
// Copyright 2023 MERL-DSU
// Modified from the supplied source for this repository, 2026.

`timescale 1ns/1ps
`default_nettype none

// Covers positive and negative I-, S-, and B-type immediates, including the
// non-contiguous B-type encoding and the unsupported ImmSrc default path.
module Sign_Extend_tb;

    reg  [31:0] instr;
    reg  [1:0]  imm_src;
    wire [31:0] imm_ext;

    integer error_count;

    Sign_Extend dut (
        .In      (instr),
        .ImmSrc  (imm_src),
        .Imm_Ext (imm_ext)
    );

`ifdef DUMP_VCD
    initial begin
        $dumpfile("sign_extend.vcd");
        $dumpvars(0, Sign_Extend_tb);
    end
`endif

    task check_immediate;
        input [31:0] expected;
        input [255:0] test_name;
        begin
            #1;
            if (imm_ext !== expected) begin
                $display("FAIL %-28s actual=%h expected=%h", test_name, imm_ext, expected);
                error_count = error_count + 1;
            end
            else begin
                $display("PASS %-28s immediate=%h", test_name, imm_ext);
            end
        end
    endtask

    initial begin
        error_count = 0;

        instr   = 32'h00500093; // addi x1, x0, +5
        imm_src = 2'b00;
        check_immediate(32'd5, "I-type +5");

        instr   = 32'hFFC00093; // addi x1, x0, -4
        imm_src = 2'b00;
        check_immediate(32'hFFFFFFFC, "I-type -4");

        instr   = 32'h0020A423; // sw x2, +8(x1)
        imm_src = 2'b01;
        check_immediate(32'd8, "S-type +8");

        instr   = 32'hFE20AC23; // sw x2, -8(x1)
        imm_src = 2'b01;
        check_immediate(32'hFFFFFFF8, "S-type -8");

        instr   = 32'h00208663; // beq x1, x2, +12
        imm_src = 2'b10;
        check_immediate(32'd12, "B-type +12");

        instr   = 32'hFE208CE3; // beq x1, x2, -8
        imm_src = 2'b10;
        check_immediate(32'hFFFFFFF8, "B-type -8");

        instr   = 32'hFFFFFFFF;
        imm_src = 2'b11;
        check_immediate(32'd0, "unsupported ImmSrc");

        if (error_count == 0) begin
            $display("TEST SIGN EXTEND PASSED");
            $finish;
        end
        else begin
            $fatal(1, "TEST SIGN EXTEND FAILED: %0d error(s)", error_count);
        end
    end

endmodule

`default_nettype wire
