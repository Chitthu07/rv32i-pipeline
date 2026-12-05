`default_nettype none
module instr_mem 
    import rv_pkg::*;
#(
    parameter int MEM_WORDS = 1024,
    parameter string INIT_FILE = "",
    localparam int AW = $clog2(MEM_WORDS)
) (
    input logic clk, en,
    input logic [AW-1:0] instr_addr,
    output instr_t instr
);
    logic [31:0] rom [MEM_WORDS-1:0];
    initial begin
        string fname;
        fname = INIT_FILE;
        void'($value$plusargs("IMEM=%s", fname));
        rom = '{default: '0};
        if(fname != "")
            $readmemh(fname, rom);
    end

    always_ff @( posedge clk ) begin : read_syn
        if (en) instr <= instr_t'(rom[instr_addr]);
    end
endmodule
