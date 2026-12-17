`default_nettype none
module datapath 
    import rv_pkg::*;
(
    input wire logic clk, reset,
    input wire ctrl_t controls_cu,
    input wire instr_t instrd,
    input wire logic [31:0] read_data,
    output logic [31:0] pc,
    output logic [3:0] byte_wen,
    output logic [31:0] mem_addr,
    output logic [31:0] memwr_data,
    output logic stallf 
);
    if_id_t if_id_q;
    id_ex_t id_ex_q;
    ex_mem_t ex_mem_q;
    mem_wb_t mem_wb_q;
    logic [31:0] pcplus4e, pctargete, aluresulte, pcnext, pcplus4f;
    pcsrc_t pcsrco;

    // fetching
    always_comb begin : pc_comb
        pcplus4f = pc + 32'd4;
        unique case(pcsrco)
            PC4: pcnext = pcplus4f;
            PCBRH, BRHJAL: pcnext = pctargete;
            BRHJALR: pcnext = {aluresulte[31:1], 1'b0};
            default: pcnext = pcplus4f;
        endcase
    end
    always_ff @( posedge clk ) begin : pc_ff
        if(reset)
            pc <= '0;
        else if(~stallf)
            pc <= pcnext;      
    end

    //decoding stage
    logic [31:0] resultw, rs1_data, rs2_data, immd;
    ctrl_t controlsd;
    always_comb begin : controlsd_set
        controlsd = (if_id_q.valid) ? controls_cu:'0;
    end

    reg_mem r1 (.clk, .wr_en(mem_wb_q.regwrite), .rs1_addr(instrd.r.rs1), 
        .rs2_addr(instrd.r.rs2), .rd_addr(mem_wb_q.rd_addr), .write_data(resultw),
        .rs1_data, .rs2_data);
    imm_extend imm1 (.immsrc(controlsd.immsrc), .instr(instrd), .imm(immd));

    // execution stage
    logic [31:0] srca, srcbt, srcb;
    flags_t flags;
    logic [31:0] auipce, load_data, resultmem, resultw_alu;
    always_comb begin : aluselection
        unique case(ex_mem_q.resultsrc)
            ALU_RESULT: resultmem = ex_mem_q.aluresult;
            RESULT_PC4: resultmem = ex_mem_q.pcplus4;
            AUIPC_DATA: resultmem = ex_mem_q.auipc;
            default: resultmem = ex_mem_q.aluresult;
        endcase
        unique case(mem_wb_q.resultsrc)
            ALU_RESULT: resultw_alu = mem_wb_q.aluresult;
            RESULT_PC4: resultw_alu = mem_wb_q.pcplus4;
            AUIPC_DATA: resultw_alu = mem_wb_q.auipc;
            default: resultw_alu = mem_wb_q.aluresult;
        endcase
        unique case(id_ex_q.forwardae)
            ID_EX: srca = id_ex_q.rs1_data;
            EX_MEM: srca = resultmem;
            MEM_WB: srca = resultw_alu;
            default: srca = id_ex_q.rs1_data;
        endcase
        unique case(id_ex_q.forwardbe)
            ID_EX: srcbt = id_ex_q.rs2_data;
            EX_MEM: srcbt = resultmem;
            MEM_WB: srcbt = resultw_alu;
            default: srcbt = id_ex_q.rs2_data;
        endcase
        srcb = (id_ex_q.controls.alusrc == IMM_DATA) ? id_ex_q.imm:srcbt;
    end
    alu alu1 (.a(srca), .b(srcb), .aluctrl(id_ex_q.controls.aluctrl), .result(aluresulte),
        .flags);
    
    always_comb begin : branchingstuff
        pcplus4e = id_ex_q.pc + 32'd4;
        pctargete = id_ex_q.pc + id_ex_q.imm;
    end
    branching_unit b1 (.pcsrci(id_ex_q.controls.pcsrc), .funct3(id_ex_q.funct3), .flags,
        .pcsrco);

    always_comb begin : auipc_lui
        auipce = (id_ex_q.instr_raw5) ? id_ex_q.imm:pctargete;
    end

    // memory accessing stage
    lsu lsu1 (.funct3(ex_mem_q.funct3), .addr_lo(ex_mem_q.aluresult[1:0]), 
        .funct3_wb(mem_wb_q.funct3), .addr_lo_wb(mem_wb_q.aluresult[1:0]),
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
            LOAD_VAL: resultw = load_data;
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
    forwarde_t forwardae, forwardbe;
    logic flushe, flushd, stalld;
    always_comb begin : pipelining
        
        if_id_d.valid = 1'b1;
        if_id_d.pc = pc;

        id_ex_d.funct3 = instrd.r.funct3;
        id_ex_d.controls = controlsd;
        id_ex_d.rs1_data = rs1_data;
        id_ex_d.rs2_data = rs2_data;
        id_ex_d.rs1_addr = instrd.r.rs1;
        id_ex_d.rs2_addr = instrd.r.rs2;
        id_ex_d.rd_addr = instrd.r.rd;
        id_ex_d.imm = immd;
        id_ex_d.pc = if_id_q.pc;
        id_ex_d.instr_raw5 = instrd.raw[5];
        id_ex_d.forwardae = forwardae;
        id_ex_d.forwardbe = forwardbe;

        ex_mem_d.funct3 = id_ex_q.funct3;
        ex_mem_d.regwrite = id_ex_q.controls.regwrite;
        ex_mem_d.resultsrc = id_ex_q.controls.resultsrc;
        ex_mem_d.memwrite = id_ex_q.controls.memwrite;
        ex_mem_d.aluresult = aluresulte;
        ex_mem_d.store_data = srcbt;
        ex_mem_d.rd_addr = id_ex_q.rd_addr;
        ex_mem_d.pcplus4 = pcplus4e;
        ex_mem_d.auipc = auipce;

        mem_wb_d.funct3 = ex_mem_q.funct3;
        mem_wb_d.regwrite = ex_mem_q.regwrite;
        mem_wb_d.resultsrc = ex_mem_q.resultsrc;
        mem_wb_d.rd_addr = ex_mem_q.rd_addr;
        mem_wb_d.aluresult = ex_mem_q.aluresult;
        mem_wb_d.pcplus4 = ex_mem_q.pcplus4;
        mem_wb_d.auipc = ex_mem_q.auipc;
    end

    hazard_unit hz1 (.regwrite_ex_mem(ex_mem_q.regwrite), .regwrite_mem_wb(mem_wb_q.regwrite),
        .rs1_addr(instrd.r.rs1), .rs2_addr(instrd.r.rs2), .regwrite_id_ex(id_ex_q.controls.regwrite),
        .rs1addr_id_ex(id_ex_q.rs1_addr), .rs2addr_id_ex(id_ex_q.rs2_addr),
        .rdaddr_id_ex(id_ex_q.rd_addr), .rdaddr_ex_mem(ex_mem_q.rd_addr),
        .rdaddr_mem_wb(mem_wb_q.rd_addr), .resultsrc_id_ex(id_ex_q.controls.resultsrc), 
        .pcsrc(pcsrco), .resultsrc_ex_mem(ex_mem_q.resultsrc),
        .regused(controlsd.regused), .stallf, .stalld, .flushd, .flushe, .forwardae, .forwardbe);

    pipeline p1 (.clk, .reset, .stalld, .flushd, .flushe, .if_id_d, .id_ex_d, .ex_mem_d, 
        .mem_wb_d, .if_id_q, .id_ex_q, .ex_mem_q, .mem_wb_q);
endmodule
