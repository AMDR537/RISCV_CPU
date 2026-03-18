`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/03/18 08:21:30
// Design Name: 
// Module Name: riscv_reg_file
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


module riscv_reg_file #(
    parameter bitwidth = 32
)(
    input logic clk,
    input logic rst_n,
    input logic wr_en,
    input logic [4:0] rd_idx_1, rd_idx_2, wr_idx,
    input logic [bitwidth-1:0] wr_data,
    output logic [bitwidth-1:0] rd_data_1, rd_data_2
    );

    typedef struct{
        logic x0;
        logic [bitwidth-1:0] x_other [1:bitwidth-1];
    } registers;

    registers reg_file = '0;

endmodule
