module imem #(
    parameter int WORDS = 256
) (
    input  logic [31:0] addr,
    output logic [31:0] inst
);
    logic [31:0] mem [0:WORDS-1];
    string hex_file;

    initial begin
        for (int i = 0; i < WORDS; i++) begin
            mem[i] = 32'h0000_0013; // NOP (ADDI x0, x0, 0)
        end
        if ($value$plusargs("HEX_FILE=%s", hex_file)) begin
            $readmemh(hex_file, mem);
        end
    end

    assign inst = mem[addr[$clog2(WORDS)+1:2]];
endmodule