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
    output logic [bitwidth-1:0] rd_data_1 = {bitwidth{1'b0}}, rd_data_2 = {bitwidth{1'b0}}
    );

    

    logic [bitwidth-1:0] reg_file [1:bitwidth-1] = '{default: {bitwidth{1'b0}}}; // 31 registers, x0 is hardwired to 0

    always_ff @( posedge clk or negedge rst_n) begin : rw_ctrl
        if (!rst_n) begin
            rd_data_1 <= {bitwidth{1'b0}};
            rd_data_2 <= {bitwidth{1'b0}};
        end else begin
            if (wr_en & (wr_idx != 0)) begin
                reg_file[wr_idx] <= wr_data;
            end
            rd_data_1 <= (rd_idx_1 == 0) ? {bitwidth{1'b0}} : reg_file[rd_idx_1];
            rd_data_2 <= (rd_idx_2 == 0) ? {bitwidth{1'b0}} : reg_file[rd_idx_2];
        end
    end





endmodule
