module hazard_unit (
    input  logic       id_ex_valid,
    input  logic       id_ex_mem_read,
    input  logic [4:0] id_ex_rs1,
    input  logic [4:0] id_ex_rs2,
    input  logic [4:0] id_ex_rd,

    input  logic [4:0] if_id_rs1,
    input  logic [4:0] if_id_rs2,

    input  logic       ex_mem_valid,
    input  logic       ex_mem_reg_write,
    input  logic [4:0] ex_mem_rd,

    input  logic       mem_wb_valid,
    input  logic       mem_wb_reg_write,
    input  logic [4:0] mem_wb_rd,

    output logic [1:0] forward_a,
    output logic [1:0] forward_b,
    output logic       pc_en,
    output logic       if_id_stall,
    output logic       id_ex_flush
);
    logic ex_fwd_a, ex_fwd_b;
    logic mem_fwd_a, mem_fwd_b;
    logic load_use_hazard;

    always_comb begin
        ex_fwd_a = ex_mem_valid && ex_mem_reg_write && (ex_mem_rd != 5'd0) && (ex_mem_rd == id_ex_rs1);
        ex_fwd_b = ex_mem_valid && ex_mem_reg_write && (ex_mem_rd != 5'd0) && (ex_mem_rd == id_ex_rs2);

        mem_fwd_a = mem_wb_valid && mem_wb_reg_write && (mem_wb_rd != 5'd0) && (mem_wb_rd == id_ex_rs1) && !ex_fwd_a;
        mem_fwd_b = mem_wb_valid && mem_wb_reg_write && (mem_wb_rd != 5'd0) && (mem_wb_rd == id_ex_rs2) && !ex_fwd_b;

        if (ex_fwd_a)
            forward_a = 2'b10;
        else if (mem_fwd_a)
            forward_a = 2'b01;
        else
            forward_a = 2'b00;

        if (ex_fwd_b)
            forward_b = 2'b10;
        else if (mem_fwd_b)
            forward_b = 2'b01;
        else
            forward_b = 2'b00;

        load_use_hazard = id_ex_valid && id_ex_mem_read && (id_ex_rd != 5'd0) &&
                          ((if_id_rs1 == id_ex_rd) || (if_id_rs2 == id_ex_rd));

        pc_en       = ~load_use_hazard;
        if_id_stall = load_use_hazard;
        id_ex_flush = load_use_hazard;
    end
endmodule