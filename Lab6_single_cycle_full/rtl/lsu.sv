module lsu (
    input cpu_pkg::ex2ls_pyld_t ex2ls_pyld,

    output logic [cpu_pkg::ADDR_WIDTH-1:0] mem_addr,
    output logic [cpu_pkg::DATA_WIDTH-1:0] mem_wdata,
    output logic [                    3:0] mem_wmask,
    input  logic [cpu_pkg::DATA_WIDTH-1:0] mem_rdata,

    output cpu_pkg::ls2wb_pyld_t ls2wb_pyld
);
    import cpu_pkg::*;

    logic [1:0] byte_off;
    assign byte_off = ex2ls_pyld.mem_addr[1:0];

    assign mem_addr = ex2ls_pyld.mem_addr;

    always_comb begin
        mem_wdata = ex2ls_pyld.store_data;
        mem_wmask = 4'b0000;
        if (ex2ls_pyld.mem_op == MEM_WRITE) begin
            unique case (ex2ls_pyld.funct3)
                3'b000: begin  // sb
                    mem_wdata = {4{ex2ls_pyld.store_data[7:0]}};
                    mem_wmask = 4'b0001 << byte_off;
                end
                3'b001: begin  // sh
                    mem_wdata = {2{ex2ls_pyld.store_data[15:0]}};
                    mem_wmask = byte_off[1] ? 4'b1100 : 4'b0011;
                end
                3'b010: begin  // sw
                    mem_wdata = ex2ls_pyld.store_data;
                    mem_wmask = 4'b1111;
                end
                default: begin
                    mem_wdata = ex2ls_pyld.store_data;
                    mem_wmask = 4'b0000;
                end
            endcase
        end
    end

    logic [DATA_WIDTH-1:0] rd_data;
    /* verilator lint_off UNUSEDSIGNAL */
    logic [DATA_WIDTH-1:0] shifted_rdata;
    /* verilator lint_on UNUSEDSIGNAL */
    logic [DATA_WIDTH-1:0] load_data;

    // 读出整字后按地址低两位把目标字节/半字移到最低位。
    assign shifted_rdata = mem_rdata >> {byte_off, 3'b000};

    always_comb begin
        unique case (ex2ls_pyld.funct3)
            3'b000:  load_data = {{24{shifted_rdata[7]}}, shifted_rdata[7:0]};  // lb
            3'b001:  load_data = {{16{shifted_rdata[15]}}, shifted_rdata[15:0]};  // lh
            3'b010:  load_data = mem_rdata;  // lw
            3'b100:  load_data = {24'b0, shifted_rdata[7:0]};  // lbu
            3'b101:  load_data = {16'b0, shifted_rdata[15:0]};  // lhu
            default: load_data = mem_rdata;
        endcase
    end

    assign rd_data = (ex2ls_pyld.mem_op == MEM_READ) ? load_data : ex2ls_pyld.rd_data;

    always_comb begin
        ls2wb_pyld.dnpc     = ex2ls_pyld.dnpc;
        ls2wb_pyld.snpc     = ex2ls_pyld.snpc;
        ls2wb_pyld.rd_addr  = ex2ls_pyld.rd_addr;
        ls2wb_pyld.rd_data  = rd_data;
        ls2wb_pyld.reg_wen  = ex2ls_pyld.reg_wen;
        ls2wb_pyld.redirect = ex2ls_pyld.redirect;
    end

endmodule
