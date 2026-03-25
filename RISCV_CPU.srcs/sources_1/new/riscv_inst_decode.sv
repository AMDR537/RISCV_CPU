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
    output logic [7:0] mem_byte_mask,
    output logic ld_unsigned,
    output logic ebreak, ecall
    );

    typedef enum logic [4:0] { 
        LUI   = 5'b01101,
        AUIPC = 5'b00101,
        JAL   = 5'b00111,
        JALR  = 5'b11011,
        BRANCH = 5'b11000, // beq/bne/blt/bge
        LOAD   = 5'b00000,
        STORE  = 5'b01000,
        ALU_IMM = 5'b00100,
        ALU_REG = 5'b01100,
        SYSTEM  = 5'b11100
    } inst_type;
    typedef enum logic [1:0] { 
        ALU_SRC = 2'b00,
        PC_SRC = 2'b01,
        MEM_SRC = 2'b10,
        IMM_SRC = 2'b11
    } reg_mem_source;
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

    logic [4:0] inst_opcode;
    assign inst_opcode = inst_type'(inst[6:2]);
    assign funt3 = inst[14:12];
    assign funt7 = inst[31:25];



    always_comb begin : alu_ctrl
        unique case (inst_opcode)
            LUI, AUIPC, JAL, JALR: begin
                alu_opcode = ALU_PASS; // ALU_PASS
                alu_src_b_is_imm = 1;
            end 
            BRANCH: begin
                alu_opcode = ALU_SUB; // ALU_SUB
                alu_src_b_is_imm = 1;
            end
            LOAD, STORE: begin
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
            SYSTEM: begin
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
            LUI, AUIPC: begin
                reg_wr_src = IMM_SRC; // from immediate
                reg_wr_en = 1;
                mem_wr_en = 0;
                mem_rd_en = 0;
            end
            JAL, JALR: begin
                reg_wr_src = PC_SRC; // from PC+4
                reg_wr_en = 1;
                mem_wr_en = 0;
                mem_rd_en = 0;
            end
            BRANCH: begin
                reg_wr_src = ALU_SRC; // no write-back
                reg_wr_en = 0;
                mem_wr_en = 0;
                mem_rd_en = 0;
            end
            LOAD: begin
                reg_wr_src = MEM_SRC; // from memory
                reg_wr_en = 1;
                mem_wr_en = 0;
                mem_rd_en = 1;

            end
            STORE: begin
                reg_wr_src = ALU_SRC; // no write-back
                reg_wr_en = 0;
                mem_wr_en = 1;
                mem_rd_en = 0;
            end
            ALU_IMM, ALU_REG: begin
                reg_wr_src = ALU_SRC; // from ALU
                reg_wr_en = 1;
                mem_wr_en = 0;
                mem_rd_en = 0;
            end
            SYSTEM: begin
                reg_wr_src = ALU_SRC; 
                reg_wr_en = ecall || ebreak; // only write-back for ecall/ebreak
                mem_wr_en = 0;
                mem_rd_en = 0;
            end 
            default: begin
                reg_wr_src = 2'b00; 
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
                branch_opcode = {inst[14:12], inst[6:5]}; // beq/bne/blt/bge
                pc_gen_src = 1; // from PC+i
            end
            JAL: begin
                branch_opcode = 5'b00111; // jal
                pc_gen_src = 1; // from PC+i
            end
            JALR: begin
                branch_opcode = 5'b00011; // jalr
                pc_gen_src = 1; // from PC+i
            end
            SYSTEM: begin
                branch_opcode = ebreak ? 5'b01011 : 5'b00000; // ebreak or no branch
                pc_gen_src = 0; // from PC+4 (handled in pc_gen)
            end 
            default: begin
                branch_opcode = 5'b00000; // no branch
                pc_gen_src = 0; // from PC+4 (handled in pc_gen)
            end
        endcase
    end


    always_comb begin : ld_st_ctrl
        unique case (inst_opcode)
            LOAD: begin
                case (funt3[1:0])
                    LB: mem_byte_mask = 8'b00000001;
                    LH: mem_byte_mask = 8'b00000011;
                    LW: mem_byte_mask = 8'b00001111;
                    default: mem_byte_mask = 8'b00000000; // invalid load
                endcase
                ld_unsigned = funt3[2]; // LBU/LHU have bit 2 set
            end
            STORE: begin
                case (funt3[1:0])
                    SB: mem_byte_mask = 8'b00000001;
                    SH: mem_byte_mask = 8'b00000011;
                    SW: mem_byte_mask = 8'b00001111;
                    default: mem_byte_mask = 8'b00000000; // invalid store
                endcase
            end
            default: begin
                ld_unsigned = 0;
                mem_byte_mask = 8'b00000000; // no memory access
            end
        endcase
    end
    
    

endmodule
