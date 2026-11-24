module dmem (
    input  wire        clk,
    /* verilator lint_off UNUSEDSIGNAL */
    input  wire [31:0] addr,
    /* verilator lint_on UNUSEDSIGNAL */
    input  wire [31:0] wdata,
    input  wire        write_en,
    output wire [31:0] rdata
);

    sram #(
        .AW(14)
    ) u_sram (
        .CLK  (clk),
        .ADDR (addr[15:2]),
        .WDATA(wdata),
        // we have sw only
        .WREN ({4{write_en}}),
        .RDATA(rdata)
    );

endmodule
