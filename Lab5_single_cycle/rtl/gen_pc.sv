module gen_pc (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] reset_pc,
    input  logic [31:0] dnpc,
    output logic [31:0] pc
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc <= reset_pc;
        end else begin
            pc <= dnpc;
        end
    end

endmodule
