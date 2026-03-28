`timescale 1ns / 1ps
`ifndef RISCV_CPU_INTERFACES
`define RISCV_CPU_INTERFACES
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/03/28 15:49:30
// Design Name: 
// Module Name: riscv_cpu_interfaces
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

import alu_types::*;

interface reg_mem_if (input logic clk, input logic rst_n);
    logic [1:0] reg_wr_src;
    logic reg_wr_en;
    logic mem_wr_en;
    logic mem_rd_en;
    logic [3:0] mem_byte_mask;
    logic ld_unsigned;
    
    modport ctrl (
        output reg_wr_src, reg_wr_en, mem_wr_en, mem_rd_en, mem_byte_mask, ld_unsigned
    );
    modport slave (
        input reg_wr_src, reg_wr_en, mem_wr_en, mem_rd_en, mem_byte_mask, ld_unsigned
    );

endinterface //reg_mem_if

interface pc_ctrl_if #(parameter bitwidth = 32) (input logic clk, input logic rst_n);
    logic [bitwidth-1:0] pc, pc_next, pc_gen_data;
    logic [4:0] branch_opcode;
    logic pc_gen_src;

    modport ctrl (
        output pc, pc_next, pc_gen_data, branch_opcode, pc_gen_src
    );
    modport slave (
        input pc, pc_next, pc_gen_data, branch_opcode, pc_gen_src
    );
endinterface //pc_ctrl_if

interface alu_ctrl_if #(parameter bitwidth = 32) (input logic clk, input logic rst_n);
    logic alu_zero_flag;
    logic [2:0] funt3;
    logic [6:0] funt7;
    logic [1:0] alu_opcode;
    logic alu_src_b_is_imm;

    alu_ctrl_t alu_ctrl;
    
endinterface //alu_ctrl_if

interface all_data_if #(parameter bitwidth = 32) (input logic clk, input logic rst_n);
    logic [bitwidth-1:0] reg_rd_data_1, reg_rd_data_2, reg_wr_data;
    logic [bitwidth-1:0] imm_ext;
    logic [bitwidth-1:0] alu_result;
    
endinterface //all_data_if


`endif
