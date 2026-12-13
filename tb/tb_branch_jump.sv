`timescale 1ns/1ps

module tb_branch_jump;
    logic        clk;
    logic        rst_n;
    logic [31:0] dbg_pc;
    logic [31:0] dbg_inst;
    logic        dbg_wb_valid;
    logic [4:0]  dbg_wb_rd;
    logic [31:0] dbg_wb_data;

    logic saw_x5_24;
    logic saw_x7_42;
    logic saw_x8_36;
    logic saw_x10_55;
    logic bad_wb;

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
            if (dbg_wb_rd == 5'd5  && dbg_wb_data == 32'd24) saw_x5_24  = 1'b1;
            if (dbg_wb_rd == 5'd7  && dbg_wb_data == 32'd42) saw_x7_42  = 1'b1;
            if (dbg_wb_rd == 5'd8  && dbg_wb_data == 32'd36) saw_x8_36  = 1'b1;
            if (dbg_wb_rd == 5'd10 && dbg_wb_data == 32'd55) saw_x10_55 = 1'b1;
            // Skipped instructions would write x3=99, x4=88, x6=77, or x11=66
            if ((dbg_wb_rd == 5'd3  && dbg_wb_data == 32'd99) ||
                (dbg_wb_rd == 5'd4  && dbg_wb_data == 32'd88) ||
                (dbg_wb_rd == 5'd6  && dbg_wb_data == 32'd77) ||
                (dbg_wb_rd == 5'd11 && dbg_wb_data == 32'd66)) begin
                bad_wb = 1'b1;
            end
        end
    end

    initial begin
        rst_n      = 1'b0;
        saw_x5_24  = 1'b0;
        saw_x7_42  = 1'b0;
        saw_x8_36  = 1'b0;
        saw_x10_55 = 1'b0;
        bad_wb     = 1'b0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        repeat (24) @(posedge clk);

        if (bad_wb || !saw_x5_24 || !saw_x7_42 || !saw_x8_36 || !saw_x10_55) begin
            $display("FAIL: bad_wb=%b x5_24=%b x7_42=%b x8_36=%b x10_55=%b",
                     bad_wb, saw_x5_24, saw_x7_42, saw_x8_36, saw_x10_55);
            $fatal(1);
        end

        $display("PASS: tb_branch_jump");
        $finish;
    end
endmodule