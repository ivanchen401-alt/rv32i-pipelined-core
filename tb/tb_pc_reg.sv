`timescale 1ns/1ps

module tb_pc_reg;
    logic        clk;
    logic        rst_n;
    logic        pc_en;
    logic [31:0] next_pc;
    logic [31:0] pc;

    pc_reg dut (
        .clk(clk),
        .rst_n(rst_n),
        .pc_en(pc_en),
        .next_pc(next_pc),
        .pc(pc)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst_n   = 1'b0;
        pc_en   = 1'b0;
        next_pc = 32'h0000_0000;

        @(posedge clk);
        @(negedge clk);
        if (pc !== 32'h0000_0000) begin
            $display("FAIL: Reset failed: pc=%h", pc);
            $fatal(1);
        end

        rst_n   = 1'b1;
        pc_en   = 1'b1;
        next_pc = 32'h0000_0004;
        @(posedge clk);
        #1;
        if (pc !== 32'h0000_0004) begin
            $display("FAIL: Step +4 failed: pc=%h", pc);
            $fatal(1);
        end

        pc_en   = 1'b0;
        next_pc = 32'h0000_0008;
        @(posedge clk);
        #1;
        if (pc !== 32'h0000_0004) begin
            $display("FAIL: Hold failed: pc=%h", pc);
            $fatal(1);
        end

        pc_en   = 1'b1;
        next_pc = 32'h0000_0100;
        @(posedge clk);
        #1;
        if (pc !== 32'h0000_0100) begin
            $display("FAIL: Jump failed: pc=%h", pc);
            $fatal(1);
        end

        $display("PASS: tb_pc_reg");
        $finish;
    end
endmodule