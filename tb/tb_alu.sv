`timescale 1ns/1ps

module tb_alu;
    logic [31:0] a;
    logic [31:0] b;
    logic [3:0]  alu_op;
    logic [31:0] y;

    alu dut (
        .a(a),
        .b(b),
        .alu_op(alu_op),
        .y(y)
    );

    initial begin
        a = 32'd5;
        b = 32'd10;
        alu_op = 4'd0; // ADD
        #1;
        if (y !== 32'd15) begin
            $display("FAIL ADD: got %d", y);
            $fatal(1);
        end

        a = 32'd15;
        b = 32'd5;
        alu_op = 4'd1; // SUB
        #1;
        if (y !== 32'd10) begin
            $display("FAIL SUB: got %d", y);
            $fatal(1);
        end

        a = -32'sd4;
        b = 32'sd2;
        alu_op = 4'd7; // SRA (-4 >>> 2 = -1 = 32'hFFFF_FFFF)
        #1;
        if (y !== 32'hFFFF_FFFF) begin
            $display("FAIL SRA: got %h", y);
            $fatal(1);
        end

        $display("PASS: tb_alu");
        $finish;
    end
endmodule