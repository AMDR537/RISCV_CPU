`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/03/18 08:24:21
// Design Name: 
// Module Name: riscv_imm_gen
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


import inst_decode_type::*;
module riscv_imm_gen #(
    parameter bitwidth = 32
)(
    input logic [31:0] inst,
    output logic [bitwidth-1:0] imm
    );

    inst_type opcode;
    assign opcode = inst_type'(inst[6:2]);
    always_comb begin : imm_gen
        casez (opcode)
            LUI, AUIPC: begin // U-type
                imm = {inst[31:12], {(bitwidth-20){1'b0
                }}};
            end
            JAL: begin // J-type
                imm = {{(bitwidth-21){inst[31]}}, inst[31], inst[19:12], inst[20], inst[30:21], 1'b0};
            end  
            LOAD, ALU_IMM, JALR: begin // I-type, I-type (shift), JAL
                imm = {{(bitwidth-12){inst[31]}}, inst[31:20]};
            end
            STORE: begin // S-type
                imm = {{(bitwidth-12){inst[31]}}, inst[31:25], inst[11:7]};
            end
            BRANCH: begin // B-type
                imm = {{(bitwidth-13){inst[31]}}, inst[31], inst[7], inst[30:25], inst[11:8], 1'b0};
            end
            default: begin
                imm = '0;
            end 
        endcase 
    end




endmodule
