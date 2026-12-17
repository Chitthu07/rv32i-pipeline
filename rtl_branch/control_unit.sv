`default_nettype none
module control_unit 
    import rv_pkg::*;
(
    input wire op_t opcode,
    input wire logic [2:0] funct3,
    input wire logic funct7b5,
    input wire logic [31:0] a, b,
    output ctrl_t controls,
    output logic isbranch
);
    logic aeb, alb, sgn;
    comparator c1 (.a, .b, .sgn, .aeb, .alb);

    always_comb begin : main_decoder
        controls = '0;
        unique case(opcode)
            LOAD: begin
                controls.resultsrc = LOAD_VAL;
                controls.memwrite = 1'b0;
                controls.alusrc = IMM_DATA;
                controls.immsrc = IMM_I;
                controls.regwrite = 1'b1;
                controls.regused = RG1;
            end
            STORE: begin
                controls.resultsrc = resultsrc_t'('x);
                controls.memwrite = 1'b1;
                controls.alusrc = IMM_DATA;
                controls.immsrc = IMM_S;
                controls.regwrite = 1'b0;
                controls.regused = BOTH;
            end
            IMM: begin
                controls.resultsrc = ALU_RESULT;
                controls.memwrite = 1'b0;
                controls.alusrc = IMM_DATA;
                controls.immsrc = IMM_I;
                controls.regwrite = 1'b1;
                controls.regused = RG1;
            end
            REG: begin
                controls.resultsrc = ALU_RESULT;
                controls.memwrite = 1'b0;
                controls.alusrc = RS2_DATA;
                controls.immsrc = immsrc_t'('x);
                controls.regwrite = 1'b1;
                controls.regused = BOTH;
            end
            LUI: begin
                controls.resultsrc = AUIPC_DATA;
                controls.memwrite = 1'b0;
                controls.alusrc = alusrc_t'('x); //dont cares
                controls.immsrc = IMM_U;
                controls.regwrite = 1'b1;
                controls.regused = NONE;
            end
            AUIPC: begin
                controls.resultsrc = AUIPC_DATA;
                controls.memwrite = 1'b0;
                controls.alusrc = alusrc_t'('x);
                controls.immsrc = IMM_U;
                controls.regwrite = 1'b1;
                controls.regused = NONE;
            end
            BRANCH: begin
                controls.resultsrc = resultsrc_t'('x);
                controls.memwrite = 1'b0;
                controls.alusrc = alusrc_t'('x);
                controls.immsrc = IMM_B;
                controls.regwrite = 1'b0;
                controls.regused = BOTH;
            end
            JAL: begin
                controls.resultsrc = RESULT_PC4;
                controls.memwrite = 1'b0;
                controls.alusrc = alusrc_t'('x);
                controls.immsrc = IMM_J;
                controls.regwrite = 1'b1;
                controls.regused = NONE;
            end
            JALR: begin
                controls.resultsrc = RESULT_PC4;
                controls.memwrite = 1'b0;
                controls.alusrc = IMM_DATA;
                controls.immsrc = IMM_I;
                controls.regwrite = 1'b1;
                controls.regused = RG1; 
            end
            default: begin
                controls.resultsrc = resultsrc_t'('x);
                controls.memwrite = 1'b0;
                controls.alusrc = alusrc_t'('x);
                controls.immsrc = immsrc_t'('x);
                controls.regwrite = 1'b0;
                controls.regused = NONE;
            end
        endcase

        //branching unit
        unique case(funct3)
            BLTU, BGEU: sgn = 1'b0;
            default: sgn = 1'b1;
        endcase

        unique case(opcode)
            BRANCH: begin
                unique case(funct3)
                    BEQ: controls.pcsrc = aeb ? PCBRH:PC4;
                    BNE: controls.pcsrc = (~aeb) ? PCBRH:PC4;
                    BLT, BLTU: controls.pcsrc = alb ? PCBRH:PC4;
                    BGE, BGEU: controls.pcsrc = ~(alb) ? PCBRH:PC4;
                    default: controls.pcsrc = PC4;
                endcase
            end
            JAL: controls.pcsrc = BRHJAL;
            JALR: controls.pcsrc = BRHJALR;
            default: controls.pcsrc = PC4;
        endcase
        isbranch = (opcode == BRANCH || opcode == JALR);

        // alu_decoder
        unique case(opcode)
            LOAD: controls.aluctrl = ALU_ADD;
            STORE: controls.aluctrl = ALU_ADD;
            IMM: begin
                case(funct3)
                    ALUF_ADD_SUB: controls.aluctrl = ALU_ADD;
                    ALUF_SLT: controls.aluctrl = ALU_SLT;
                    ALUF_SLTU: controls.aluctrl = ALU_SLTU;
                    ALUF_XOR: controls.aluctrl = ALU_XOR;
                    ALUF_OR: controls.aluctrl = ALU_OR;
                    ALUF_AND: controls.aluctrl = ALU_AND;
                    ALUF_SLL: controls.aluctrl = ALU_SLL;
                    ALUF_SRL_SRA: controls.aluctrl = funct7b5 ? ALU_SRA:ALU_SRL;
                endcase
            end
            REG: begin
                case(funct3)
                    ALUF_ADD_SUB: controls.aluctrl = funct7b5 ? ALU_SUB:ALU_ADD;
                    ALUF_SLT: controls.aluctrl = ALU_SLT;
                    ALUF_SLTU: controls.aluctrl = ALU_SLTU;
                    ALUF_XOR: controls.aluctrl = ALU_XOR;
                    ALUF_OR: controls.aluctrl = ALU_OR;
                    ALUF_AND: controls.aluctrl = ALU_AND;
                    ALUF_SLL: controls.aluctrl = ALU_SLL;
                    ALUF_SRL_SRA: controls.aluctrl = funct7b5 ? ALU_SRA:ALU_SRL;
                endcase
            end
            LUI: controls.aluctrl = aluop_t'('x);
            AUIPC: controls.aluctrl = aluop_t'('x);
            BRANCH: controls.aluctrl = ALU_SUB;
            JAL: controls.aluctrl = aluop_t'('x);
            JALR: controls.aluctrl = ALU_ADD;
            default: controls.aluctrl = ALU_PASS;
        endcase
    end    
endmodule
