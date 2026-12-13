module dmem #(
    parameter int WORDS = 256
) (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        mem_read,
    input  logic        mem_write,
    input  logic [31:0] addr,
    input  logic [31:0] write_data,
    output logic [31:0] read_data
);
    logic [31:0] mem [0:WORDS-1];
    logic [$clog2(WORDS)-1:0] word_idx;

    assign word_idx = addr[$clog2(WORDS)+1:2];

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (int i = 0; i < WORDS; i++) begin
                mem[i] <= 32'h0000_0000;
            end
        end else if (mem_write) begin
            mem[word_idx] <= write_data;
        end
    end

    always_comb begin
        if (mem_read)
            read_data = mem[word_idx];
        else
            read_data = 32'h0000_0000;
    end
endmodule