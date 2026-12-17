`default_nettype none
module riscv_cpu 
    import rv_pkg::*;
#(
    parameter int DATA_WORDS = 256,
    parameter int INSTR_WORDS = 1024,
    parameter string IMEM_INIT = "",
    parameter string DMEM_INIT = "",
    localparam int AW_DATA = $clog2(DATA_WORDS),
    localparam int AW_INSTR = $clog2(INSTR_WORDS)
) (
    input wire logic clk, reset,
    output logic [3:0] dmem_we,
    output logic [31:0] dmem_addr, dmem_data
);
    // instr mem
    logic [31:0] pc;
    instr_t instr;
    instr_mem #(.MEM_WORDS(INSTR_WORDS), .INIT_FILE(IMEM_INIT)) rom_mem 
        (.instr_addr(pc[AW_INSTR+1:2]), .instr);

    // ram
    logic [3:0] byte_wen;
    logic [31:0] ram_addr, ram_wrdata, ram_rddata;
    data_mem #(.MEM_WORDS(DATA_WORDS), .INIT_FILE(DMEM_INIT)) ram_mem (.clk, .byte_wen,
        .addr(ram_addr[AW_DATA+1:2]), .write_data(ram_wrdata), .read_data(ram_rddata)
    );

    // controller
    flags_t flags;
    ctrl_t controls;
    control_unit cu1 (.opcode(instr.r.opcode), .funct3(instr.r.funct3), 
        .funct7b5(instr.r.funct7[5]), .flags, .controls
    );

    // datapath
    datapath dp1 (.clk, .reset, .controls, .instr, .read_data(ram_rddata), .pc, .byte_wen, 
        .mem_addr(ram_addr), .memwr_data(ram_wrdata), .flags
    );

    // outputs
    always_comb begin : outputs
        dmem_we = byte_wen;
        dmem_addr = ram_addr;
        dmem_data = ram_wrdata;
    end

    // for the linter
    logic unused = (^pc);
endmodule
// UNOPTFLAT note: Verilator sees a loop: flags → control_unit (always_comb) → controls (whole struct)
//   → controls.alusrc → srcb mux → ALU → flags → back into control_unit
//   fix: add a separate branching unit
