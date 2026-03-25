`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/03/18 08:22:55
// Design Name: 
// Module Name: riscv_inst_decode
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


module riscv_inst_decode(
    input logic [31:0] inst,
    output logic [2:0] funt3,
    output logic [6:0] funt7,
    output logic [1:0] alu_opcode,
    output logic alu_src_b_is_imm,
    output logic [1:0] reg_wr_src,
    output logic reg_wr_en,
    output logic mem_wr_en,
    output logic mem_rd_en,
    output logic [4:0] branch_opcode,
    output logic pc_gen_src,
    output reg opr_is_32b = 0,
    output logic [7:0] mem_byte_mask,
    output logic ld_unsigned,
    output logic ebreak, ecall
    );

    logic [6:0] inst_opcode;
    assign inst_opcode = inst[6:0];
    assign funt3 = inst[14:12];
    assign funt7 = inst[31:25];
    always_comb begin : alu_ctrl
        casez (inst_opcode)
            : 
            default: 
        endcase
    end
    

endmodule
