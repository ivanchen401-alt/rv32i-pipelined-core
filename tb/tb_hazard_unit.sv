`timescale 1ns/1ps

module tb_hazard_unit;
    logic       id_ex_valid;
    logic       id_ex_mem_read;
    logic [4:0] id_ex_rs1;
    logic [4:0] id_ex_rs2;
    logic [4:0] id_ex_rd;

    logic [4:0] if_id_rs1;
    logic [4:0] if_id_rs2;

    logic       ex_mem_valid;
    logic       ex_mem_reg_write;
    logic [4:0] ex_mem_rd;

    logic       mem_wb_valid;
    logic       mem_wb_reg_write;
    logic [4:0] mem_wb_rd;

    logic [1:0] forward_a;
    logic [1:0] forward_b;
    logic       pc_en;
    logic       if_id_stall;
    logic       id_ex_flush;

    hazard_unit dut (.*);

    initial begin
        // Default: no hazards
        id_ex_valid = 1'b1; id_ex_mem_read = 1'b0;
        id_ex_rs1 = 5'd1; id_ex_rs2 = 5'd2; id_ex_rd = 5'd3;
        if_id_rs1 = 5'd4; if_id_rs2 = 5'd5;
        ex_mem_valid = 1'b0; ex_mem_reg_write = 1'b0; ex_mem_rd = 5'd0;
        mem_wb_valid = 1'b0; mem_wb_reg_write = 1'b0; mem_wb_rd = 5'd0;
        #1;
        if (forward_a !== 2'b00 || forward_b !== 2'b00 || !pc_en || if_id_stall || id_ex_flush) begin
            $display("FAIL default state");
            $fatal(1);
        end

        // EX-to-EX forward on rs1 (x1)
        ex_mem_valid = 1'b1; ex_mem_reg_write = 1'b1; ex_mem_rd = 5'd1;
        #1;
        if (forward_a !== 2'b10) begin
            $display("FAIL EX forward A: got %b", forward_a);
            $fatal(1);
        end

        // MEM-to-EX forward on rs2 (x2)
        mem_wb_valid = 1'b1; mem_wb_reg_write = 1'b1; mem_wb_rd = 5'd2;
        #1;
        if (forward_b !== 2'b01) begin
            $display("FAIL MEM forward B: got %b", forward_b);
            $fatal(1);
        end

        // Load-use stall: LW in ID/EX writes x6, IF/ID reads x6
        ex_mem_valid = 1'b0; mem_wb_valid = 1'b0;
        id_ex_mem_read = 1'b1; id_ex_rd = 5'd6;
        if_id_rs1 = 5'd6;
        #1;
        if (pc_en !== 1'b0 || if_id_stall !== 1'b1 || id_ex_flush !== 1'b1) begin
            $display("FAIL load-use stall: pc_en=%b stall=%b flush=%b", pc_en, if_id_stall, id_ex_flush);
            $fatal(1);
        end

        $display("PASS: tb_hazard_unit");
        $finish;
    end
endmodule