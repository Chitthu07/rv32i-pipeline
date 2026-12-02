`default_nettype none
module hazard_unit 
    import rv_pkg::*;
(
    input logic regwrite_ex_mem,
    input logic regwrite_mem_wb,
    input logic [4:0] rs1_addr,
    input logic [4:0] rs2_addr,
    input logic [4:0] rs1addr_id_ex,
    input logic [4:0] rs2addr_id_ex,
    input logic [4:0] rdaddr_ex_mem,
    input logic [4:0] rdaddr_mem_wb,
    input resultsrc_t resultsrc,
    input pcsrc_t pcsrc,
    output logic stallf,
    output logic stalld,
    output logic flushe,
    output logic flushd,
    output forwarde_t forwardae,
    output forwarde_t forwardbe
);
    logic lwstall;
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
        lwstall = (resultsrc == LOAD_VAL) & ((rs1_addr == rdaddr_ex_mem) || (rs2_addr == rdaddr_ex_mem));
        stallf = lwstall;
        stalld = lwstall;
        flushe = lwstall | (pcsrc == PCBRH);
        flushd = (pcsrc == PCBRH);
    end
endmodule
