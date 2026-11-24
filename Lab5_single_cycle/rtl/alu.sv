module alu (
    input [cpu_pkg::DATA_WIDTH-1:0] src1,
    input [cpu_pkg::DATA_WIDTH-1:0] src2,

    input is_sub,
    input is_br,
    output logic [cpu_pkg::DATA_WIDTH-1:0] add_result,
    output logic [cpu_pkg::DATA_WIDTH-1:0] sub_result,
    output logic [cpu_pkg::DATA_WIDTH-1:0] and_result,
    output logic [cpu_pkg::DATA_WIDTH-1:0] or_result,
    output logic br_eq
);

    logic                           sub_en;
    logic [cpu_pkg::DATA_WIDTH-1:0] sub_en_ext;

    assign sub_en     = is_sub | is_br;
    assign sub_en_ext = {{(cpu_pkg::DATA_WIDTH - 1) {1'b0}}, sub_en};
    assign add_result = src1 + (sub_en ? ~src2 : src2) + sub_en_ext;
    assign sub_result = add_result;
    assign and_result = src1 & src2;
    assign or_result  = src1 | src2;
    assign br_eq      = add_result == 0;
endmodule
