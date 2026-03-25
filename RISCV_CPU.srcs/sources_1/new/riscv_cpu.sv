`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/03/18 08:26:49
// Design Name: 
// Module Name: riscv_cpu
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


module riscv_cpu #(
    parameter bitwidth = 32
)(
    input logic clk, rst_n,
    input logic [31:0] inst,
    output logic [bitwidth-1:0] inst_bram_addr,
    input logic [bitwidth-1:0] data_bram_rd_data,
    output logic [bitwidth-1:0] data_bram_addr,
    output logic [bitwidth-1:0] data_bram_wr_data,
    output logic [3:0] data_bram_wr_byte_mask,
    output logic data_bram_rd_en, data_bram_wr_en
    );

riscv_inst_decode inst_decoder (
    .inst(inst),
    .funt3(funt3),
    .funt7(funt7),
    .alu_opcode(alu_opcode),
    .alu_src_b_is_imm(alu_src_b_is_imm),
    .reg_wr_src(reg_wr_src),
    .reg_wr_en(reg_wr_en),
    .mem_wr_en(mem_wr_en),
    .mem_rd_en(mem_rd_en),
    .branch_opcode(branch_opcode),
    .pc_gen_src(pc_gen_src),
    .opr_is_32b(opr_is_32b),
    .mem_byte_mask(mem_byte_mask),
    .ld_unsigned(ld_unsigned),
    .ebreak(ebreak), 
    .ecall(ecall)
);

riscv_reg_file #(
    .bitwidth(bitwidth)
) reg_file (
    .clk(clk),
    .rst_n(rst_n),
    .wr_en(reg_wr_en),
    .rd_idx_1(inst[19:15]),
    .rd_idx_2(inst[24:20]),
    .wr_idx(inst[11:7]),
    .wr_data(reg_wr_data),
    .rd_data_1(reg_rd_data_1),
    .rd_data_2(reg_rd_data_2)
);

riscv_alu_decode alu_decoder (
    .alu_opcode(alu_opcode),
    .funt3(funt3),
    .funt7(funt7),
    .alu_ctrl(alu_ctrl)
);




endmodule
