module control (

    input logic clk,
    input logic zero,
    input logic rst_,
    input logic [2:0] opcode,
    output logic mem_rd,
    output logic load_ir,
    output logic halt,
    output logic inc_pc,
    output logic load_ac,
    output logic load_pc,
    output logic mem_wr

);

import typedefs::*;

state_t state, next_state;
opcode_t op;

assign op = opcode_t'(opcode);

always_ff@(posedge clk or negedge rst_) begin // STATE REGISTER OF THE FSM

    if(!rst_)
        state <= INST_ADDR;
    else
        state <= next_state;
        
end

// NEXT STATE AND OUTPUT LOGIC

always_comb begin

    //default case

    next_state = state;

    mem_rd = 0;
    load_ir = 0;
    halt = 0;
    inc_pc = 0;
    load_ac = 0;
    load_pc = 0;
    mem_wr = 0;

    unique case (state) 

    INST_ADDR: begin
        next_state = INST_FETCH;
    end

    INST_FETCH: begin 
        
        mem_rd = 1;
        next_state = INST_LOAD;
    end

    INST_LOAD: begin
        mem_rd = 1;
        load_ir = 1;
        next_state = IDLE;

    end

    IDLE: begin
        mem_rd = 1;
        load_ir = 1;
        next_state = OP_ADDR;

    end

    OP_ADDR: begin
        inc_pc = 1;
        if (op == HLT) begin
            halt = 1;
        end
        
        next_state = OP_FETCH;
    end

    OP_FETCH: begin
        if(op inside {ADD,AND,XOR,LDA}) begin
            mem_rd = 1;

        end
        next_state = ALU_OP;
    end

    ALU_OP: begin
        if(op inside {AND,ADD,XOR, LDA}) begin
            mem_rd = 1;
            load_ac = 1;
        end

        if (op == SKZ && zero) begin 
            inc_pc = 1;
        end
        if (op == JMP) begin
            load_pc = 1;
        end
        next_state = STORE;
    end

    STORE: begin
        if (op inside {AND, ADD, XOR, LDA}) begin 
            mem_rd = 1;
            load_ac = 1;
        end
        if (op == JMP) begin
            inc_pc = 1;
            load_pc = 1;
        end

        if (op == STO) begin
            mem_wr = 1;
        end
        next_state = INST_ADDR;
    end

    default: begin
        next_state = INST_ADDR;
    end
    endcase
    
end

endmodule