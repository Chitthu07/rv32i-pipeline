`default_nettype none
module lsu
    import rv_pkg::*;
 (
    input wire logic [2:0] funct3,
    input wire logic [1:0] addr_lo,
    input wire logic [2:0] funct3_wb,
    input wire logic [1:0] addr_lo_wb,
    input wire logic memwrite,
    input wire logic [31:0] store_data,
    input wire logic [31:0] read_data,
    output logic [3:0] byte_wen,
    output logic [31:0] write_data,
    output logic [31:0] load_data
);
    always_comb begin : byte_enable
        byte_wen = '0;
        write_data = '0;
        if(memwrite) begin
            case(funct3[1:0])
                SIZE_B: begin byte_wen = 4'd1 << addr_lo; write_data = {4{store_data[7:0]}}; end
                SIZE_H: begin byte_wen = addr_lo[1] ? 4'b1100:4'b0011; write_data = {2{store_data[15:0]}}; end
                SIZE_W: begin byte_wen = 4'b1111; write_data = store_data; end
                default: byte_wen = '0;
            endcase
        end
    end

    always_comb begin : load
        case(funct3_wb[1:0])
            SIZE_B: load_data = {{24{~funct3_wb[2] & read_data[8*addr_lo_wb+7]}},read_data[8*addr_lo_wb +: 8]};
            SIZE_H: load_data = {{16{~funct3_wb[2] & read_data[16*addr_lo_wb[1]+15]}},read_data[16*addr_lo_wb[1] +: 16]};
            SIZE_W: load_data = read_data;
            default: load_data = '0;
        endcase
    end

    //for linter
    logic unused = funct3[2];
endmodule
