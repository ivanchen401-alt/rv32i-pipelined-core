module rv32i_core #(
    parameter int IMEM_WORDS = 256,
    parameter int DMEM_WORDS = 256
) (
    input  logic        clk,
    input  logic        rst_n,
    output logic [31:0] dbg_pc,
    output logic [31:0] dbg_inst,
    output logic        dbg_wb_valid,
    output logic [4:0]  dbg_wb_rd,
    output logic [31:0] dbg_wb_data
);
    // Hazard & control signals
    logic       pc_en;
    logic       if_id_stall;
    logic       if_id_flush;
    logic       hz_id_ex_flush;
    logic       ctrl_id_ex_flush;
    logic [1:0] forward_a;
    logic [1:0] forward_b;

    // IF stage
    logic [31:0] pc_q;
    logic [31:0] pc_plus4_if;
    logic [31:0] next_pc_if;
    logic [31:0] inst_if;

    // IF/ID stage
    logic        if_id_valid;
    logic [31:0] if_id_pc;
    logic [31:0] if_id_pc4;
    logic [31:0] if_id_inst;

    // ID stage
    logic [4:0]  rs1_addr_id;
    logic [4:0]  rs2_addr_id;
    logic [4:0]  rd_addr_id;
    logic [2:0]  funct3_id;
    logic [6:0]  funct7_id;
    logic [31:0] rs1_data_id;
    logic [31:0] rs2_data_id;
    logic [31:0] imm_id;
    logic        reg_write_id;
    logic        alu_src_imm_id;
    logic        alu_src_pc_id;
    logic        lui_sel_id;
    logic        mem_read_id;
    logic        mem_write_id;
    logic        branch_id;
    logic        jump_id;
    logic        jalr_id;
    logic [3:0]  alu_op_id;
    logic        id_ex_in_valid;

    // ID/EX stage
    logic        id_ex_valid;
    logic [31:0] id_ex_pc;
    logic [31:0] id_ex_pc4;
    logic [31:0] id_ex_rs1_data;
    logic [31:0] id_ex_rs2_data;
    logic [31:0] id_ex_imm;
    logic [4:0]  id_ex_rs1_addr;
    logic [4:0]  id_ex_rs2_addr;
    logic [4:0]  id_ex_rd_addr;
    logic [2:0]  id_ex_funct3;
    logic        id_ex_reg_write;
    logic        id_ex_alu_src_imm;
    logic        id_ex_alu_src_pc;
    logic        id_ex_lui_sel;
    logic        id_ex_mem_read;
    logic        id_ex_mem_write;
    logic        id_ex_branch;
    logic        id_ex_jump;
    logic        id_ex_jalr;
    logic [3:0]  id_ex_alu_op;

    // EX stage
    logic [31:0] fwd_rs1_ex;
    logic [31:0] fwd_rs2_ex;
    logic [31:0] alu_a_ex;
    logic [31:0] alu_b_ex;
    logic [31:0] alu_raw_ex;
    logic [31:0] alu_result_ex;
    logic        branch_taken_ex;
    logic        pc_redirect_ex;
    logic [31:0] pc_target_ex;

    // EX/MEM stage
    logic        ex_mem_valid;
    logic [31:0] ex_mem_pc4;
    logic [31:0] ex_mem_alu_result;
    logic [31:0] ex_mem_store_data;
    logic [4:0]  ex_mem_rd_addr;
    logic        ex_mem_reg_write;
    logic        ex_mem_mem_read;
    logic        ex_mem_mem_write;
    logic        ex_mem_jump;

    // MEM stage
    logic [31:0] mem_read_data_mem;

    // MEM/WB stage
    logic        mem_wb_valid;
    logic [31:0] mem_wb_pc4;
    logic [31:0] mem_wb_alu_result;
    logic [31:0] mem_wb_mem_data;
    logic [4:0]  mem_wb_rd_addr;
    logic        mem_wb_reg_write;
    logic        mem_wb_mem_read;
    logic        mem_wb_jump;

    // WB stage
    logic [31:0] wb_data;
    logic        wb_we;

    // ---------------- IF ----------------
    assign pc_plus4_if = pc_q + 32'd4;
    assign next_pc_if  = pc_redirect_ex ? pc_target_ex : pc_plus4_if;
    assign if_id_flush = pc_redirect_ex;

    pc_reg u_pc_reg (
        .clk(clk),
        .rst_n(rst_n),
        .pc_en(pc_en || pc_redirect_ex),
        .next_pc(next_pc_if),
        .pc(pc_q)
    );

    imem #(
        .WORDS(IMEM_WORDS)
    ) u_imem (
        .addr(pc_q),
        .inst(inst_if)
    );

    // ---------------- ID ----------------
    assign rs1_addr_id = if_id_inst[19:15];
    assign rs2_addr_id = if_id_inst[24:20];
    assign rd_addr_id  = if_id_inst[11:7];
    assign funct3_id   = if_id_inst[14:12];
    assign funct7_id   = if_id_inst[31:25];

    assign wb_we   = mem_wb_valid && mem_wb_reg_write && (mem_wb_rd_addr != 5'd0);
    assign wb_data = mem_wb_jump     ? mem_wb_pc4 :
                     mem_wb_mem_read ? mem_wb_mem_data :
                                       mem_wb_alu_result;

    reg_file u_reg_file (
        .clk(clk),
        .rst_n(rst_n),
        .we(wb_we),
        .rs1_addr(rs1_addr_id),
        .rs2_addr(rs2_addr_id),
        .rd_addr(mem_wb_rd_addr),
        .rd_data(wb_data),
        .rs1_data(rs1_data_id),
        .rs2_data(rs2_data_id)
    );

    imm_gen u_imm_gen (
        .inst(if_id_inst),
        .imm(imm_id)
    );

    control_unit u_control_unit (
        .opcode(if_id_inst[6:0]),
        .funct3(funct3_id),
        .funct7(funct7_id),
        .reg_write(reg_write_id),
        .alu_src_imm(alu_src_imm_id),
        .alu_src_pc(alu_src_pc_id),
        .lui_sel(lui_sel_id),
        .mem_read(mem_read_id),
        .mem_write(mem_write_id),
        .branch(branch_id),
        .jump(jump_id),
        .jalr(jalr_id),
        .alu_op(alu_op_id)
    );

    assign id_ex_in_valid = if_id_valid && !hz_id_ex_flush && !pc_redirect_ex;

    // ---------------- HAZARD ----------------
    hazard_unit u_hazard_unit (
        .id_ex_valid(id_ex_valid),
        .id_ex_mem_read(id_ex_mem_read),
        .id_ex_rs1(id_ex_rs1_addr),
        .id_ex_rs2(id_ex_rs2_addr),
        .id_ex_rd(id_ex_rd_addr),
        .if_id_rs1(rs1_addr_id),
        .if_id_rs2(rs2_addr_id),
        .ex_mem_valid(ex_mem_valid),
        .ex_mem_reg_write(ex_mem_reg_write),
        .ex_mem_rd(ex_mem_rd_addr),
        .mem_wb_valid(mem_wb_valid),
        .mem_wb_reg_write(mem_wb_reg_write),
        .mem_wb_rd(mem_wb_rd_addr),
        .forward_a(forward_a),
        .forward_b(forward_b),
        .pc_en(pc_en),
        .if_id_stall(if_id_stall),
        .id_ex_flush(hz_id_ex_flush)
    );

    assign ctrl_id_ex_flush = hz_id_ex_flush || pc_redirect_ex;

    // ---------------- PIPE REGS ----------------
    pipe_regs u_pipe_regs (
        .clk(clk),
        .rst_n(rst_n),
        .if_id_stall(if_id_stall),
        .if_id_flush(if_id_flush),
        .id_ex_flush(ctrl_id_ex_flush),

        .if_id_in_valid(1'b1),
        .if_id_in_pc(pc_q),
        .if_id_in_pc4(pc_plus4_if),
        .if_id_in_inst(inst_if),
        .if_id_out_valid(if_id_valid),
        .if_id_out_pc(if_id_pc),
        .if_id_out_pc4(if_id_pc4),
        .if_id_out_inst(if_id_inst),

        .id_ex_in_valid(id_ex_in_valid),
        .id_ex_in_pc(if_id_pc),
        .id_ex_in_pc4(if_id_pc4),
        .id_ex_in_rs1_data(rs1_data_id),
        .id_ex_in_rs2_data(rs2_data_id),
        .id_ex_in_imm(imm_id),
        .id_ex_in_rs1_addr(rs1_addr_id),
        .id_ex_in_rs2_addr(rs2_addr_id),
        .id_ex_in_rd_addr(rd_addr_id),
        .id_ex_in_funct3(funct3_id),
        .id_ex_in_reg_write(reg_write_id),
        .id_ex_in_alu_src_imm(alu_src_imm_id),
        .id_ex_in_alu_src_pc(alu_src_pc_id),
        .id_ex_in_lui_sel(lui_sel_id),
        .id_ex_in_mem_read(mem_read_id),
        .id_ex_in_mem_write(mem_write_id),
        .id_ex_in_branch(branch_id),
        .id_ex_in_jump(jump_id),
        .id_ex_in_jalr(jalr_id),
        .id_ex_in_alu_op(alu_op_id),
        .id_ex_out_valid(id_ex_valid),
        .id_ex_out_pc(id_ex_pc),
        .id_ex_out_pc4(id_ex_pc4),
        .id_ex_out_rs1_data(id_ex_rs1_data),
        .id_ex_out_rs2_data(id_ex_rs2_data),
        .id_ex_out_imm(id_ex_imm),
        .id_ex_out_rs1_addr(id_ex_rs1_addr),
        .id_ex_out_rs2_addr(id_ex_rs2_addr),
        .id_ex_out_rd_addr(id_ex_rd_addr),
        .id_ex_out_funct3(id_ex_funct3),
        .id_ex_out_reg_write(id_ex_reg_write),
        .id_ex_out_alu_src_imm(id_ex_alu_src_imm),
        .id_ex_out_alu_src_pc(id_ex_alu_src_pc),
        .id_ex_out_lui_sel(id_ex_lui_sel),
        .id_ex_out_mem_read(id_ex_mem_read),
        .id_ex_out_mem_write(id_ex_mem_write),
        .id_ex_out_branch(id_ex_branch),
        .id_ex_out_jump(id_ex_jump),
        .id_ex_out_jalr(id_ex_jalr),
        .id_ex_out_alu_op(id_ex_alu_op),

        .ex_mem_in_valid(id_ex_valid),
        .ex_mem_in_pc4(id_ex_pc4),
        .ex_mem_in_alu_result(alu_result_ex),
        .ex_mem_in_store_data(fwd_rs2_ex),
        .ex_mem_in_rd_addr(id_ex_rd_addr),
        .ex_mem_in_reg_write(id_ex_reg_write),
        .ex_mem_in_mem_read(id_ex_mem_read),
        .ex_mem_in_mem_write(id_ex_mem_write),
        .ex_mem_in_jump(id_ex_jump),
        .ex_mem_out_valid(ex_mem_valid),
        .ex_mem_out_pc4(ex_mem_pc4),
        .ex_mem_out_alu_result(ex_mem_alu_result),
        .ex_mem_out_store_data(ex_mem_store_data),
        .ex_mem_out_rd_addr(ex_mem_rd_addr),
        .ex_mem_out_reg_write(ex_mem_reg_write),
        .ex_mem_out_mem_read(ex_mem_mem_read),
        .ex_mem_out_mem_write(ex_mem_mem_write),
        .ex_mem_out_jump(ex_mem_jump),

        .mem_wb_in_valid(ex_mem_valid),
        .mem_wb_in_pc4(ex_mem_pc4),
        .mem_wb_in_alu_result(ex_mem_alu_result),
        .mem_wb_in_mem_data(mem_read_data_mem),
        .mem_wb_in_rd_addr(ex_mem_rd_addr),
        .mem_wb_in_reg_write(ex_mem_reg_write),
        .mem_wb_in_mem_read(ex_mem_mem_read),
        .mem_wb_in_jump(ex_mem_jump),
        .mem_wb_out_valid(mem_wb_valid),
        .mem_wb_out_pc4(mem_wb_pc4),
        .mem_wb_out_alu_result(mem_wb_alu_result),
        .mem_wb_out_mem_data(mem_wb_mem_data),
        .mem_wb_out_rd_addr(mem_wb_rd_addr),
        .mem_wb_out_reg_write(mem_wb_reg_write),
        .mem_wb_out_mem_read(mem_wb_mem_read),
        .mem_wb_out_jump(mem_wb_jump)
    );

    // ---------------- EX ----------------
    always_comb begin
        unique case (forward_a)
            2'b10:   fwd_rs1_ex = ex_mem_alu_result;
            2'b01:   fwd_rs1_ex = wb_data;
            default: fwd_rs1_ex = id_ex_rs1_data;
        endcase

        unique case (forward_b)
            2'b10:   fwd_rs2_ex = ex_mem_alu_result;
            2'b01:   fwd_rs2_ex = wb_data;
            default: fwd_rs2_ex = id_ex_rs2_data;
        endcase

        if (id_ex_lui_sel)
            alu_a_ex = 32'h0000_0000;
        else if (id_ex_alu_src_pc)
            alu_a_ex = id_ex_pc;
        else
            alu_a_ex = fwd_rs1_ex;

        alu_b_ex = id_ex_alu_src_imm ? id_ex_imm : fwd_rs2_ex;

        branch_taken_ex = 1'b0;
        if (id_ex_valid && id_ex_branch) begin
            unique case (id_ex_funct3)
                3'b000:  branch_taken_ex = (fwd_rs1_ex == fwd_rs2_ex);
                3'b001:  branch_taken_ex = (fwd_rs1_ex != fwd_rs2_ex);
                3'b100:  branch_taken_ex = ($signed(fwd_rs1_ex) <  $signed(fwd_rs2_ex));
                3'b101:  branch_taken_ex = ($signed(fwd_rs1_ex) >= $signed(fwd_rs2_ex));
                3'b110:  branch_taken_ex = (fwd_rs1_ex <  fwd_rs2_ex);
                3'b111:  branch_taken_ex = (fwd_rs1_ex >= fwd_rs2_ex);
                default: branch_taken_ex = 1'b0;
            endcase
        end

        pc_redirect_ex = id_ex_valid && (branch_taken_ex || id_ex_jump);

        if (id_ex_jump && id_ex_jalr)
            pc_target_ex = (fwd_rs1_ex + id_ex_imm) & ~32'h1;
        else
            pc_target_ex = id_ex_pc + id_ex_imm;
    end

    alu u_alu (
        .a(alu_a_ex),
        .b(alu_b_ex),
        .alu_op(id_ex_alu_op),
        .y(alu_raw_ex)
    );

    assign alu_result_ex = id_ex_lui_sel ? id_ex_imm : alu_raw_ex;

    // ---------------- MEM ----------------
    dmem #(
        .WORDS(DMEM_WORDS)
    ) u_dmem (
        .clk(clk),
        .rst_n(rst_n),
        .mem_read(ex_mem_valid && ex_mem_mem_read),
        .mem_write(ex_mem_valid && ex_mem_mem_write),
        .addr(ex_mem_alu_result),
        .write_data(ex_mem_store_data),
        .read_data(mem_read_data_mem)
    );

    // ---------------- DEBUG ----------------
    assign dbg_pc       = pc_q;
    assign dbg_inst     = inst_if;
    assign dbg_wb_valid = wb_we;
    assign dbg_wb_rd    = mem_wb_rd_addr;
    assign dbg_wb_data  = wb_data;
endmodule