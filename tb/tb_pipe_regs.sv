`timescale 1ns/1ps

module tb_pipe_regs;
    logic        clk;
    logic        rst_n;
    logic        if_id_stall;
    logic        if_id_flush;
    logic        id_ex_flush;

    logic        if_id_in_valid;
    logic [31:0] if_id_in_pc;
    logic [31:0] if_id_in_pc4;
    logic [31:0] if_id_in_inst;
    logic        if_id_out_valid;
    logic [31:0] if_id_out_pc;
    logic [31:0] if_id_out_pc4;
    logic [31:0] if_id_out_inst;

    logic        id_ex_out_valid;
    logic [31:0] id_ex_out_pc;
    logic [31:0] id_ex_out_pc4;
    logic [31:0] id_ex_out_rs1_data;
    logic [31:0] id_ex_out_rs2_data;
    logic [31:0] id_ex_out_imm;
    logic [4:0]  id_ex_out_rs1_addr;
    logic [4:0]  id_ex_out_rs2_addr;
    logic [4:0]  id_ex_out_rd_addr;
    logic [2:0]  id_ex_out_funct3;
    logic        id_ex_out_reg_write;
    logic        id_ex_out_alu_src_imm;
    logic        id_ex_out_alu_src_pc;
    logic        id_ex_out_lui_sel;
    logic        id_ex_out_mem_read;
    logic        id_ex_out_mem_write;
    logic [3:0]  id_ex_out_alu_op;

    logic        ex_mem_out_valid;
    logic [31:0] ex_mem_out_pc4;
    logic [31:0] ex_mem_out_alu_result;
    logic [31:0] ex_mem_out_store_data;
    logic [4:0]  ex_mem_out_rd_addr;
    logic        ex_mem_out_reg_write;
    logic        ex_mem_out_mem_read;
    logic        ex_mem_out_mem_write;

    logic        mem_wb_out_valid;
    logic [31:0] mem_wb_out_pc4;
    logic [31:0] mem_wb_out_alu_result;
    logic [31:0] mem_wb_out_mem_data;
    logic [4:0]  mem_wb_out_rd_addr;
    logic        mem_wb_out_reg_write;
    logic        mem_wb_out_mem_read;

    pipe_regs dut (
        .clk(clk),
        .rst_n(rst_n),
        .if_id_stall(if_id_stall),
        .if_id_flush(if_id_flush),
        .id_ex_flush(id_ex_flush),

        .if_id_in_valid(if_id_in_valid),
        .if_id_in_pc(if_id_in_pc),
        .if_id_in_pc4(if_id_in_pc4),
        .if_id_in_inst(if_id_in_inst),
        .if_id_out_valid(if_id_out_valid),
        .if_id_out_pc(if_id_out_pc),
        .if_id_out_pc4(if_id_out_pc4),
        .if_id_out_inst(if_id_out_inst),

        .id_ex_in_valid(if_id_out_valid),
        .id_ex_in_pc(if_id_out_pc),
        .id_ex_in_pc4(if_id_out_pc4),
        .id_ex_in_rs1_data(32'h11),
        .id_ex_in_rs2_data(32'h22),
        .id_ex_in_imm(32'h33),
        .id_ex_in_rs1_addr(5'd1),
        .id_ex_in_rs2_addr(5'd2),
        .id_ex_in_rd_addr(5'd3),
        .id_ex_in_funct3(3'd0),
        .id_ex_in_reg_write(1'b1),
        .id_ex_in_alu_src_imm(1'b0),
        .id_ex_in_alu_src_pc(1'b0),
        .id_ex_in_lui_sel(1'b0),
        .id_ex_in_mem_read(1'b0),
        .id_ex_in_mem_write(1'b0),
        .id_ex_in_alu_op(4'd0),
        .id_ex_out_valid(id_ex_out_valid),
        .id_ex_out_pc(id_ex_out_pc),
        .id_ex_out_pc4(id_ex_out_pc4),
        .id_ex_out_rs1_data(id_ex_out_rs1_data),
        .id_ex_out_rs2_data(id_ex_out_rs2_data),
        .id_ex_out_imm(id_ex_out_imm),
        .id_ex_out_rs1_addr(id_ex_out_rs1_addr),
        .id_ex_out_rs2_addr(id_ex_out_rs2_addr),
        .id_ex_out_rd_addr(id_ex_out_rd_addr),
        .id_ex_out_funct3(id_ex_out_funct3),
        .id_ex_out_reg_write(id_ex_out_reg_write),
        .id_ex_out_alu_src_imm(id_ex_out_alu_src_imm),
        .id_ex_out_alu_src_pc(id_ex_out_alu_src_pc),
        .id_ex_out_lui_sel(id_ex_out_lui_sel),
        .id_ex_out_mem_read(id_ex_out_mem_read),
        .id_ex_out_mem_write(id_ex_out_mem_write),
        .id_ex_out_alu_op(id_ex_out_alu_op),

        .ex_mem_in_valid(id_ex_out_valid),
        .ex_mem_in_pc4(id_ex_out_pc4),
        .ex_mem_in_alu_result(32'h33),
        .ex_mem_in_store_data(id_ex_out_rs2_data),
        .ex_mem_in_rd_addr(id_ex_out_rd_addr),
        .ex_mem_in_reg_write(id_ex_out_reg_write),
        .ex_mem_in_mem_read(id_ex_out_mem_read),
        .ex_mem_in_mem_write(id_ex_out_mem_write),
        .ex_mem_out_valid(ex_mem_out_valid),
        .ex_mem_out_pc4(ex_mem_out_pc4),
        .ex_mem_out_alu_result(ex_mem_out_alu_result),
        .ex_mem_out_store_data(ex_mem_out_store_data),
        .ex_mem_out_rd_addr(ex_mem_out_rd_addr),
        .ex_mem_out_reg_write(ex_mem_out_reg_write),
        .ex_mem_out_mem_read(ex_mem_out_mem_read),
        .ex_mem_out_mem_write(ex_mem_out_mem_write),

        .mem_wb_in_valid(ex_mem_out_valid),
        .mem_wb_in_pc4(ex_mem_out_pc4),
        .mem_wb_in_alu_result(ex_mem_out_alu_result),
        .mem_wb_in_mem_data(32'h0),
        .mem_wb_in_rd_addr(ex_mem_out_rd_addr),
        .mem_wb_in_reg_write(ex_mem_out_reg_write),
        .mem_wb_in_mem_read(ex_mem_out_mem_read),
        .mem_wb_out_valid(mem_wb_out_valid),
        .mem_wb_out_pc4(mem_wb_out_pc4),
        .mem_wb_out_alu_result(mem_wb_out_alu_result),
        .mem_wb_out_mem_data(mem_wb_out_mem_data),
        .mem_wb_out_rd_addr(mem_wb_out_rd_addr),
        .mem_wb_out_reg_write(mem_wb_out_reg_write),
        .mem_wb_out_mem_read(mem_wb_out_mem_read)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst_n = 1'b0;
        if_id_stall = 1'b0;
        if_id_flush = 1'b0;
        id_ex_flush = 1'b0;
        if_id_in_valid = 1'b0;
        if_id_in_pc = 32'h0;
        if_id_in_pc4 = 32'h0;
        if_id_in_inst = 32'h0000_0013;

        @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        // Inject one valid instruction into IF/ID
        if_id_in_valid = 1'b1;
        if_id_in_pc    = 32'h0000_0000;
        if_id_in_pc4   = 32'h0000_0004;
        if_id_in_inst  = 32'h0050_0093;
        @(posedge clk); #1;

        // Stall IF/ID while instruction moves to ID/EX
        if_id_stall    = 1'b1;
        if_id_in_inst  = 32'h00a0_0113;
        @(posedge clk); #1;
        if (if_id_out_inst !== 32'h0050_0093 || !id_ex_out_valid) begin
            $display("FAIL stall/advance: if_id=%h id_ex_valid=%b", if_id_out_inst, id_ex_out_valid);
            $fatal(1);
        end

        // Release stall and advance another cycle
        if_id_stall = 1'b0;
        @(posedge clk); #1;

        // Flush IF/ID and ID/EX
        if_id_flush = 1'b1;
        id_ex_flush = 1'b1;
        @(posedge clk); #1;
        if (if_id_out_valid !== 1'b0 || id_ex_out_valid !== 1'b0) begin
            $display("FAIL flush: if_id_v=%b id_ex_v=%b", if_id_out_valid, id_ex_out_valid);
            $fatal(1);
        end

        $display("PASS: tb_pipe_regs");
        $finish;
    end
endmodule