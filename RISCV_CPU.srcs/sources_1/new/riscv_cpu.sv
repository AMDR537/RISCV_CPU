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
    
endmodule
