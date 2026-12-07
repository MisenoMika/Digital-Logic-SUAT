package cpu_pkg;
    localparam int unsigned ADDR_WIDTH = 32;
    localparam int unsigned DATA_WIDTH = 32;
    localparam int unsigned REG_NUM = 32;
    localparam int unsigned REG_ADDR_WIDTH = $clog2(REG_NUM);

    typedef struct packed {
        logic [ADDR_WIDTH-1:0] pc;
        logic [31:0] inst;
    } if2id_pyld_t;

    typedef enum logic [4:0] {
        ALU_ADD,
        ALU_SUB,
        ALU_OR,
        ALU_AND,
        ALU_XOR,
        ALU_SLL,
        ALU_SRL,
        ALU_SRA,
        ALU_SLT,
        ALU_SLTU,
        ALU_INV = '1
    } alu_op_t;

    typedef enum logic [1:0] {
        ALU_SRC_PC,
        ALU_SRC_REG,
        ALU_SRC_IMM
    } alu_src_t;

    typedef enum logic [2:0] {
        WB_SRC_LUI,
        WB_SRC_AUIPC,
        WB_SRC_ALU,
        WB_SRC_MEM,
        WB_SRC_BR,
        WB_SRC_PC4,
        WB_SRC_NONE  = '1
    } wb_src_t;

    typedef enum logic [1:0] {
        MEM_READ,
        MEM_WRITE,
        MEM_NONE
    } mem_op_t;

    typedef enum logic [2:0] {
        BR_EQ,
        BR_NE,
        BR_LT,
        BR_GE,
        BR_LTU,
        BR_GEU,
        BR_NONE = '1
    } br_op_t;

    typedef enum logic [1:0] {
        JMP_NONE,
        JMP_JAL,
        JMP_JALR
    } jmp_op_t;

    typedef struct packed {
        logic [ADDR_WIDTH-1:0] pc;
        logic [4:0] rs1_addr;
        logic [4:0] rs2_addr;
        logic [4:0] rd_addr;
        logic [2:0] funct3;
        logic [31:0] imm;
        logic reg_wen;
        alu_op_t alu_op;
        alu_src_t alu_src1;
        alu_src_t alu_src2;
        wb_src_t wb_src;
        mem_op_t mem_op;
        br_op_t br_op;
        jmp_op_t jmp_op;
    } id2ex_pyld_t;

    typedef struct packed {
        // ls src
        logic [ADDR_WIDTH-1:0] mem_addr;
        logic [DATA_WIDTH-1:0] store_data;
        logic [2:0]            funct3;
        cpu_pkg::mem_op_t      mem_op;
        // wb src
        logic [ADDR_WIDTH-1:0] dnpc;
        logic [ADDR_WIDTH-1:0] snpc;
        logic                  reg_wen;
        logic [4:0]            rd_addr;
        logic [DATA_WIDTH-1:0] rd_data;

        logic redirect;
    } ex2ls_pyld_t;

    typedef struct packed {
        logic [ADDR_WIDTH-1:0] dnpc;
        logic [ADDR_WIDTH-1:0] snpc;
        logic [4:0] rd_addr;
        logic [DATA_WIDTH-1:0] rd_data;
        logic reg_wen;
        logic redirect;
    } ls2wb_pyld_t;

endpackage
