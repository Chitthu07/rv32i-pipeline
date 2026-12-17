`default_nettype none
package rv_pkg;

    //localparam XLEN = 32;
    typedef enum logic[6:0] {
        LOAD = 7'b0000011,
        STORE = 7'b0100011,
        IMM = 7'b0010011,
        REG = 7'b0110011,
        LUI = 7'b0110111,
        AUIPC = 7'b0010111,
        BRANCH = 7'b1100011,
        JAL = 7'b1101111,
        JALR = 7'b1100111
    } op_t;

    typedef enum logic [3:0] {
        ALU_ADD, ALU_SUB, ALU_SLL, ALU_SLT, ALU_SLTU, ALU_XOR,
        ALU_SRL, ALU_SRA, ALU_OR, ALU_AND, ALU_PASS
    } aluop_t;

    typedef struct packed {
        logic[6:0] funct7;
        logic [4:0] rs2,rs1;
        logic [2:0] funct3;
        logic [4:0] rd;
        op_t opcode;
    } rtype_t;

    typedef struct packed {
        logic [11:0] imm;
        logic [4:0] rs1;
        logic [2:0] funct3;
        logic [4:0] rd;
        op_t opcode; 
    } itype_t;

    typedef struct packed {
        logic [6:0] imm_11_5;
        logic [4:0] rs2,rs1;
        logic [2:0] funct3;
        logic [4:0] imm_4_0;
        op_t opcode; 
    } stype_t;

    typedef struct packed {
        logic imm_12;
        logic [5:0] imm_10_5;
        logic [4:0] rs2,rs1;
        logic [2:0] funct3;
        logic [3:0] imm_4_1;
        logic imm_11;
        op_t opcode; 
    } btype_t;

    typedef struct packed {
        logic [19:0] imm_31_12;
        logic [4:0] rd;
        op_t opcode;
    } utype_t;

    typedef struct packed {
        logic imm_20;
        logic [9:0] imm_10_1;
        logic imm_11;
        logic [7:0] imm_19_12;
        logic [4:0] rd;
        op_t opcode;
    } jtype_t;

    typedef union packed {
        rtype_t r; itype_t i; stype_t s; btype_t b; utype_t u; jtype_t j;
        logic [31:0] raw;
    } instr_t;

    typedef enum logic [2:0] {
        IMM_I, IMM_S, IMM_B, IMM_U, IMM_J
    } immsrc_t;

    typedef enum logic [1:0] {
        SIZE_B = 2'd0,
        SIZE_H = 2'd1,
        SIZE_W = 2'd2
    } bsize_t;

    typedef struct packed {
        logic zero;
        logic carry;
        logic neg;
        logic overflow;
    } flags_t;

    typedef enum logic {
        RS2_DATA, IMM_DATA
    } alusrc_t;

    typedef enum logic [1:0] {
        PC4, PCBRH, BRHJAL, BRHJALR
    } pcsrc_t;

    typedef enum logic [1:0] {
        ALU_RESULT, LOAD_VAL, RESULT_PC4, AUIPC_DATA
    } resultsrc_t;

    // to reduce stalls
    typedef enum logic [1:0] {
        NONE, RG1, RG2, BOTH
    } regused_t;

    typedef struct packed {
        resultsrc_t resultsrc;
        logic memwrite;
        aluop_t aluctrl;
        alusrc_t alusrc;
        immsrc_t immsrc;
        logic regwrite;
        pcsrc_t pcsrc;
        regused_t regused;
    } ctrl_t;

    typedef enum logic[2:0] {
        BEQ = 3'd0,
        BNE = 3'd1,
        BLT = 3'b100,
        BGE = 3'b101,
        BLTU = 3'b110,
        BGEU = 3'b111
    } branch_t;

    typedef enum logic [2:0] { //ALUF - funct3 for alu
        ALUF_ADD_SUB = 3'b000,
        ALUF_SLL = 3'b001,
        ALUF_SLT = 3'b010,
        ALUF_SLTU = 3'b011,
        ALUF_XOR = 3'b100,
        ALUF_SRL_SRA = 3'b101,
        ALUF_OR = 3'b110,
        ALUF_AND = 3'b111
    } funct3_aluop_t;

    typedef enum logic [1:0] {
        ID_EX, EX_MEM, MEM_WB
    } forwarde_t;

    // pipelining starts
    typedef struct packed {
        logic valid; // we use valid bcoz instrmem is bram so it already 1 cycle delayed
                     // furthur purpose valid is to make flush and stall on instrud as bram output
                     // cant be flushed
        logic [31:0] pc;
        logic [31:0] pcplus4;
    } if_id_t;

    typedef struct packed {
        logic [2:0] funct3;
        ctrl_t controls;
        logic [31:0] rs1_data;
        logic [31:0] rs2_data;
        logic [4:0] rs1_addr;
        logic [4:0] rs2_addr;
        logic [4:0] rd_addr;
        logic [31:0] imm;
        logic [31:0] pcplus4;
        logic [31:0] auipc;
        forwarde_t forwardae;
        forwarde_t forwardbe;
    } id_ex_t;

    typedef struct packed {
        logic [2:0] funct3;
        logic regwrite;
        resultsrc_t resultsrc;
        logic memwrite;
        logic [31:0] aluresult;
        logic [31:0] store_data;
        logic [4:0] rd_addr;
        logic [31:0] pcplus4;
        logic [31:0] auipc;
    } ex_mem_t;

    typedef struct packed {
        logic [2:0] funct3;
        logic regwrite;
        resultsrc_t resultsrc;
        logic [4:0] rd_addr;
        logic [31:0] aluresult;
        logic [31:0] pcplus4;
        logic [31:0] auipc;
    } mem_wb_t;

    typedef enum logic {
        IDEX_BR, EXMEM_BR
    } forwardd_t;
endpackage
