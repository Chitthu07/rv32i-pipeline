`default_nettype none
module pipeline
    import rv_pkg::*;
(
    input wire logic clk,
    input wire logic reset,
    input wire logic stalld,
    input wire logic flushe,
    input wire logic flushd,
    input wire if_id_t if_id_d,
    input wire id_ex_t id_ex_d,
    input wire ex_mem_t ex_mem_d,
    input wire mem_wb_t mem_wb_d,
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
            if(~stalld)
                if_id_q <= if_id_d;
            if(flushd)
                if_id_q.valid <= '0;

            id_ex_q <= id_ex_d;
            if(flushe)
                id_ex_q.controls <= '0;

            ex_mem_q <= ex_mem_d;
            mem_wb_q <= mem_wb_d;
        end
    end
endmodule
