`default_nettype none
module reg_mem (
    input wire logic clk, wr_en,
    input wire logic [4:0] rs1_addr, rs2_addr, rd_addr,
    input wire logic[31:0] write_data,
    output logic [31:0] rs1_data, rs2_data
);
    logic [31:0] registers [31:1];
    initial begin
        registers = '{default: '0};
    end
    always_comb begin : read
        rs1_data = (rs1_addr == 0) ? '0 :registers[rs1_addr];
        rs2_data = (rs2_addr == 0) ? '0 :registers[rs2_addr];
    end
    always_ff @( posedge clk ) begin : write
        if(wr_en & rd_addr != 0)  registers[rd_addr] <= write_data;
    end
endmodule
