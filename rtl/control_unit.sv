module control_unit (
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    output logic       reg_write,
    output logic       alu_src_imm,
    output logic       alu_src_pc,
    output logic       lui_sel,
    output logic       mem_read,
    output logic       mem_write,
    output logic       branch,
    output logic       jump,
    output logic       jalr,
    output logic [3:0] alu_op
);
    localparam logic [3:0]
        ALU_ADD  = 4'd0,
        ALU_SUB  = 4'd1,
        ALU_SLL  = 4'd2,
        ALU_SLT  = 4'd3,
        ALU_SLTU = 4'd4,
        ALU_XOR  = 4'd5,
        ALU_SRL  = 4'd6,
        ALU_SRA  = 4'd7,
        ALU_OR   = 4'd8,
        ALU_AND  = 4'd9;

    always_comb begin
        reg_write   = 1'b0;
        alu_src_imm = 1'b0;
        alu_src_pc  = 1'b0;
        lui_sel     = 1'b0;
        mem_read    = 1'b0;
        mem_write   = 1'b0;
        branch      = 1'b0;
        jump        = 1'b0;
        jalr        = 1'b0;
        alu_op      = ALU_ADD;

        unique case (opcode)
            // I-type arithmetic/logic
            7'b0010011: begin
                reg_write   = 1'b1;
                alu_src_imm = 1'b1;
                unique case (funct3)
                    3'b000:  alu_op = ALU_ADD;
                    3'b010:  alu_op = ALU_SLT;
                    3'b011:  alu_op = ALU_SLTU;
                    3'b100:  alu_op = ALU_XOR;
                    3'b110:  alu_op = ALU_OR;
                    3'b111:  alu_op = ALU_AND;
                    3'b001:  alu_op = ALU_SLL;
                    3'b101:  alu_op = (funct7[5]) ? ALU_SRA : ALU_SRL;
                    default: alu_op = ALU_ADD;
                endcase
            end

            // R-type arithmetic/logic
            7'b0110011: begin
                reg_write   = 1'b1;
                alu_src_imm = 1'b0;
                unique case (funct3)
                    3'b000:  alu_op = (funct7[5]) ? ALU_SUB : ALU_ADD;
                    3'b001:  alu_op = ALU_SLL;
                    3'b010:  alu_op = ALU_SLT;
                    3'b011:  alu_op = ALU_SLTU;
                    3'b100:  alu_op = ALU_XOR;
                    3'b101:  alu_op = (funct7[5]) ? ALU_SRA : ALU_SRL;
                    3'b110:  alu_op = ALU_OR;
                    3'b111:  alu_op = ALU_AND;
                    default: alu_op = ALU_ADD;
                endcase
            end

            // Load (LW)
            7'b0000011: begin
                reg_write   = 1'b1;
                alu_src_imm = 1'b1;
                mem_read    = 1'b1;
                alu_op      = ALU_ADD;
            end

            // Store (SW)
            7'b0100011: begin
                alu_src_imm = 1'b1;
                mem_write   = 1'b1;
                alu_op      = ALU_ADD;
            end

            // Branch (BEQ, BNE, BLT, BGE, BLTU, BGEU)
            7'b1100011: begin
                branch = 1'b1;
                alu_op = ALU_SUB;
            end

            // JAL
            7'b1101111: begin
                reg_write = 1'b1;
                jump      = 1'b1;
            end

            // JALR
            7'b1100111: begin
                reg_write   = 1'b1;
                alu_src_imm = 1'b1;
                jump        = 1'b1;
                jalr        = 1'b1;
                alu_op      = ALU_ADD;
            end

            // LUI
            7'b0110111: begin
                reg_write   = 1'b1;
                alu_src_imm = 1'b1;
                lui_sel     = 1'b1;
                alu_op      = ALU_ADD;
            end

            // AUIPC
            7'b0010111: begin
                reg_write   = 1'b1;
                alu_src_imm = 1'b1;
                alu_src_pc  = 1'b1;
                alu_op      = ALU_ADD;
            end

            default: begin
                reg_write   = 1'b0;
                alu_src_imm = 1'b0;
                alu_src_pc  = 1'b0;
                lui_sel     = 1'b0;
                mem_read    = 1'b0;
                mem_write   = 1'b0;
                branch      = 1'b0;
                jump        = 1'b0;
                jalr        = 1'b0;
                alu_op      = ALU_ADD;
            end
        endcase
    end
endmodule