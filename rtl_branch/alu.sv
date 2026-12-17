`default_nettype none
module alu
    import rv_pkg::*;
(
    input wire logic [31:0] a,b,
    input wire aluop_t aluctrl,
    output logic [31:0] result,
    output flags_t flags
);
    logic sub, sleft, signfill;
    logic [32:0] sum;
    logic [31:0] b_eff, a_rev, sh_in, sh_r, sh_r_rev, sh_out;
    logic [63:0] sh_ext, sh_full;
    // silence the linter
    logic unused;
    assign unused = ^sh_full[63:32];
    
    always_comb begin : alu_block

        // add-sub part
        sub = (aluctrl == ALU_SUB || aluctrl == ALU_SLT || aluctrl == ALU_SLTU);
        b_eff = b ^ {32{sub}};
        sum = {1'b0,a} + {1'b0,b_eff} + sub;
        flags.carry = sum[32];
        flags.zero = (sum[31:0] == 0);
        flags.neg = sum[31];
        flags.overflow = ~(a[31]^b_eff[31]) & (a[31]^sum[31]);

        // shifting part
        sleft = (aluctrl == ALU_SLL);
        signfill = (aluctrl == ALU_SRA) & a[31];
        for(int i = 0; i<32; i++) begin
            a_rev[i] = a[31-i];
        end
        sh_in = (sleft) ? a_rev:a;
        sh_ext = {{32{signfill}},sh_in};
        sh_full = sh_ext >> b[4:0];
        sh_r = sh_full[31:0];
        for(int i = 0; i<32; i++) begin
            sh_r_rev[i] = sh_r[31-i];
        end
        sh_out = sleft ? sh_r_rev:sh_r;

        unique case(aluctrl)
            ALU_ADD, ALU_SUB: result = sum[31:0];
            ALU_SLT: result = {{31{1'b0}},flags.neg^flags.overflow};
            ALU_SLTU: result = {{31{1'b0}}, ~flags.carry};
            ALU_AND: result = a & b;
            ALU_OR: result = a | b;
            ALU_XOR: result = a ^ b;
            ALU_SLL, ALU_SRA, ALU_SRL: result = sh_out;
            ALU_PASS: result = b;
            default: result = '0;
        endcase
    end
endmodule
