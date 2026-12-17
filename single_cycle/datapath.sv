`default_nettype none
module datapath 
    import rv_pkg::*;
(
    input wire logic clk, reset,
    input wire ctrl_t controls,
    input wire instr_t instr,
    input wire logic [31:0] read_data,
    output logic [31:0] pc,
    output logic [3:0] byte_wen,
    output logic [31:0] mem_addr,
    output logic [31:0] memwr_data,
    output flags_t flags
);
    logic [31:0] result, pcplus4, pctarget, pcmux1, pcnext;

    // pc stuff
    always_comb begin : pc_comb
        pcplus4 = pc + 32'd4;
        pcmux1 = (controls.pcsrc == PCBRH) ? pctarget:pcplus4;
        pcnext = (controls.jalr == PCJUMP) ? {aluresult[31:1], 1'b0}:pcmux1;
    end
    always_ff @( posedge clk ) begin : pc_ff
        pc <= pcnext;
        if(reset) pc <= '0;
    end

    // regfile and imm_extend
    logic [31:0] srca, rs2_data, srcb, imm, aluresult;

    reg_mem r1 (.clk, .wr_en(controls.regwrite), .rs1_addr(instr.r.rs1), .rs2_addr(instr.r.rs2),
        .rd_addr(instr.r.rd), .write_data(result), .rs1_data(srca), .rs2_data
    );
    imm_extend imm1 (.immsrc(controls.immsrc), .instr, .imm);

    // alu stuff
    alu alu1 (.a(srca), .b(srcb), .aluctrl(controls.aluctrl), .result(aluresult), .flags);
    always_comb begin : alu_src
        srcb = (controls.alusrc == IMM_DATA) ? imm:rs2_data;        
    end

    // branch stuff
    always_comb begin : branch_comb
        pctarget = pc + imm;
    end

    //lui and auipc stuff
    logic [31:0] auipc;
    always_comb begin : auipc_lui
        auipc = (instr.raw[5]) ? imm:pctarget;
    end

    // lsu and ram
    logic [31:0] load_data, write_data;

    lsu lsu1 (.funct3(instr.r.funct3), .addr_lo(aluresult[1:0]), .memwrite(controls.memwrite) ,
        .store_data(rs2_data), .read_data, .byte_wen, .write_data, .load_data
    );
    always_comb begin : ram
        mem_addr = aluresult;
        memwr_data = write_data;
    end

    // result mux
    always_comb begin : resultmux
        unique case(controls.resultsrc)
            ALU_RESULT: result = aluresult;
            LOAD_VAL: result = load_data;
            RESULT_PC4: result = pcplus4;
            AUIPC_DATA: result = auipc; // for both lui and auipc
            default: result = 'x;
        endcase
    end
endmodule
