module alu (
    input [cpu_pkg::DATA_WIDTH-1:0] src1,
    input [cpu_pkg::DATA_WIDTH-1:0] src2,

    input is_sub,
    input is_br,
    output logic [cpu_pkg::DATA_WIDTH-1:0] add_result,
    output logic [cpu_pkg::DATA_WIDTH-1:0] sub_result,
    output logic [cpu_pkg::DATA_WIDTH-1:0] and_result,
    output logic [cpu_pkg::DATA_WIDTH-1:0] or_result,
    output logic [cpu_pkg::DATA_WIDTH-1:0] xor_result,
    output logic [cpu_pkg::DATA_WIDTH-1:0] sll_result,
    output logic [cpu_pkg::DATA_WIDTH-1:0] srl_result,
    output logic [cpu_pkg::DATA_WIDTH-1:0] sra_result,
    output logic br_eq,
    output logic lt_result,
    output logic ltu_result
);
    import cpu_pkg::*;

    logic                  sub_en;
    logic [DATA_WIDTH-1:0] add_rhs;
    logic [DATA_WIDTH : 0] add_ext;
    logic                  carry_out;
    logic                  sub_overflow;

    assign sub_en = is_sub | is_br;
    assign add_rhs = sub_en ? ~src2 : src2;
    assign add_ext = {1'b0, src1} + {1'b0, add_rhs} + {{DATA_WIDTH{1'b0}}, sub_en};
    assign add_result = add_ext[DATA_WIDTH-1:0];
    assign sub_result = add_result;
    assign carry_out = add_ext[DATA_WIDTH];
    assign sub_overflow = (src1[DATA_WIDTH-1] ^ src2[DATA_WIDTH-1]) ^ carry_out;

    assign and_result = src1 & src2;
    assign or_result = src1 | src2;
    assign xor_result = src1 ^ src2;
    assign sll_result = src1 << src2[4:0];
    assign srl_result = src1 >> src2[4:0];
    assign sra_result = $signed(src1) >>> src2[4:0];

    assign br_eq = add_result == 0;
    assign lt_result = ~sub_overflow;
    assign ltu_result = ~carry_out;
endmodule
