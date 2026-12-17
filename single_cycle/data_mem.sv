`default_nettype none
module data_mem #(
    parameter int MEM_WORDS = 256,
    parameter string INIT_FILE = "",
    localparam int AW = $clog2(MEM_WORDS)
) (
    input wire logic clk,
    input wire logic [3:0] byte_wen,
    input wire logic [AW-1:0] addr,
    input wire logic [31:0] write_data,
    output logic [31:0] read_data
);
    logic [31:0] ram [MEM_WORDS-1:0];
    initial begin
        `ifdef SYNTHESIS
            if (INIT_FILE != "") $readmemh(INIT_FILE, ram);
        `else
            string fname;
            fname = INIT_FILE;
            void'($value$plusargs("DMEM=%s", fname));
            ram = '{default: '0};
            if(fname != "")
                $readmemh(fname, ram);
        `endif
    end
    always_ff @( posedge clk ) begin : write
        for(int i=0;i < 4;i++) begin
            if(byte_wen[i]) ram[addr][8*i +: 8] <= write_data[8*i +: 8];
        end
    end
    always_comb begin : read
        read_data = ram[addr];
    end
endmodule
// add reading from file to initialise ram
