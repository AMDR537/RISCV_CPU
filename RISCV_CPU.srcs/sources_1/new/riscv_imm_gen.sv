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


module riscv_imm_gen #(
    parameter bitwidth = 32
)(
    input logic [31:0] inst,
    output logic [bitwidth-1:0] imm
    );

    logic [4:0] opcode;
    assign opcode = inst[6:2];
    always_comb begin : blockName
        casez (opcode)
            5'b00000, 5'b00100, 5'b11011: begin // I-type, I-type (shift), JALR
                imm = {{(bitwidth-12){inst[31]}}, inst[31:20]};
            end
            5'b01000: begin // S-type
                imm = {{(bitwidth-12){inst[31]}}, inst[31:25], inst[11:7]};
            end
            5'b11000: begin // B-type
                imm = {{(bitwidth-13){inst[31]}}, inst[31], inst[7], inst[30:25], inst[11:8], 1'b0};
            end
            5'b01100: begin // U-type
                imm = {inst[31:12], {(bitwidth-20){1'b0
                }}};
            end
            5'b11001: begin // J-type
                imm = {{(bitwidth-21){inst[31]}}, inst[31], inst[19:12], inst[20], inst[30:21], 1'b0};
            end 
            default: begin
                imm = '0;
            end 
        endcase 
    end




endmodule
