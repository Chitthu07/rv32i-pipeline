`default_nettype none
module imm_extend
    import rv_pkg::*;
(
    input wire immsrc_t immsrc, 
    input wire instr_t instr,
    output logic [31:0] imm
);
    always_comb begin : immextend
        unique case(immsrc)
            IMM_I: imm = {{20{instr.i.imm[11]}},instr.i.imm};
            IMM_S: imm = {{20{instr.s.imm_11_5[6]}},instr.s.imm_11_5,instr.s.imm_4_0};
            IMM_B: imm = {{20{instr.b.imm_12}},instr.b.imm_11,instr.b.imm_10_5,instr.b.imm_4_1,1'b0};
            IMM_U: imm = {instr.u.imm_31_12,{12'd0}};
            IMM_J: imm = {{12{instr.j.imm_20}},instr.j.imm_19_12,instr.j.imm_11,instr.j.imm_10_1,1'b0};
            default: imm = 'd0;
        endcase
    end    
endmodule
