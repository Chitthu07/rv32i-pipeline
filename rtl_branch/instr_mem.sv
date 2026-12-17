`default_nettype none
module instr_mem 
    import rv_pkg::*;
#(
    parameter int MEM_WORDS = 1024,
    parameter string INIT_FILE = "",
    localparam int AW = $clog2(MEM_WORDS)
) (
    input wire logic clk, en,
    input wire logic [AW-1:0] instr_addr,
    output instr_t instr
);
    (* rom_style = "block" *) logic [31:0] rom [MEM_WORDS-1:0];
    initial begin
        `ifdef SYNTHESIS
            if (INIT_FILE != "") $readmemh(INIT_FILE, rom);       // Vivado: from the parameter
        `else
            string fname;         // simulation: parameter, overridable by +IMEM=
            fname = INIT_FILE;
            void'($value$plusargs("IMEM=%s", fname));
            rom = '{default: '0};
            if (fname != "") $readmemh(fname, rom);
        `endif
    end

    always_ff @( posedge clk ) begin : read_syn
        if (en) instr <= instr_t'(rom[instr_addr]);
    end
endmodule
