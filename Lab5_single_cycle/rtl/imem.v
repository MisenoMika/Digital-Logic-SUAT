module imem (
    input  wire        clk,
    /* verilator lint_off UNUSEDSIGNAL */
    input  wire [31:0] addr,
    /* verilator lint_on UNUSEDSIGNAL */
    output wire [31:0] inst
);

    sram #(
        .AW(14)
    ) u_sram (
        .CLK  (clk),
        .ADDR (addr[15:2]),
        .WDATA(32'b0),
        .WREN (4'b0000),
        .RDATA(inst)
    );

endmodule
