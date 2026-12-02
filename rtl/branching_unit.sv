`default_nettype none
module branching_unit 
    import rv_pkg::*;
(
    input opbranch_t branch,
    input logic [2:0] funct3,
    input flags_t flags,
    output pcsrc_t pcsrc
);
    always_comb begin : branching
        case(branch)
            BRH_JAL: pcsrc = PCBRH;
            BRH: begin
                unique case(funct3)
                    BEQ: pcsrc = flags.zero ? PCBRH:PC4;
                    BNE: pcsrc = ~flags.zero ? PCBRH:PC4;
                    BLT: pcsrc = flags.neg^flags.overflow ? PCBRH:PC4;
                    BGE: pcsrc = (~flags.neg)^flags.overflow ? PCBRH:PC4;
                    BLTU: pcsrc = ~flags.carry ? PCBRH:PC4;
                    BGEU: pcsrc = flags.carry ? PCBRH:PC4;
                    default: pcsrc = PC4;
                endcase
            end
            NOBRH: pcsrc = PC4;
            default: pcsrc = PC4;
        endcase
    end
endmodule
