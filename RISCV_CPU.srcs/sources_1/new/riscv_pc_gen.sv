`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/03/18 08:54:21
// Design Name: 
// Module Name: riscv_pc_gen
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


module riscv_pc_gen #(
    parameter bitwidth = 32
)(
    input logic rst_n,
    input [4:0] branch_opcode,
    input pc_gen_src,
    input logic [bitwidth-1:0] pc,
    input logic [bitwidth-1:0] imm,
    input logic [bitwidth-1:0] alu_data,
    input alu_zero_flag,
    output logic [bitwidth-1:0] pc_next,
    output logic pc_gen_data
    );

    logic [bitwidth-1:0] pc_4;
    logic [bitwidth-1:0] pc_i;
    assign pc_4 = pc + 4;
    assign pc_i = pc + imm;
    assign pc_gen_data = pc_gen_src ? pc_i : pc_4;

    always_comb begin : branch
        if (!rst_n) begin
            pc_next = {bitwidth{1'b0}};
        end else begin
            casez (branch_opcode)
                5'b00000: pc_next = pc_4; // no branch 
                5'b01011: pc_next = pc; // ebreak
                5'b00111: pc_next = pc_i; // jal
                5'b00011: pc_next = alu_data; // jalr
                5'b00?01: pc_next = (branch_opcode[2] ^ (alu_data == {bitwidth{1'b0}})) ? pc_i : pc_4; // beq/bne
                5'b1??01: pc_next = (branch_opcode[2] ^ alu_data[0]) ? pc_i : pc_4; // blt/bge

                default: pc_next = pc_4; // default to no branch
            endcase
        end
    end

endmodule
