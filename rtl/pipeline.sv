`default_nettype none
module pipeline
    import rv_pkg::*;
(
    input logic clk,
    input logic reset,
    input logic stalld,
    input logic flushe,
    input logic flushd,
    input if_id_t if_id_d,
    input id_ex_t id_ex_d,
    input ex_mem_t ex_mem_d,
    input mem_wb_t mem_wb_d,
    output if_id_t if_id_q,
    output id_ex_t id_ex_q,
    output ex_mem_t ex_mem_q,
    output mem_wb_t mem_wb_q
);

    always_ff @( posedge clk ) begin : pipe
        if(reset) begin
            if_id_q <= '0;
            id_ex_q <= '0;
            ex_mem_q <= '0;
            mem_wb_q <= '0;
        end
        else begin
            if(flushd)
                if_id_q <= '0;
            else if(~stalld)
                if_id_q <= if_id_d;

            if(flushe)
                id_ex_q <= '0;
            else
                id_ex_q <= id_ex_d;

            ex_mem_q <= ex_mem_d;
            mem_wb_q <= mem_wb_d;
        end
    end
endmodule
