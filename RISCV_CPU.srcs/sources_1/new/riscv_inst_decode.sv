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


package inst_decode_type;
    typedef enum logic [4:0] { 
        LUI   = 5'b01101,
        AUIPC = 5'b00101,
        JAL   = 5'b11011,
        JALR  = 5'b11001,
        BRANCH = 5'b11000, // beq/bne/blt/bge
        LOAD   = 5'b00000,
        STORE  = 5'b01000,
        ALU_IMM = 5'b00100,
        ALU_REG = 5'b01100,
        FENCE  = 5'b00011,
        SYSTEM  = 5'b11100
    } inst_type;
    typedef enum logic [1:0] { 
        ALU_SRC = 2'b00,
        PC_SRC = 2'b01,
        MEM_SRC = 2'b10,
        IMM_SRC = 2'b11
    } reg_wr_source;
    typedef enum logic [1:0] { 
        ALU_ADD = 2'b00,
        ALU_SUB = 2'b01,
        ALU_FUNC = 2'b10,
        ALU_PASS = 2'b11
    } alu_ctrl_type;
    typedef enum logic [1:0] { 
        LB = 2'b00,
        LH = 2'b01,
        LW = 2'b10
    } ld_ins_size;
    typedef enum logic [1:0] { 
        SB = 2'b00,
        SH = 2'b01,
        SW = 2'b10
    } st_ins_size;

    
endpackage

import inst_decode_type::*;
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
    output logic [3:0] mem_byte_mask,
    output logic ld_unsigned,
    output logic ebreak, ecall
    );


    inst_type inst_opcode;
    assign inst_opcode = inst_type'(inst[6:2]);
    assign funt3 = inst[14:12];
    assign funt7 = inst[31:25];



    always_comb begin : alu_ctrl
        unique case (inst_opcode)
            LUI, AUIPC, JAL: begin
                alu_opcode = ALU_PASS; // ALU_PASS
                alu_src_b_is_imm = 1;
            end 
            BRANCH: begin
                alu_opcode = ALU_SUB; // ALU_SUB
                alu_src_b_is_imm = 0;
            end
            LOAD, STORE, JALR: begin
                alu_opcode = ALU_ADD; // ALU_ADD
                alu_src_b_is_imm = 1;
            end
            ALU_IMM: begin
                alu_opcode = ALU_FUNC; // ALU determined by funct3/funct7
                alu_src_b_is_imm = 1;
            end
            ALU_REG: begin
                alu_opcode = ALU_FUNC; // ALU determined by funct3/funct7
                alu_src_b_is_imm = 0;
            end
            SYSTEM, FENCE: begin
                alu_opcode = ALU_PASS;
                alu_src_b_is_imm = 0;
            end 
            default: begin
                alu_opcode = ALU_PASS;
                alu_src_b_is_imm = 0;
            end
        endcase
    end

    always_comb begin : reg_mem_ctrl
        unique case (inst_opcode)
            LUI: begin
                reg_wr_src = IMM_SRC; // from immediate
                pc_gen_src = 1; // use PC_GEN for LUI/AUIPC
                reg_wr_en = 1;
                mem_wr_en = 0;
                mem_rd_en = 0;
            end
            AUIPC: begin
                reg_wr_src = PC_SRC; // from PC_GEN : PC+imm
                pc_gen_src = 1; // use PC_GEN for LUI/AUIPC
                reg_wr_en = 1;
                mem_wr_en = 0;
                mem_rd_en = 0;
            end
            JAL, JALR: begin
                reg_wr_src = PC_SRC; // from PC_GEN : PC+4
                pc_gen_src = 0; // use PC_GEN for JAL/JALR
                reg_wr_en = 1;
                mem_wr_en = 0;
                mem_rd_en = 0;
            end
            BRANCH: begin
                reg_wr_src = ALU_SRC; // no write-back
                pc_gen_src = 0; // use ALU result for branch target
                reg_wr_en = 0;
                mem_wr_en = 0;
                mem_rd_en = 0;
            end
            LOAD: begin
                reg_wr_src = MEM_SRC; // from memory
                pc_gen_src = 0; // use ALU result for memory address
                reg_wr_en = 1;
                mem_wr_en = 0;
                mem_rd_en = 1;

            end
            STORE: begin
                reg_wr_src = ALU_SRC; // no write-back
                pc_gen_src = 0; // use ALU result for memory address
                reg_wr_en = 0;
                mem_wr_en = 1;
                mem_rd_en = 0;
            end
            ALU_IMM, ALU_REG: begin
                reg_wr_src = ALU_SRC; // from ALU
                pc_gen_src = 0; // use ALU result for memory address
                reg_wr_en = 1;
                mem_wr_en = 0;
                mem_rd_en = 0;
            end
            SYSTEM, FENCE: begin
                reg_wr_src = ALU_SRC; 
                pc_gen_src = 0;
                reg_wr_en = ecall || ebreak; // only write-back for ecall/ebreak
                mem_wr_en = 0;
                mem_rd_en = 0;
            end 
            default: begin
                reg_wr_src = ALU_SRC; 
                pc_gen_src = 0;
                reg_wr_en = 0;
                mem_wr_en = 0;
                mem_rd_en = 0;
            end
        endcase
    end

    always_comb begin : ec_eb_ctrl
        ecall = (inst_opcode == SYSTEM) && (funt3 == 3'b000) && (funt7 == 7'b0000000);
        ebreak = (inst_opcode == SYSTEM) && (funt3 == 3'b000) && (funt7 == 7'b0000001);
    end

    always_comb begin : br_pc_ctrl
        unique case (inst_opcode)
            BRANCH: begin
                branch_opcode = {inst[14:12], inst[2:1]}; // beq/bne/blt/bge
            end
            JAL: begin
                branch_opcode = 5'b00111; // jal
            end
            JALR: begin
                branch_opcode = 5'b00011; // jalr
            end
            SYSTEM: begin
                branch_opcode = ebreak ? 5'b01011 : 5'b00000; // ebreak or no branch
            end 
            default: begin
                branch_opcode = 5'b00000; // no branch
            end
        endcase
    end


    always_comb begin : ld_st_ctrl
        unique case (inst_opcode)
            LOAD: begin
                case (funt3[1:0])
                    LB: mem_byte_mask = 4'b0001;
                    LH: mem_byte_mask = 4'b0011;
                    LW: mem_byte_mask = 4'b1111;
                    default: mem_byte_mask = 4'b0000; // invalid load
                endcase
                ld_unsigned = funt3[2]; // LBU/LHU have bit 2 set
            end
            STORE: begin
                case (funt3[1:0])
                    SB: mem_byte_mask = 4'b0001;
                    SH: mem_byte_mask = 4'b0011;
                    SW: mem_byte_mask = 4'b1111;
                    default: mem_byte_mask = 4'b0000; // invalid store
                endcase
                ld_unsigned = 0; 
            end
            default: begin
                ld_unsigned = 0;
                mem_byte_mask = 4'b0000; // no memory access
            end
        endcase
    end
    
    

endmodule
