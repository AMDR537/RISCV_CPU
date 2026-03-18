`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/03/18 08:53:32
// Design Name: 
// Module Name: riscv_alu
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


module riscv_alu #(
    parameter bitwidth = 32
)(
    input logic [3:0] ctl_in,
    input logic [bitwidth-1:0] din_a, din_b,
    output logic [bitwidth-1:0] dout,
    output logic zero_flag
    );
endmodule
