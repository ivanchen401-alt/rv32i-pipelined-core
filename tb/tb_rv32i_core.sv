`timescale 1ns/1ps

module tb_rv32i_core;
    logic        clk;
    logic        rst_n;
    logic [31:0] dbg_pc;
    logic [31:0] dbg_inst;
    logic        dbg_wb_valid;
    logic [4:0]  dbg_wb_rd;
    logic [31:0] dbg_wb_data;

    logic saw_x1_5;
    logic saw_x2_10;
    logic saw_x3_15;
    logic saw_x4_10;

    rv32i_core #(
        .IMEM_WORDS(64),
        .DMEM_WORDS(64)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .dbg_pc(dbg_pc),
        .dbg_inst(dbg_inst),
        .dbg_wb_valid(dbg_wb_valid),
        .dbg_wb_rd(dbg_wb_rd),
        .dbg_wb_data(dbg_wb_data)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    always @(posedge clk) begin
        if (rst_n && dbg_wb_valid) begin
            $display("WB: x%0d <= 0x%08h (%0d)", dbg_wb_rd, dbg_wb_data, $signed(dbg_wb_data));
            if (dbg_wb_rd == 5'd1 && dbg_wb_data == 32'd5)  saw_x1_5  = 1'b1;
            if (dbg_wb_rd == 5'd2 && dbg_wb_data == 32'd10) saw_x2_10 = 1'b1;
            if (dbg_wb_rd == 5'd3 && dbg_wb_data == 32'd15) saw_x3_15 = 1'b1;
            if (dbg_wb_rd == 5'd4 && dbg_wb_data == 32'd10) saw_x4_10 = 1'b1;
        end
    end

    initial begin
        rst_n       = 1'b0;
        saw_x1_5    = 1'b0;
        saw_x2_10   = 1'b0;
        saw_x3_15   = 1'b0;
        saw_x4_10   = 1'b0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        repeat (16) @(posedge clk);

        if (!saw_x1_5 || !saw_x2_10 || !saw_x3_15 || !saw_x4_10) begin
            $display("FAIL: expected writebacks not seen (x1_5=%b x2_10=%b x3_15=%b x4_10=%b)",
                     saw_x1_5, saw_x2_10, saw_x3_15, saw_x4_10);
            $fatal(1);
        end

        $display("PASS: tb_rv32i_core");
        $finish;
    end
endmodule