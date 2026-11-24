module lsu (
    input cpu_pkg::ex2ls_pyld_t ex2ls_pyld,

    output logic [cpu_pkg::ADDR_WIDTH-1:0] mem_addr,
    output logic [cpu_pkg::DATA_WIDTH-1:0] mem_wdata,
    output logic                           mem_wen,
    input  logic [cpu_pkg::DATA_WIDTH-1:0] mem_rdata,

    output cpu_pkg::ls2wb_pyld_t ls2wb_pyld
);
    import cpu_pkg::*;

    assign mem_addr  = ex2ls_pyld.mem_addr;
    assign mem_wdata = ex2ls_pyld.store_data;
    assign mem_wen   = (ex2ls_pyld.mem_op == MEM_WRITE);

    logic [DATA_WIDTH-1:0] rd_data;

    assign rd_data = (ex2ls_pyld.mem_op == MEM_READ) ? mem_rdata : ex2ls_pyld.rd_data;

    always_comb begin
        ls2wb_pyld.dnpc     = ex2ls_pyld.dnpc;
        ls2wb_pyld.snpc     = ex2ls_pyld.snpc;
        ls2wb_pyld.rd_addr  = ex2ls_pyld.rd_addr;
        ls2wb_pyld.rd_data  = rd_data;
        ls2wb_pyld.reg_wen  = ex2ls_pyld.reg_wen;
        ls2wb_pyld.redirect = ex2ls_pyld.redirect;
    end

endmodule
