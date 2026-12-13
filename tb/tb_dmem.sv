`timescale 1ns/1ps

module tb_dmem;
    logic        clk;
    logic        rst_n;
    logic        mem_read;
    logic        mem_write;
    logic [31:0] addr;
    logic [31:0] write_data;
    logic [31:0] read_data;

    dmem #(.WORDS(64)) dut (
        .clk(clk),
        .rst_n(rst_n),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .addr(addr),
        .write_data(write_data),
        .read_data(read_data)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst_n      = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        addr       = 32'h0;
        write_data = 32'h0;

        @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        // Write 32'hCAFE_BABE to byte address 0x0000_0008 (word index 2)
        mem_write  = 1'b1;
        addr       = 32'h0000_0008;
        write_data = 32'hCAFE_BABE;
        @(posedge clk);
        #1;
        mem_write = 1'b0;

        // Read back from address 0x0000_0008
        mem_read = 1'b1;
        addr     = 32'h0000_0008;
        #1;
        if (read_data !== 32'hCAFE_BABE) begin
            $display("FAIL dmem read: got %h", read_data);
            $fatal(1);
        end

        // When mem_read is 0, output is 0
        mem_read = 1'b0;
        #1;
        if (read_data !== 32'h0000_0000) begin
            $display("FAIL dmem read disable: got %h", read_data);
            $fatal(1);
        end

        $display("PASS: tb_dmem");
        $finish;
    end
endmodule