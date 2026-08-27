// SPDX-License-Identifier: Apache-2.0
// Copyright 2023 MERL-DSU
// Modified from the supplied source for this repository, 2026.

`timescale 1ns/1ps
`default_nettype none

// RISC-V immediate decoder and sign extender.
// ImmSrc encoding: 2'b00=I-type, 2'b01=S-type, 2'b10=B-type.
module Sign_Extend(
    input  wire [31:0] In,
    input  wire [1:0]  ImmSrc,
    output reg  [31:0] Imm_Ext
);

    always @(*) begin
        case (ImmSrc)
            2'b00: Imm_Ext = {{20{In[31]}}, In[31:20]};
            2'b01: Imm_Ext = {{20{In[31]}}, In[31:25], In[11:7]};
            2'b10: Imm_Ext = {{19{In[31]}}, In[31], In[7],
                              In[30:25], In[11:8], 1'b0};
            default: Imm_Ext = 32'b0;
        endcase
    end

endmodule

`default_nettype wire
