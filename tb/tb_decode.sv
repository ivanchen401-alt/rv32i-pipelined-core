`timescale 1ns/1ps

module tb_decode;
    logic [31:0] inst;
    logic [31:0] imm;
    logic        reg_write;
    logic        alu_src_imm;
    logic        alu_src_pc;
    logic        lui_sel;
    logic [3:0]  alu_op;

    imm_gen u_imm (
        .inst(inst),
        .imm(imm)
    );

    control_unit u_ctrl (
        .opcode(inst[6:0]),
        .funct3(inst[14:12]),
        .funct7(inst[31:25]),
        .reg_write(reg_write),
        .alu_src_imm(alu_src_imm),
        .alu_src_pc(alu_src_pc),
        .lui_sel(lui_sel),
        .alu_op(alu_op)
    );

    initial begin
        inst = 32'hFFF0_0093;
        #1;
        if (imm !== 32'hFFFF_FFFF || !reg_write || !alu_src_imm || alu_op !== 4'd0) begin
            $display("FAIL ADDI -1: imm=%h reg_write=%b alu_op=%d", imm, reg_write, alu_op);
            $fatal(1);
        end

        inst = 32'h4011_8233;
        #1;
        if (!reg_write || alu_src_imm || alu_op !== 4'd1) begin
            $display("FAIL SUB: reg_write=%b alu_src_imm=%b alu_op=%d", reg_write, alu_src_imm, alu_op);
            $fatal(1);
        end

        inst = 32'h1234_52B7;
        #1;
        if (imm !== 32'h1234_5000 || !reg_write || !lui_sel) begin
            $display("FAIL LUI: imm=%h reg_write=%b lui_sel=%b", imm, reg_write, lui_sel);
            $fatal(1);
        end

        $display("PASS: tb_decode");
        $finish;
    end
endmodule