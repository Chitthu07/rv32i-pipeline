`default_nettype none
module comparator (
    input logic [31:0] a, b,
    input logic sgn, //sgn = 1 for signed comparison
    output logic aeb, agb
);
    always_comb begin : comp
        aeb = (a == b);
        agb = ({a[31] ^ sgn, a[30:0]} > {b[31] ^ sgn, b[30:0]});        
    end
endmodule
