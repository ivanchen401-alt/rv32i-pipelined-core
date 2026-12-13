`timescale 1ns/1ps

module tb_imem;
    logic [31:0] addr;
    logic [31:0] inst;

    imem #(
        .WORDS(64)
    ) dut (
        .addr(addr),
        .inst(inst)
    );

    initial begin
        addr = 32'h0000_0000; #1;
        if (inst !== 32'h0050_0093) begin
            $display("FAIL addr 0: got %h", inst);
            $fatal(1);
        end

        addr = 32'h0000_0004; #1;
        if (inst !== 32'h00a0_0113) begin
            $display("FAIL addr 4: got %h", inst);
            $fatal(1);
        end

        addr = 32'h0000_0008; #1;
        if (inst !== 32'h0020_81b3) begin
            $display("FAIL addr 8: got %h", inst);
            $fatal(1);
        end

        $display("PASS: tb_imem");
        $finish;
    end
endmodule