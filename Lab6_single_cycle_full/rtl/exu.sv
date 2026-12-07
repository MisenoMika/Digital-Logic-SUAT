module exu (
    input  cpu_pkg::id2ex_pyld_t                           id2ex_pyld,
    output logic                 [                    4:0] reg_raddr_1,
    output logic                 [                    4:0] reg_raddr_2,
    input  logic                 [cpu_pkg::DATA_WIDTH-1:0] rs1_data,
    input  logic                 [cpu_pkg::DATA_WIDTH-1:0] rs2_data,
    output cpu_pkg::ex2ls_pyld_t                           ex2ls_pyld
);
    import cpu_pkg::*;

    logic [DATA_WIDTH-1:0] src1;
    logic [DATA_WIDTH-1:0] src2;
    assign reg_raddr_1 = id2ex_pyld.rs1_addr;
    assign reg_raddr_2 = id2ex_pyld.rs2_addr;

    assign src1 = (id2ex_pyld.alu_src1 == ALU_SRC_PC) ? id2ex_pyld.pc : rs1_data;
    assign src2 = (id2ex_pyld.alu_src2 == ALU_SRC_IMM) ? id2ex_pyld.imm : rs2_data;

    logic is_sub;
    logic is_br;

    assign is_sub = (id2ex_pyld.alu_op == ALU_SUB) ||
                    (id2ex_pyld.alu_op == ALU_SLT) ||
                    (id2ex_pyld.alu_op == ALU_SLTU);
    assign is_br = (id2ex_pyld.br_op != BR_NONE);

    logic [DATA_WIDTH-1:0] add_result;
    logic [DATA_WIDTH-1:0] sub_result;
    logic [DATA_WIDTH-1:0] and_result;
    logic [DATA_WIDTH-1:0] or_result;
    logic [DATA_WIDTH-1:0] xor_result;
    logic [DATA_WIDTH-1:0] sll_result;
    logic [DATA_WIDTH-1:0] srl_result;
    logic [DATA_WIDTH-1:0] sra_result;
    logic                  br_eq;
    logic                  lt_result;
    logic                  ltu_result;

    alu u_alu (
        .src1      (src1),
        .src2      (src2),
        .is_sub    (is_sub),
        .is_br     (is_br),
        .add_result(add_result),
        .sub_result(sub_result),
        .and_result(and_result),
        .or_result (or_result),
        .xor_result(xor_result),
        .sll_result(sll_result),
        .srl_result(srl_result),
        .sra_result(sra_result),
        .br_eq     (br_eq),
        .lt_result (lt_result),
        .ltu_result(ltu_result)
    );


    logic [DATA_WIDTH-1:0] alu_result;

    always_comb begin
        unique case (id2ex_pyld.alu_op)
            ALU_ADD:  alu_result = add_result;
            ALU_SUB:  alu_result = sub_result;
            ALU_AND:  alu_result = and_result;
            ALU_OR:   alu_result = or_result;
            ALU_XOR:  alu_result = xor_result;
            ALU_SLL:  alu_result = sll_result;
            ALU_SRL:  alu_result = srl_result;
            ALU_SRA:  alu_result = sra_result;
            ALU_SLT:  alu_result = {{(DATA_WIDTH - 1) {1'b0}}, lt_result};
            ALU_SLTU: alu_result = {{(DATA_WIDTH - 1) {1'b0}}, ltu_result};
            ALU_INV:  alu_result = '0;
            default:  alu_result = '0;
        endcase
    end


    logic br_taken;

    always_comb begin
        unique case (id2ex_pyld.br_op)
            BR_EQ:   br_taken = br_eq;
            BR_NE:   br_taken = !br_eq;
            BR_LT:   br_taken = lt_result;
            BR_GE:   br_taken = !lt_result;
            BR_LTU:  br_taken = ltu_result;
            BR_GEU:  br_taken = !ltu_result;
            BR_NONE: br_taken = 1'b0;
            default: br_taken = 1'b0;
        endcase
    end

    logic [ADDR_WIDTH-1:0] dnpc;
    logic [ADDR_WIDTH-1:0] snpc;
    logic                  redirect;

    always_comb begin
        snpc = id2ex_pyld.pc + 32'd4;
        unique case (id2ex_pyld.jmp_op)
            JMP_JALR: dnpc = alu_result & 32'hffff_fffe;
            default:  dnpc = id2ex_pyld.pc + id2ex_pyld.imm;
        endcase
        redirect = br_taken || (id2ex_pyld.jmp_op != JMP_NONE);
    end


    always_comb begin
        ex2ls_pyld.mem_addr   = alu_result;
        ex2ls_pyld.store_data = rs2_data;
        ex2ls_pyld.funct3     = id2ex_pyld.funct3;
        ex2ls_pyld.mem_op     = id2ex_pyld.mem_op;

        ex2ls_pyld.dnpc       = dnpc;
        ex2ls_pyld.snpc       = snpc;
        ex2ls_pyld.reg_wen    = id2ex_pyld.reg_wen;
        ex2ls_pyld.rd_addr    = id2ex_pyld.rd_addr;
        ex2ls_pyld.redirect   = redirect;

        unique case (id2ex_pyld.wb_src)
            WB_SRC_LUI:   ex2ls_pyld.rd_data = id2ex_pyld.imm;
            WB_SRC_AUIPC: ex2ls_pyld.rd_data = alu_result;
            WB_SRC_ALU:   ex2ls_pyld.rd_data = alu_result;
            WB_SRC_MEM:   ex2ls_pyld.rd_data = '0;
            WB_SRC_BR:    ex2ls_pyld.rd_data = '0;
            WB_SRC_PC4:   ex2ls_pyld.rd_data = snpc;
            WB_SRC_NONE:  ex2ls_pyld.rd_data = '0;
            default:      ex2ls_pyld.rd_data = '0;
        endcase
    end

endmodule
