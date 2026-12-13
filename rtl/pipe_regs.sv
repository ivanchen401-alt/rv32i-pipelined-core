module pipe_regs (
    input  logic        clk,
    input  logic        rst_n,

    // Hazard controls
    input  logic        if_id_stall,
    input  logic        if_id_flush,
    input  logic        id_ex_flush,

    // IF/ID in & out
    input  logic        if_id_in_valid,
    input  logic [31:0] if_id_in_pc,
    input  logic [31:0] if_id_in_pc4,
    input  logic [31:0] if_id_in_inst,
    output logic        if_id_out_valid,
    output logic [31:0] if_id_out_pc,
    output logic [31:0] if_id_out_pc4,
    output logic [31:0] if_id_out_inst,

    // ID/EX in & out
    input  logic        id_ex_in_valid,
    input  logic [31:0] id_ex_in_pc,
    input  logic [31:0] id_ex_in_pc4,
    input  logic [31:0] id_ex_in_rs1_data,
    input  logic [31:0] id_ex_in_rs2_data,
    input  logic [31:0] id_ex_in_imm,
    input  logic [4:0]  id_ex_in_rs1_addr,
    input  logic [4:0]  id_ex_in_rs2_addr,
    input  logic [4:0]  id_ex_in_rd_addr,
    input  logic [2:0]  id_ex_in_funct3,
    input  logic        id_ex_in_reg_write,
    input  logic        id_ex_in_alu_src_imm,
    input  logic        id_ex_in_alu_src_pc,
    input  logic        id_ex_in_lui_sel,
    input  logic        id_ex_in_mem_read,
    input  logic        id_ex_in_mem_write,
    input  logic        id_ex_in_branch,
    input  logic        id_ex_in_jump,
    input  logic        id_ex_in_jalr,
    input  logic [3:0]  id_ex_in_alu_op,
    output logic        id_ex_out_valid,
    output logic [31:0] id_ex_out_pc,
    output logic [31:0] id_ex_out_pc4,
    output logic [31:0] id_ex_out_rs1_data,
    output logic [31:0] id_ex_out_rs2_data,
    output logic [31:0] id_ex_out_imm,
    output logic [4:0]  id_ex_out_rs1_addr,
    output logic [4:0]  id_ex_out_rs2_addr,
    output logic [4:0]  id_ex_out_rd_addr,
    output logic [2:0]  id_ex_out_funct3,
    output logic        id_ex_out_reg_write,
    output logic        id_ex_out_alu_src_imm,
    output logic        id_ex_out_alu_src_pc,
    output logic        id_ex_out_lui_sel,
    output logic        id_ex_out_mem_read,
    output logic        id_ex_out_mem_write,
    output logic        id_ex_out_branch,
    output logic        id_ex_out_jump,
    output logic        id_ex_out_jalr,
    output logic [3:0]  id_ex_out_alu_op,

    // EX/MEM in & out
    input  logic        ex_mem_in_valid,
    input  logic [31:0] ex_mem_in_pc4,
    input  logic [31:0] ex_mem_in_alu_result,
    input  logic [31:0] ex_mem_in_store_data,
    input  logic [4:0]  ex_mem_in_rd_addr,
    input  logic        ex_mem_in_reg_write,
    input  logic        ex_mem_in_mem_read,
    input  logic        ex_mem_in_mem_write,
    input  logic        ex_mem_in_jump,
    output logic        ex_mem_out_valid,
    output logic [31:0] ex_mem_out_pc4,
    output logic [31:0] ex_mem_out_alu_result,
    output logic [31:0] ex_mem_out_store_data,
    output logic [4:0]  ex_mem_out_rd_addr,
    output logic        ex_mem_out_reg_write,
    output logic        ex_mem_out_mem_read,
    output logic        ex_mem_out_mem_write,
    output logic        ex_mem_out_jump,

    // MEM/WB in & out
    input  logic        mem_wb_in_valid,
    input  logic [31:0] mem_wb_in_pc4,
    input  logic [31:0] mem_wb_in_alu_result,
    input  logic [31:0] mem_wb_in_mem_data,
    input  logic [4:0]  mem_wb_in_rd_addr,
    input  logic        mem_wb_in_reg_write,
    input  logic        mem_wb_in_mem_read,
    input  logic        mem_wb_in_jump,
    output logic        mem_wb_out_valid,
    output logic [31:0] mem_wb_out_pc4,
    output logic [31:0] mem_wb_out_alu_result,
    output logic [31:0] mem_wb_out_mem_data,
    output logic [4:0]  mem_wb_out_rd_addr,
    output logic        mem_wb_out_reg_write,
    output logic        mem_wb_out_mem_read,
    output logic        mem_wb_out_jump
);
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            if_id_out_valid       <= 1'b0;
            if_id_out_pc          <= 32'h0;
            if_id_out_pc4         <= 32'h0;
            if_id_out_inst        <= 32'h0000_0013;

            id_ex_out_valid       <= 1'b0;
            id_ex_out_pc          <= 32'h0;
            id_ex_out_pc4         <= 32'h0;
            id_ex_out_rs1_data    <= 32'h0;
            id_ex_out_rs2_data    <= 32'h0;
            id_ex_out_imm         <= 32'h0;
            id_ex_out_rs1_addr    <= 5'd0;
            id_ex_out_rs2_addr    <= 5'd0;
            id_ex_out_rd_addr     <= 5'd0;
            id_ex_out_funct3      <= 3'd0;
            id_ex_out_reg_write   <= 1'b0;
            id_ex_out_alu_src_imm <= 1'b0;
            id_ex_out_alu_src_pc  <= 1'b0;
            id_ex_out_lui_sel     <= 1'b0;
            id_ex_out_mem_read    <= 1'b0;
            id_ex_out_mem_write   <= 1'b0;
            id_ex_out_branch      <= 1'b0;
            id_ex_out_jump        <= 1'b0;
            id_ex_out_jalr        <= 1'b0;
            id_ex_out_alu_op      <= 4'd0;

            ex_mem_out_valid      <= 1'b0;
            ex_mem_out_pc4        <= 32'h0;
            ex_mem_out_alu_result <= 32'h0;
            ex_mem_out_store_data <= 32'h0;
            ex_mem_out_rd_addr    <= 5'd0;
            ex_mem_out_reg_write  <= 1'b0;
            ex_mem_out_mem_read   <= 1'b0;
            ex_mem_out_mem_write  <= 1'b0;
            ex_mem_out_jump       <= 1'b0;

            mem_wb_out_valid      <= 1'b0;
            mem_wb_out_pc4        <= 32'h0;
            mem_wb_out_alu_result <= 32'h0;
            mem_wb_out_mem_data   <= 32'h0;
            mem_wb_out_rd_addr    <= 5'd0;
            mem_wb_out_reg_write  <= 1'b0;
            mem_wb_out_mem_read   <= 1'b0;
            mem_wb_out_jump       <= 1'b0;
        end else begin
            // IF/ID
            if (if_id_flush) begin
                if_id_out_valid <= 1'b0;
                if_id_out_pc    <= 32'h0;
                if_id_out_pc4   <= 32'h0;
                if_id_out_inst  <= 32'h0000_0013;
            end else if (!if_id_stall) begin
                if_id_out_valid <= if_id_in_valid;
                if_id_out_pc    <= if_id_in_pc;
                if_id_out_pc4   <= if_id_in_pc4;
                if_id_out_inst  <= if_id_in_inst;
            end

            // ID/EX
            if (id_ex_flush) begin
                id_ex_out_valid       <= 1'b0;
                id_ex_out_pc          <= 32'h0;
                id_ex_out_pc4         <= 32'h0;
                id_ex_out_rs1_data    <= 32'h0;
                id_ex_out_rs2_data    <= 32'h0;
                id_ex_out_imm         <= 32'h0;
                id_ex_out_rs1_addr    <= 5'd0;
                id_ex_out_rs2_addr    <= 5'd0;
                id_ex_out_rd_addr     <= 5'd0;
                id_ex_out_funct3      <= 3'd0;
                id_ex_out_reg_write   <= 1'b0;
                id_ex_out_alu_src_imm <= 1'b0;
                id_ex_out_alu_src_pc  <= 1'b0;
                id_ex_out_lui_sel     <= 1'b0;
                id_ex_out_mem_read    <= 1'b0;
                id_ex_out_mem_write   <= 1'b0;
                id_ex_out_branch      <= 1'b0;
                id_ex_out_jump        <= 1'b0;
                id_ex_out_jalr        <= 1'b0;
                id_ex_out_alu_op      <= 4'd0;
            end else begin
                id_ex_out_valid       <= id_ex_in_valid;
                id_ex_out_pc          <= id_ex_in_pc;
                id_ex_out_pc4         <= id_ex_in_pc4;
                id_ex_out_rs1_data    <= id_ex_in_rs1_data;
                id_ex_out_rs2_data    <= id_ex_in_rs2_data;
                id_ex_out_imm         <= id_ex_in_imm;
                id_ex_out_rs1_addr    <= id_ex_in_rs1_addr;
                id_ex_out_rs2_addr    <= id_ex_in_rs2_addr;
                id_ex_out_rd_addr     <= id_ex_in_rd_addr;
                id_ex_out_funct3      <= id_ex_in_funct3;
                id_ex_out_reg_write   <= id_ex_in_reg_write;
                id_ex_out_alu_src_imm <= id_ex_in_alu_src_imm;
                id_ex_out_alu_src_pc  <= id_ex_in_alu_src_pc;
                id_ex_out_lui_sel     <= id_ex_in_lui_sel;
                id_ex_out_mem_read    <= id_ex_in_mem_read;
                id_ex_out_mem_write   <= id_ex_in_mem_write;
                id_ex_out_branch      <= id_ex_in_branch;
                id_ex_out_jump        <= id_ex_in_jump;
                id_ex_out_jalr        <= id_ex_in_jalr;
                id_ex_out_alu_op      <= id_ex_in_alu_op;
            end

            // EX/MEM
            ex_mem_out_valid      <= ex_mem_in_valid;
            ex_mem_out_pc4        <= ex_mem_in_pc4;
            ex_mem_out_alu_result <= ex_mem_in_alu_result;
            ex_mem_out_store_data <= ex_mem_in_store_data;
            ex_mem_out_rd_addr    <= ex_mem_in_rd_addr;
            ex_mem_out_reg_write  <= ex_mem_in_reg_write;
            ex_mem_out_mem_read   <= ex_mem_in_mem_read;
            ex_mem_out_mem_write  <= ex_mem_in_mem_write;
            ex_mem_out_jump       <= ex_mem_in_jump;

            // MEM/WB
            mem_wb_out_valid      <= mem_wb_in_valid;
            mem_wb_out_pc4        <= mem_wb_in_pc4;
            mem_wb_out_alu_result <= mem_wb_in_alu_result;
            mem_wb_out_mem_data   <= mem_wb_in_mem_data;
            mem_wb_out_rd_addr    <= mem_wb_in_rd_addr;
            mem_wb_out_reg_write  <= mem_wb_in_reg_write;
            mem_wb_out_mem_read   <= mem_wb_in_mem_read;
            mem_wb_out_jump       <= mem_wb_in_jump;
        end
    end
endmodule