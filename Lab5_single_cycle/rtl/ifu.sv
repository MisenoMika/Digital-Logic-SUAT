module ifu (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] reset_pc,
    input  logic [31:0] dnpc,
    output logic [31:0] pc
);
    import cpu_pkg::*;

    gen_pc u_gen_pc (
        .clk     (clk),
        .rst     (rst),
        .reset_pc(reset_pc),
        .dnpc    (dnpc),
        .pc      (pc)
    );

endmodule
