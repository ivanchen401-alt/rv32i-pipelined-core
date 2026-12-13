`timescale 1ns/1ps

module tb_reg_file;
    logic        clk;
    logic        rst_n;
    logic        we;
    logic [4:0]  rs1_addr;
    logic [4:0]  rs2_addr;
    logic [4:0]  rd_addr;
    logic [31:0] rd_data;
    logic [31:0] rs1_data;
    logic [31:0] rs2_data;

    reg_file dut (
        .clk(clk),
        .rst_n(rst_n),
        .we(we),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(rd_addr),
        .rd_data(rd_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst_n = 1'b0;
        we = 1'b0;
        rs1_addr = 5'd0;
        rs2_addr = 5'd0;
        rd_addr = 5'd0;
        rd_data = 32'h0;

        @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        // Try writing to x0 (must remain 0)
        we = 1'b1;
        rd_addr = 5'd0;
        rd_data = 32'hDEAD_BEEF;
        @(posedge clk);
        #1;
        rs1_addr = 5'd0;
        #1;
        if (rs1_data !== 32'h0) begin
            $display("FAIL: x0 changed to %h", rs1_data);
            $fatal(1);
        end

        // Write 32'h1234_5678 to x1
        rd_addr = 5'd1;
        rd_data = 32'h1234_5678;
        @(posedge clk);
        #1;
        we = 1'b0;
        rs1_addr = 5'd1;
        #1;
        if (rs1_data !== 32'h1234_5678) begin
            $display("FAIL: x1 read %h", rs1_data);
            $fatal(1);
        end

        $display("PASS: tb_reg_file");
        $finish;
    end
endmodule