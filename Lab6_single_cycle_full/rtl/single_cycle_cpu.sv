module single_cycle_cpu (
    input wire        clk,
    input wire        reset,
    input wire [31:0] start_pc
);
    import cpu_pkg::*;

    // these are for simulation only
    logic        [    ADDR_WIDTH-1:0] pc;
    logic        [    DATA_WIDTH-1:0] inst;
    logic        [    DATA_WIDTH-1:0] imm;

    if2id_pyld_t                      if2id_pyld;
    id2ex_pyld_t                      id2ex_pyld;
    ex2ls_pyld_t                      ex2ls_pyld;
    ls2wb_pyld_t                      ls2wb_pyld;

    logic        [REG_ADDR_WIDTH-1:0] reg_raddr_1;
    logic        [REG_ADDR_WIDTH-1:0] reg_raddr_2;
    logic        [    DATA_WIDTH-1:0] read_data_1;
    logic        [    DATA_WIDTH-1:0] read_data_2;

    logic        [REG_ADDR_WIDTH-1:0] waddr;
    logic        [    DATA_WIDTH-1:0] wdata;
    logic                             wen;


    logic        [    ADDR_WIDTH-1:0] dnpc;

    logic        [    ADDR_WIDTH-1:0] mem_addr;
    logic        [    DATA_WIDTH-1:0] mem_wdata;
    logic        [    DATA_WIDTH-1:0] mem_rdata;
    logic        [                3:0] mem_wmask;

    ifu u_ifu (
        .clk     (clk),
        .rst     (reset),
        .reset_pc(start_pc),
        .dnpc    (dnpc),
        .pc      (pc)
    );

    imem u_imem (
        .clk (clk),
        .addr(pc),
        .inst(inst)
    );

    assign if2id_pyld.pc   = pc;
    assign if2id_pyld.inst = inst;

    idu u_idu (
        .if2id_pyld(if2id_pyld),
        .id2ex_pyld(id2ex_pyld)
    );

    assign imm = id2ex_pyld.imm;

    regfile u_regfile (
        .clk       (clk),
        .rst       (reset),
        .write_addr(waddr),
        .write_data(wdata),
        .wen       (wen),
        .read_addr1(reg_raddr_1),
        .read_data1(read_data_1),
        .read_en1  (1'b1),
        .read_addr2(reg_raddr_2),
        .read_data2(read_data_2),
        .read_en2  (1'b1)
    );

    exu u_exu (
        .id2ex_pyld (id2ex_pyld),
        .reg_raddr_1(reg_raddr_1),
        .reg_raddr_2(reg_raddr_2),
        .rs1_data   (read_data_1),
        .rs2_data   (read_data_2),
        .ex2ls_pyld (ex2ls_pyld)
    );

    lsu u_lsu (
        .ex2ls_pyld(ex2ls_pyld),
        .mem_addr  (mem_addr),
        .mem_wdata (mem_wdata),
        .mem_wmask (mem_wmask),
        .mem_rdata (mem_rdata),
        .ls2wb_pyld(ls2wb_pyld)
    );

    dmem u_dmem (
        .clk       (clk),
        .addr      (mem_addr),
        .wdata     (mem_wdata),
        .write_mask(mem_wmask),
        .rdata     (mem_rdata)
    );

    wbu u_wbu (
        .ls2wb_pyld(ls2wb_pyld),
        .dnpc      (dnpc),
        .waddr     (waddr),
        .wdata     (wdata),
        .wen       (wen)
    );

endmodule
