`timescale 1ns/1ps

module tb_hazards;
    logic        clk;
    logic        rst_n;
    logic [31:0] dbg_pc;
    logic [31:0] dbg_inst;
    logic        dbg_wb_valid;
    logic [4:0]  dbg_wb_rd;
    logic [31:0] dbg_wb_data;

    logic saw_x2_7;
    logic saw_x3_12;
    logic saw_x5_100;
    logic saw_x6_125;
    logic wrote_x0;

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
            if (dbg_wb_rd == 5'd0) wrote_x0 = 1'b1;
            if (dbg_wb_rd == 5'd2 && dbg_wb_data == 32'd7)   saw_x2_7   = 1'b1;
            if (dbg_wb_rd == 5'd3 && dbg_wb_data == 32'd12)  saw_x3_12  = 1'b1;
            if (dbg_wb_rd == 5'd5 && dbg_wb_data == 32'd100) saw_x5_100 = 1'b1;
            if (dbg_wb_rd == 5'd6 && dbg_wb_data == 32'd125) saw_x6_125 = 1'b1;
        end
    end

    initial begin
        rst_n      = 1'b0;
        saw_x2_7   = 1'b0;
        saw_x3_12  = 1'b0;
        saw_x5_100 = 1'b0;
        saw_x6_125 = 1'b0;
        wrote_x0   = 1'b0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        repeat (22) @(posedge clk);

        if (wrote_x0 || !saw_x2_7 || !saw_x3_12 || !saw_x5_100 || !saw_x6_125) begin
            $display("FAIL: wrote_x0=%b x2_7=%b x3_12=%b x5_100=%b x6_125=%b",
                     wrote_x0, saw_x2_7, saw_x3_12, saw_x5_100, saw_x6_125);
            $fatal(1);
        end

        $display("PASS: tb_hazards");
        $finish;
    end
endmodule