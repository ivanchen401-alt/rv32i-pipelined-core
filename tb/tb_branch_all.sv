`timescale 1ns/1ps

module tb_branch_all;
    logic        clk;
    logic        rst_n;
    logic [31:0] dbg_pc;
    logic [31:0] dbg_inst;
    logic        dbg_wb_valid;
    logic [4:0]  dbg_wb_rd;
    logic [31:0] dbg_wb_data;

    logic saw_x3, saw_x4, saw_x5, saw_x6, saw_x7, bad_wb;

    rv32i_core #(.IMEM_WORDS(64), .DMEM_WORDS(64)) dut (
        .clk(clk), .rst_n(rst_n), .dbg_pc(dbg_pc), .dbg_inst(dbg_inst),
        .dbg_wb_valid(dbg_wb_valid), .dbg_wb_rd(dbg_wb_rd), .dbg_wb_data(dbg_wb_data)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    always @(posedge clk) begin
        if (rst_n && dbg_wb_valid) begin
            if (dbg_wb_rd == 5'd3 && dbg_wb_data == 32'd1) saw_x3 = 1'b1;
            if (dbg_wb_rd == 5'd4 && dbg_wb_data == 32'd2) saw_x4 = 1'b1;
            if (dbg_wb_rd == 5'd5 && dbg_wb_data == 32'd3) saw_x5 = 1'b1;
            if (dbg_wb_rd == 5'd6 && dbg_wb_data == 32'd4) saw_x6 = 1'b1;
            if (dbg_wb_rd == 5'd7 && dbg_wb_data == 32'd5) saw_x7 = 1'b1;
            if (dbg_wb_data == 32'd99) bad_wb = 1'b1;
        end
    end

    initial begin
        rst_n = 1'b0; saw_x3 = 1'b0; saw_x4 = 1'b0;
        saw_x5 = 1'b0; saw_x6 = 1'b0; saw_x7 = 1'b0; bad_wb = 1'b0;
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;
        repeat (40) @(posedge clk);
        if (bad_wb || !saw_x3 || !saw_x4 || !saw_x5 || !saw_x6 || !saw_x7) $fatal(1);
        $display("PASS: tb_branch_all");
        $finish;
    end
endmodule
