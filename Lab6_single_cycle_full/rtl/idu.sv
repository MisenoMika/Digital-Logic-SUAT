module idu (
    input  cpu_pkg::if2id_pyld_t if2id_pyld,
    output cpu_pkg::id2ex_pyld_t id2ex_pyld
);
    import cpu_pkg::*;

    wire      [31:0] inst = if2id_pyld.inst;
    wire      [ 6:0] opcode = inst[6:0];
    wire      [ 4:0] rd = inst[11:7];
    wire      [ 2:0] funct3 = inst[14:12];
    wire      [ 4:0] rs1 = inst[19:15];
    wire      [ 4:0] rs2 = inst[24:20];
    wire      [ 6:0] funct7 = inst[31:25];

    logic     [31:0] imm;
    logic            reg_wen;
    alu_op_t         alu_op;
    alu_src_t        alu_src1;
    alu_src_t        alu_src2;
    wb_src_t         wb_src;
    mem_op_t         mem_op;
    br_op_t          br_op;
    jmp_op_t         jmp_op;

    localparam logic [6:0] OP_R      = 7'b0110011;
    localparam logic [6:0] OP_I      = 7'b0010011;
    localparam logic [6:0] OP_LOAD   = 7'b0000011;
    localparam logic [6:0] OP_STORE  = 7'b0100011;
    localparam logic [6:0] OP_BRANCH = 7'b1100011;
    localparam logic [6:0] OP_LUI    = 7'b0110111;
    localparam logic [6:0] OP_AUIPC  = 7'b0010111;
    localparam logic [6:0] OP_JAL    = 7'b1101111;
    localparam logic [6:0] OP_JALR   = 7'b1100111;

    // ---------------------------
    // gen imm
    // ---------------------------
    always_comb begin
        unique case (opcode)
            OP_I, OP_LOAD, OP_JALR:  // I-type
            imm = {{20{inst[31]}}, inst[31:20]};

            OP_STORE:  // S-type
            imm = {{20{inst[31]}}, inst[31:25], inst[11:7]};

            OP_BRANCH:  // B-type
            imm = {{19{inst[31]}}, inst[31], inst[7], inst[30:25], inst[11:8], 1'b0};

            OP_JAL:  // J-type
            imm = {{11{inst[31]}}, inst[31], inst[19:12], inst[20], inst[30:21], 1'b0};

            OP_LUI, OP_AUIPC:  // U-type
            imm = {inst[31:12], 12'b0};

            default: imm = 32'b0;
        endcase
    end

    // ---------------------------
    // gen alu_op
    // ---------------------------
    always_comb begin
        unique case (opcode)
            OP_R: begin
                unique case (funct3)
                    3'b000:  alu_op = (funct7 == 7'b0100000) ? ALU_SUB : ALU_ADD;
                    3'b001:  alu_op = ALU_SLL;
                    3'b010:  alu_op = ALU_SLT;
                    3'b011:  alu_op = ALU_SLTU;
                    3'b100:  alu_op = ALU_XOR;
                    3'b101:  alu_op = (funct7 == 7'b0100000) ? ALU_SRA : ALU_SRL;
                    3'b110:  alu_op = ALU_OR;
                    3'b111:  alu_op = ALU_AND;
                    default: alu_op = ALU_INV;
                endcase
            end
            OP_I: begin
                unique case (funct3)
                    3'b000:  alu_op = ALU_ADD;
                    3'b001:  alu_op = ALU_SLL;
                    3'b010:  alu_op = ALU_SLT;
                    3'b011:  alu_op = ALU_SLTU;
                    3'b100:  alu_op = ALU_XOR;
                    3'b101:  alu_op = (funct7 == 7'b0100000) ? ALU_SRA : ALU_SRL;
                    3'b110:  alu_op = ALU_OR;
                    3'b111:  alu_op = ALU_AND;
                    default: alu_op = ALU_INV;
                endcase
            end
            OP_LOAD, OP_STORE, OP_AUIPC, OP_JAL, OP_JALR: alu_op = ALU_ADD;

            default: alu_op = ALU_INV;
        endcase
    end

    // ---------------------------
    // gen alu_src1 / alu_src2
    // ---------------------------
    always_comb begin
        unique case (opcode)
            OP_AUIPC: alu_src1 = ALU_SRC_PC;  // pc + imm
            default:  alu_src1 = ALU_SRC_REG;  // rs1 + rs2/imm
        endcase
    end

    always_comb begin
        unique case (opcode)
            OP_R, OP_BRANCH: alu_src2 = ALU_SRC_REG;
            default:         alu_src2 = ALU_SRC_IMM;
        endcase
    end

    // ---------------------------
    // gen wb_src
    // ---------------------------
    always_comb begin
        unique case (opcode)
            OP_R, OP_I:      wb_src = WB_SRC_ALU;
            OP_LOAD:         wb_src = WB_SRC_MEM;
            OP_LUI:          wb_src = WB_SRC_LUI;
            OP_AUIPC:        wb_src = WB_SRC_AUIPC;
            OP_BRANCH:       wb_src = WB_SRC_BR;
            OP_JAL, OP_JALR: wb_src = WB_SRC_PC4;  // 链接值 pc + 4
            default:         wb_src = WB_SRC_NONE;
        endcase
    end

    // ---------------------------
    // gen mem_op
    // ---------------------------
    always_comb begin
        unique case (opcode)
            OP_LOAD:  mem_op = MEM_READ;
            OP_STORE: mem_op = MEM_WRITE;
            default:  mem_op = MEM_NONE;
        endcase
    end

    // ---------------------------
    // gen br_op
    // ---------------------------
    always_comb begin
        br_op = BR_NONE;
        if (opcode == OP_BRANCH) begin
            unique case (funct3)
                3'b000:  br_op = BR_EQ;
                3'b001:  br_op = BR_NE;
                3'b100:  br_op = BR_LT;
                3'b101:  br_op = BR_GE;
                3'b110:  br_op = BR_LTU;
                3'b111:  br_op = BR_GEU;
                default: br_op = BR_NONE;
            endcase
        end
    end

    // ---------------------------
    // gen jmp_op
    // ---------------------------
    always_comb begin
        unique case (opcode)
            OP_JAL:  jmp_op = JMP_JAL;
            OP_JALR: jmp_op = JMP_JALR;
            default: jmp_op = JMP_NONE;
        endcase
    end

    // ---------------------------
    // gen reg_wen
    // ---------------------------
    assign reg_wen = (wb_src != WB_SRC_NONE) && (wb_src != WB_SRC_BR) && (rd != 5'b0);

    always_comb begin
        id2ex_pyld.pc       = if2id_pyld.pc;
        id2ex_pyld.rs1_addr = rs1;
        id2ex_pyld.rs2_addr = rs2;
        id2ex_pyld.rd_addr  = rd;
        id2ex_pyld.funct3   = funct3;
        id2ex_pyld.imm      = imm;
        id2ex_pyld.reg_wen  = reg_wen;
        id2ex_pyld.alu_op   = alu_op;
        id2ex_pyld.alu_src1 = alu_src1;
        id2ex_pyld.alu_src2 = alu_src2;
        id2ex_pyld.wb_src   = wb_src;
        id2ex_pyld.mem_op   = mem_op;
        id2ex_pyld.br_op    = br_op;
        id2ex_pyld.jmp_op   = jmp_op;
    end

endmodule
