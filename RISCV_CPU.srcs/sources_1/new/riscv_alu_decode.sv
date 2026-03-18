`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/03/18 08:26:09
// Design Name: 
// Module Name: riscv_alu_decode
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


module riscv_alu_decode(
    input logic [1:0] alu_opcode,
    input logic [2:0] funt3,
    input logic [6:0] funt7,
    output logic [3:0] alu_ctrl
    );

    typedef enum logic [3:0] {
        ALU_AND = 4'b0000,
        ALU_OR  = 4'b0001,
        ALU_ADD  = 4'b0010,
        ALU_SUB   = 4'b0110,
        ALU_SLT  = 4'b0111,
        ALU_SLTU  = 4'b0101,
        ALU_XOR = 4'b1100,
        ALU_SLL  = 4'b0011,
        ALU_SRL  = 4'b1011,
        ALU_SRA  = 4'b1111,
        ALU_PASS = 4'b1010
    } alu_ctl_t;

    always_comb begin : decode_alu_cmd
        case (alu_opcode)
            2'b00: alu_ctrl = ALU_ADD; // lw/sw
            2'b01: alu_ctrl = ALU_SUB; // branch
            2'b10: alu_ctrl = decode_alu_cmd_func(funt3, funt7); // R-type
            2'b11: alu_ctrl = ALU_PASS;
        endcase
    end

    function automatic alu_ctl_t decode_alu_cmd_func(
        input logic [2:0] funct3,
        input logic [2:0] funct7
    );
        logic [3:0] alu_cmd;
        case (funct3)
            3'b000: alu_cmd = (funct7[5]) ? ALU_SUB : ALU_ADD; // add/sub
            3'b111: alu_cmd = ALU_AND; // and
            3'b110: alu_cmd = ALU_OR; // or
            3'b100: alu_cmd = ALU_XOR; // xor
            3'b010: alu_cmd = ALU_SLT; // slt
            3'b011: alu_cmd = ALU_SLTU; // sltu
            3'b001: alu_cmd = ALU_SLL; // sll
            3'b101: alu_cmd = (funct7[5]) ? ALU_SRA : ALU_SRL; // srl/sra
            default: alu_cmd = ALU_PASS; // default
        endcase

        return alu_ctl_t'(alu_cmd);
    endfunction


endmodule
