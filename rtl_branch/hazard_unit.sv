`default_nettype none
module hazard_unit 
    import rv_pkg::*;
(
    input wire logic regwrite_ex_mem,
    input wire logic regwrite_mem_wb,
    input wire logic regwrite_id_ex,
    input wire logic [4:0] rs1_addr,
    input wire logic [4:0] rs2_addr,
    input wire logic [4:0] rs1addr_id_ex,
    input wire logic [4:0] rs2addr_id_ex,
    input wire logic [4:0] rdaddr_id_ex,
    input wire logic [4:0] rdaddr_ex_mem,
    input wire logic [4:0] rdaddr_mem_wb,
    input wire resultsrc_t resultsrc_id_ex,
    input wire resultsrc_t resultsrc_ex_mem,
    input wire pcsrc_t pcsrc,
    input wire regused_t regused,
    input wire logic isbranch,
    output logic stallf,
    output logic stalld,
    output logic flushe,
    output logic flushd,
    output forwarde_t forwardae,
    output forwarde_t forwardbe,
    output forwardd_t forwardad,
    output forwardd_t forwardbd
);
    logic lwstall, branchtaken, rgn1_mem, rgn2_mem, rgn1_ex, rgn2_ex, lwstall_ex, lwstall_mem,
        branchstall, bstalu, bstlo_ex, bst_mem, use1, use2;
    always_comb begin : forwarding
        if ((rs1addr_id_ex != 0) & (rs1addr_id_ex == rdaddr_ex_mem) & regwrite_ex_mem)
            forwardae = EX_MEM;
        else if((rs1addr_id_ex != 0) & (rs1addr_id_ex == rdaddr_mem_wb) & regwrite_mem_wb)
            forwardae = MEM_WB;
        else
            forwardae = ID_EX;
        if ((rs2addr_id_ex != 0) & (rs2addr_id_ex == rdaddr_ex_mem) & regwrite_ex_mem)
            forwardbe = EX_MEM;
        else if((rs2addr_id_ex != 0) & (rs2addr_id_ex == rdaddr_mem_wb) & regwrite_mem_wb)
            forwardbe = MEM_WB;
        else
            forwardbe = ID_EX;
        if((rs1_addr != 0) & (rs1_addr == rdaddr_ex_mem) & regwrite_ex_mem)
            forwardad = EXMEM_BR;
        else
            forwardad = IDEX_BR;
        if((rs2_addr != 0) & (rs2_addr == rdaddr_ex_mem) & regwrite_ex_mem)
            forwardbd = EXMEM_BR;
        else
            forwardbd = IDEX_BR;
        use1 = (regused == RG1 || regused == BOTH);
        use2 = (regused == RG2 || regused == BOTH);
        rgn1_ex = (rs1_addr == rdaddr_id_ex) & use1;
        rgn2_ex = (rs2_addr == rdaddr_id_ex) & use2;
        lwstall_ex = (resultsrc_id_ex == LOAD_VAL) & (rgn1_ex || rgn2_ex) & (rdaddr_id_ex != 0) 
            & regwrite_id_ex;
        rgn1_mem = (rs1_addr == rdaddr_ex_mem) & use1;
        rgn2_mem = (rs2_addr == rdaddr_ex_mem) & use2;
        lwstall_mem = (resultsrc_ex_mem == LOAD_VAL) & (rgn1_mem || rgn2_mem) & (rdaddr_ex_mem != 0)
            & regwrite_ex_mem;
        lwstall = lwstall_ex | lwstall_mem;
        bstalu = ((use1 & rs1_addr == rdaddr_id_ex) || (use2 & rs2_addr == rdaddr_id_ex)) 
                & regwrite_id_ex & (rdaddr_id_ex != 0);
        bstlo_ex = ((use1 & rs1_addr == rdaddr_ex_mem) || (use2 & rs2_addr == rdaddr_ex_mem)) 
                & regwrite_ex_mem & (rdaddr_ex_mem != 0) & (resultsrc_ex_mem == LOAD_VAL);
        bst_mem = ((use1 & rs1_addr == rdaddr_mem_wb) || (use2 & rs2_addr == rdaddr_mem_wb)) 
                & regwrite_mem_wb & (rdaddr_mem_wb != 0);
        branchstall = isbranch & (bstalu || bstlo_ex || bst_mem);
        branchtaken = (pcsrc != PC4);
        stallf = lwstall | branchstall;
        stalld = lwstall | branchstall;
        flushe = lwstall | branchstall;
        flushd = branchtaken & ~(lwstall | branchstall);
    end
endmodule
