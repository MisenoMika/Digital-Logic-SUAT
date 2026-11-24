module wbu (
    input  cpu_pkg::ls2wb_pyld_t                               ls2wb_pyld,
    output logic                 [    cpu_pkg::ADDR_WIDTH-1:0] dnpc,
    output logic                 [cpu_pkg::REG_ADDR_WIDTH-1:0] waddr,
    output logic                 [    cpu_pkg::DATA_WIDTH-1:0] wdata,
    output logic                                               wen
);
    assign waddr = ls2wb_pyld.rd_addr;
    assign wdata = ls2wb_pyld.rd_data;
    assign wen   = ls2wb_pyld.reg_wen;
    assign dnpc  = ls2wb_pyld.redirect ? ls2wb_pyld.dnpc : ls2wb_pyld.snpc;

endmodule
