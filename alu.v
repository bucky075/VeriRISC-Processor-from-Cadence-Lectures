module alu (

    input logic [7:0] accum,
    input logic [7:0] data,
    input logic [2:0] opcode, 
    input logic clk,
    output logic [7:0] out,
    output logic zero

);

import typedefs::*;

opcode_t op;

assign op = opcode_t'(opcode);




endmodule