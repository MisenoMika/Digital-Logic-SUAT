
module regfile (
    input logic clk,
    input logic rst,

    input logic [cpu_pkg::REG_ADDR_WIDTH-1:0] write_addr,
    input logic [    cpu_pkg::ADDR_WIDTH-1:0] write_data,
    input logic                               wen,

    input  logic [cpu_pkg::REG_ADDR_WIDTH-1:0] read_addr1,
    output logic [    cpu_pkg::ADDR_WIDTH-1:0] read_data1,
    input  logic                               read_en1,

    input  logic [cpu_pkg::REG_ADDR_WIDTH-1:0] read_addr2,
    output logic [    cpu_pkg::ADDR_WIDTH-1:0] read_data2,
    input  logic                               read_en2
);

    logic [cpu_pkg::ADDR_WIDTH-1:0] regs[cpu_pkg::REG_NUM];

    // Register write
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            for (int unsigned i = 0; i < cpu_pkg::REG_NUM; i++) begin
                regs[i] <= '0;
            end
        end else if (wen && write_addr != '0) begin
            regs[write_addr] <= write_data;
        end
    end

    // Asynchronous read
    always_comb begin
        read_data1 = (read_en1 && read_addr1 != '0) ? regs[read_addr1] : '0;

        read_data2 = (read_en2 && read_addr2 != '0) ? regs[read_addr2] : '0;
    end

endmodule

