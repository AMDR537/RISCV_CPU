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

    // Give each ALU control code a semantic name to improve readability.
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


    alu_ctl_t alu_op;

    always_comb begin
        alu_op = alu_ctl_t'(ctl_in);
        dout = {bitwidth{1'b0}};

        unique case (alu_op)
            ALU_ADD:  dout = din_a + din_b;
            ALU_SUB:  dout = din_a - din_b;
            ALU_AND:  dout = din_a & din_b;
            ALU_OR:   dout = din_a | din_b;
            ALU_XOR:  dout = din_a ^ din_b;
            ALU_SLT:  dout = {{(bitwidth-1){1'b0}}, ($signed(din_a) < $signed(din_b))};
            ALU_SLTU: dout = {{(bitwidth-1){1'b0}}, (din_a < din_b)};
            ALU_SLL:  dout = din_a << din_b[$clog2(bitwidth)-1:0];
            ALU_SRL:  dout = din_a >> din_b[$clog2(bitwidth)-1:0];
            ALU_SRA:  dout = $signed(din_a) >>> din_b[$clog2(bitwidth)-1:0];
            ALU_PASS: dout = din_b;
            default:  dout = {bitwidth{1'b0}};
        endcase
    end

    always_comb begin
        zero_flag = (dout == {bitwidth{1'b0}});
    end

endmodule
