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
    input wire resultsrc_t resultsrc,
    input wire pcsrc_t pcsrc,
    input wire regused_t regused,
    output logic stallf,
    output logic stalld,
    output logic flushe,
    output logic flushd,
    output forwarde_t forwardae,
    output forwarde_t forwardbe
);
    logic lwstall, branchtaken, rgn1, rgn2;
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
        rgn1 = (rs1_addr == rdaddr_id_ex) & (regused == RG1 || regused == BOTH);
        rgn2 = (rs2_addr == rdaddr_id_ex) & (regused == RG2 || regused == BOTH);
        lwstall = (resultsrc == LOAD_VAL) & (rgn1 || rgn2) & (rdaddr_id_ex != 0) & regwrite_id_ex;
        branchtaken = (pcsrc != PC4);
        stallf = lwstall;
        stalld = lwstall;
        flushe = lwstall | branchtaken;
        flushd = branchtaken;
    end
endmodule
