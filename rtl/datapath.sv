`default_nettype none
module datapath 
    import rv_pkg::*;
(
    input logic clk, reset,
    input ctrl_t controlsd,
    input instr_t instr,
    input logic [31:0] read_data,
    output instr_t instrd,
    output logic [31:0] pc,
    output logic [3:0] byte_wen,
    output logic [31:0] mem_addr,
    output logic [31:0] memwr_data 
);
    if_id_t if_id_q;
    id_ex_t id_ex_q;
    ex_mem_t ex_mem_q;
    mem_wb_t mem_wb_q;
    logic stallf;
    logic [31:0] pcplus4e, pctargete, aluresulte, pcmux1, pcnext;
    pcsrc_t pcsrce;

    // fetching
    always_comb begin : pc_comb
        pcmux1 = (pcsrce == PCBRH) ? pctargete:pcplus4e;
        pcnext = (id_ex_q.controls.jalr == PCJUMP) ? {aluresulte[31:1], 1'b0}:pcmux1;
    end
    always_ff @( posedge clk ) begin : pc_ff
        if(reset)
            pc <= '0;
        else if(~stallf)
            pc <= pcnext;      
    end

    //decoding stage
    logic [31:0] resultw, rs1_data, rs2_data, immd;

    reg_mem r1 (.clk, .wr_en(mem_wb_q.regwrite), .rs1_addr(if_id_q.instr.r.rs1), 
        .rs2_addr(if_id_q.instr.r.rs2), .rd_addr(if_id_q.instr.r.rd), .write_data(resultw),
        .rs1_data, .rs2_data);
    imm_extend imm1 (.immsrc(controlsd.immsrc), .instr(if_id_q.instr), .imm(immd));

    // execution stage
    logic [31:0] srca, srcbt, srcb;
    forwarde_t forwardae, forwardbe;
    flags_t flags;
    logic [31:0] auipce, load_data;
    always_comb begin : aluselection
        unique case(forwardae)
            ID_EX: srca = id_ex_q.rs1_data;
            EX_MEM: srca = ex_mem_q.aluresult;
            MEM_WB: srca = resultw;
            default: srca = id_ex_q.rs1_data;
        endcase
        unique case(forwardbe)
            ID_EX: srcbt = id_ex_q.rs2_data;
            EX_MEM: srcbt = ex_mem_q.aluresult;
            MEM_WB: srcbt = resultw;
            default: srca = id_ex_q.rs2_data;
        endcase
        srcb = (id_ex_q.controls.alusrc == IMM_DATA) ? id_ex_q.imm:srcbt;
    end
    alu alu1 (.a(srca), .b(srcb), .aluctrl(id_ex_q.controls.aluctrl), .result(aluresulte),
        .flags);
    
    always_comb begin : branchingstuff
        pcplus4e = id_ex_q.pc + 32'd4;
        pctargete = id_ex_q.pc + id_ex_q.imm;
    end
    branching_unit b1 (.branch(id_ex_q.controls.branch), .funct3(id_ex_q.funct3), .flags,
        .pcsrc(pcsrce));

    always_comb begin : auipc_lui
        auipce = (id_ex_q.instr_raw5) ? id_ex_q.imm:pctargete;
    end

    // memory accessing stage
    lsu lsu1 (.funct3(ex_mem_q.funct3), .addr_lo(ex_mem_q.aluresult[1:0]), 
        .memwrite(ex_mem_q.memwrite), .store_data(ex_mem_q.store_data), .read_data,
        .byte_wen, .write_data(memwr_data), .load_data);
    always_comb begin : memwrite
        mem_addr = ex_mem_q.aluresult;
        // memwrdata already written in lsu, look above
    end

    // writeback stage
    always_comb begin : resultmux
        unique case(mem_wb_q.resultsrc)
            ALU_RESULT: resultw = mem_wb_q.aluresult;
            LOAD_VAL: resultw = mem_wb_q.load_data;
            RESULT_PC4: resultw = mem_wb_q.pcplus4;
            AUIPC_DATA: resultw = mem_wb_q.auipc; // for both lui and auipc
            default: resultw = 'x;
        endcase
    end

    // pipelining and hazard stuff
    if_id_t if_id_d;
    id_ex_t id_ex_d;
    ex_mem_t ex_mem_d;
    mem_wb_t mem_wb_d;
    logic stalld, flushe, flushd;
    always_comb begin : pipelining
        
        if_id_d.instr = instr;
        if_id_d.pc = pc;

        id_ex_d.funct3 = if_id_q.instr.r.funct3;
        id_ex_d.controls = controlsd;
        id_ex_d.rs1_data = rs1_data;
        id_ex_d.rs2_data = rs2_data;
        id_ex_d.rs1_addr = if_id_q.instr.r.rs1;
        id_ex_d.rs2_addr = if_id_q.instr.r.rs2;
        id_ex_d.rd_addr = if_id_q.instr.r.rd;
        id_ex_d.imm = immd;
        id_ex_d.pc = if_id_q.pc;
        id_ex_d.instr_raw5 = if_id_q.instr.raw[5];

        ex_mem_d.funct3 = id_ex_q.funct3;
        ex_mem_d.regwrite = id_ex_q.controls.regwrite;
        ex_mem_d.resultsrc = id_ex_q.controls.resultsrc;
        ex_mem_d.memwrite = id_ex_q.controls.memwrite;
        ex_mem_d.aluresult = aluresulte;
        ex_mem_d.store_data = srcbt;
        ex_mem_d.rd_addr = id_ex_q.rd_addr;
        ex_mem_d.pcplus4 = pcplus4e;
        ex_mem_d.auipc = auipce;

        mem_wb_d.regwrite = ex_mem_q.regwrite;
        mem_wb_d.resultsrc = ex_mem_q.resultsrc;
        mem_wb_d.rd_addr = ex_mem_q.rd_addr;
        mem_wb_d.aluresult = ex_mem_q.aluresult;
        mem_wb_d.load_data = load_data;
        mem_wb_d.pcplus4 = ex_mem_q.pcplus4;
        mem_wb_d.auipc = ex_mem_q.auipc;

        instrd = if_id_q.instr;
    end

    hazard_unit hz1 (.regwrite_ex_mem(ex_mem_q.regwrite), .regwrite_mem_wb(mem_wb_q.regwrite),
        .rs1_addr(if_id_q.instr.r.rs1), .rs2_addr(if_id_q.instr.r.rs2), 
        .rs1addr_id_ex(id_ex_q.rs1_addr), .rs2addr_id_ex(id_ex_q.rs2_addr),
        .rdaddr_ex_mem(ex_mem_q.rd_addr), .rdaddr_mem_wb(mem_wb_q.rd_addr), 
        .resultsrc(ex_mem_q.resultsrc), .pcsrc(pcsrce), .stallf, .stalld, .flushd, .flushe,
        .forwardae, .forwardbe);

    pipeline p1 (.clk, .reset, .stalld, .flushd, .flushe, .if_id_d, .id_ex_d, .ex_mem_d, 
        .mem_wb_d, .if_id_q, .id_ex_q, .ex_mem_q, .mem_wb_q);
endmodule
