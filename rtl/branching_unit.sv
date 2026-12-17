`default_nettype none
module branching_unit 
    import rv_pkg::*;
(
    input wire pcsrc_t pcsrci,
    input wire logic [2:0] funct3,
    input wire flags_t flags,
    output pcsrc_t pcsrco
);
    always_comb begin : branching
        unique case(pcsrci)
            PCBRH: begin
                unique case(funct3)
                    BEQ: pcsrco = flags.eq ? PCBRH:PC4;
                    BNE: pcsrco = ~flags.eq ? PCBRH:PC4;
                    BLT: pcsrco = flags.lt ? PCBRH:PC4;
                    BGE: pcsrco = ~flags.lt ? PCBRH:PC4;
                    BLTU: pcsrco = flags.ltu ? PCBRH:PC4;
                    BGEU: pcsrco = ~flags.ltu ? PCBRH:PC4;
                    default: pcsrco = PC4;
                endcase
            end
            default: pcsrco = pcsrci;
        endcase
    end
endmodule
