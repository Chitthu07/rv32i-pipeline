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
    instr_t instrd;
    logic stallf;
    instr_mem #(.MEM_WORDS(INSTR_WORDS), .INIT_FILE(IMEM_INIT)) rom_mem 
        (.clk, .en(~stallf), .instr_addr(pc[AW_INSTR+1:2]), .instr(instrd));

    // ram
    logic [3:0] byte_wen;
    logic [31:0] ram_addr, ram_wrdata, ram_rddata;
    data_mem #(.MEM_WORDS(DATA_WORDS), .INIT_FILE(DMEM_INIT)) ram_mem (.clk, .byte_wen,
        .addr(ram_addr[AW_DATA+1:2]), .write_data(ram_wrdata), .read_data(ram_rddata)
    );

    //controls
    logic [31:0] a,b;
    logic isbranch;
    ctrl_t controls_cu;
    control_unit cu1 (.opcode(instrd.r.opcode), .funct3(instrd.r.funct3), .a, .b,
        .funct7b5(instrd.r.funct7[5]), .controls(controls_cu), .isbranch);

    //datapath
    datapath dp1 (.clk, .reset, .controls_cu, .instrd, .read_data(ram_rddata), .isbranch,
        .pc, .byte_wen, .mem_addr(ram_addr), .memwr_data(ram_wrdata), .stallf, .a, .b);

    //outputs
    always_comb begin : outputs
        dmem_we = byte_wen;
        dmem_addr = ram_addr;
        dmem_data = ram_wrdata;
    end

    logic unused = ^pc;
endmodule
