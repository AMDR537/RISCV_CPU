`timescale 1ns / 1ps
`include "riscv_cpu_interfaces.sv"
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
package top_cpu_types;

typedef enum logic [1:0] { 
    ALU_SRC = 2'b00,
    PC_SRC = 2'b01,
    MEM_SRC = 2'b10,
    IMM_SRC = 2'b11
} reg_wr_source;
    
endpackage

import top_cpu_types::*;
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

typedef struct{
    logic [1:0] reg_wr_src;
    logic reg_wr_en;
    logic mem_wr_en;
    logic mem_rd_en;
    logic [3:0] mem_byte_mask;
    logic ld_unsigned;
} reg_mem_ports;
reg_mem_ports reg_mem_ctrls;

typedef struct {
    logic [bitwidth-1:0] pc, pc_next, pc_gen_data;
    logic [4:0] branch_opcode;
    logic pc_gen_src;
} pc_ctrl_ports;
pc_ctrl_ports pc_ctrls;

typedef struct {
    logic [bitwidth-1:0] alu_result;
    logic alu_zero_flag;
    logic [2:0] funt3;
    logic [6:0] funt7;
    logic [1:0] alu_opcode;
    logic alu_src_b_is_imm;

    logic [3:0] alu_ctrl;
} alu_ctrl_ports;
alu_ctrl_ports alu_ctrls;

typedef struct packed {
    logic [bitwidth-1:0] reg_rd_data_1, reg_rd_data_2, reg_wr_data;
    logic [bitwidth-1:0] imm_ext;
} all_data_ports;
all_data_ports all_datas;


logic opr_is_32b;
logic ebreak, ecall;


riscv_inst_decode inst_decoder (
    .inst(inst),
    .funt3(alu_ctrls.funt3),
    .funt7(alu_ctrls.funt7),
    .alu_opcode(alu_ctrls.alu_opcode),
    .alu_src_b_is_imm(alu_ctrls.alu_src_b_is_imm),
    .reg_wr_src(reg_mem_ctrls.reg_wr_src),
    .reg_wr_en(reg_mem_ctrls.reg_wr_en),
    .mem_wr_en(reg_mem_ctrls.mem_wr_en),
    .mem_rd_en(reg_mem_ctrls.mem_rd_en),
    .branch_opcode(pc_ctrls.branch_opcode),
    .pc_gen_src(pc_ctrls.pc_gen_src),
    .opr_is_32b(opr_is_32b),
    .mem_byte_mask(reg_mem_ctrls.mem_byte_mask),
    .ld_unsigned(reg_mem_ctrls.ld_unsigned),
    .ebreak(ebreak), 
    .ecall(ecall)
);

riscv_pc_gen #(
    .bitwidth(bitwidth)
) pc_gen (
    .rst_n(rst_n),
    .branch_opcode(pc_ctrls.branch_opcode),
    .pc_gen_src(pc_ctrls.pc_gen_src),
    .pc(pc_ctrls.pc),
    .imm(all_datas.imm_ext),
    .alu_data(alu_ctrls.alu_result),
    .alu_zero_flag(alu_ctrls.alu_zero_flag),
    .pc_next(pc_ctrls.pc_next),
    .pc_gen_data(pc_ctrls.pc_gen_data)
);



riscv_reg_file #(
    .bitwidth(bitwidth)
) reg_file (
    .clk(clk),
    .rst_n(rst_n),
    .wr_en(reg_mem_ctrls.reg_wr_en),
    .rd_idx_1(inst[19:15]),
    .rd_idx_2(inst[24:20]),
    .wr_idx(inst[11:7]),
    .wr_data(all_datas.reg_wr_data),
    .rd_data_1(all_datas.reg_rd_data_1),
    .rd_data_2(all_datas.reg_rd_data_2)
);

riscv_alu_decode alu_decoder (
    .alu_opcode(alu_ctrls.alu_opcode),
    .funt3(alu_ctrls.funt3),
    .funt7(alu_ctrls.funt7),
    .alu_ctrl(alu_ctrls.alu_ctrl)
);

riscv_alu #(
    .bitwidth(bitwidth)
) alu (
    .ctl_in(alu_ctrls.alu_ctrl),
    .din_a(all_datas.reg_rd_data_1),
    .din_b(alu_ctrls.alu_src_b_is_imm ? all_datas.imm_ext : all_datas.reg_rd_data_2),
    .dout(alu_ctrls.alu_result),
    .zero_flag(alu_ctrls.alu_zero_flag)
);

riscv_imm_gen #(
    .bitwidth(bitwidth)
) imm_gen (
    .inst(inst),
    .imm(all_datas.imm_ext)
);


// LD/ST execution and memory interaction
always_ff @( posedge clk or negedge rst_n) begin : mem_data_inter
    if(!rst_n) begin
        data_bram_addr <= {bitwidth{1'b0}};
        data_bram_wr_data <= {bitwidth{1'b0}};
        data_bram_wr_byte_mask <= 4'b0000;
        data_bram_rd_en <= 1'b0;
        data_bram_wr_en <= 1'b0;
    end else begin
        data_bram_addr <= alu_ctrls.alu_result;
        data_bram_wr_data <= all_datas.reg_rd_data_2;
        data_bram_wr_byte_mask <= reg_mem_ctrls.mem_byte_mask;
        data_bram_rd_en <= reg_mem_ctrls.mem_rd_en;
        data_bram_wr_en <= reg_mem_ctrls.mem_wr_en;
    end
end

assign inst_bram_addr = pc_ctrls.pc;
always_ff @( posedge clk or negedge rst_n) begin : mem_ins_inter
    if(!rst_n) begin
        pc_ctrls.pc <= {bitwidth{1'b0}};
    end else begin
        pc_ctrls.pc <= pc_ctrls.pc_next;
    end
end


logic [bitwidth-1:0] mem_rd_data_aligned;
always_comb begin : mem_data_align
    casez (reg_mem_ctrls.mem_byte_mask) // align based on address
        4'b0001: mem_rd_data_aligned = (reg_mem_ctrls.ld_unsigned) ? 
        {24'b0, data_bram_rd_data[7:0]} : 
        {{24{data_bram_rd_data[7]}}, data_bram_rd_data[7:0]};
        4'b0011: mem_rd_data_aligned = (reg_mem_ctrls.ld_unsigned) ? 
        {16'b0, data_bram_rd_data[15:0]} : 
        {{16{data_bram_rd_data[15]}}, data_bram_rd_data[15:0]};
        4'b1111: mem_rd_data_aligned = data_bram_rd_data;
        default: mem_rd_data_aligned = {bitwidth{1'b0}};
    endcase
end

always_ff @( posedge clk or negedge rst_n) begin : reg_data_inter
    if(!rst_n) begin
        all_datas.reg_wr_data <= {bitwidth{1'b0}};
    end else begin
        case (reg_mem_ctrls.reg_wr_src)
            ALU_SRC: all_datas.reg_wr_data <= alu_ctrls.alu_result;
            PC_SRC: all_datas.reg_wr_data <= pc_ctrls.pc_gen_data;
            MEM_SRC: all_datas.reg_wr_data <= mem_rd_data_aligned;
            IMM_SRC: all_datas.reg_wr_data <= all_datas.imm_ext;
            default: all_datas.reg_wr_data <= {bitwidth{1'b0}};
        endcase
    end
end


endmodule
