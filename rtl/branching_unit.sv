`default_nettype none
module branching_unit 
    import rv_pkg::*;
(
    input pcsrc_t pcsrci,
    input logic [2:0] funct3,
    input flags_t flags,
    output pcsrc_t pcsrco
);
    always_comb begin : branching
        unique case(pcsrci)
            PCBRH: begin
                unique case(funct3)
                    BEQ: pcsrco = flags.zero ? PCBRH:PC4;
                    BNE: pcsrco = ~flags.zero ? PCBRH:PC4;
                    BLT: pcsrco = flags.neg^flags.overflow ? PCBRH:PC4;
                    BGE: pcsrco = (~flags.neg)^flags.overflow ? PCBRH:PC4;
                    BLTU: pcsrco = ~flags.carry ? PCBRH:PC4;
                    BGEU: pcsrco = flags.carry ? PCBRH:PC4;
                    default: pcsrco = PC4;
                endcase
            end
            default: pcsrco = pcsrci;
        endcase
    end
endmodule
