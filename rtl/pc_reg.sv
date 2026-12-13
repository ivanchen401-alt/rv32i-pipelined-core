module pc_reg (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        pc_en,
    input  logic [31:0] next_pc,
    output logic [31:0] pc
);
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            pc <= 32'h0000_0000;
        else if (pc_en)
            pc <= next_pc;
    end
endmodule
