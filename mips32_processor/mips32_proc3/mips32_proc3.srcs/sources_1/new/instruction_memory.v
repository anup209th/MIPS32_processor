module instruction_memory(
    input [31:0] addr,
    output [31:0] instruction
);

    // Instruction memory with 1024 locations, each storing a 32-bit instruction
    reg [31:0] imem[0:1023];

    // Initializing the memory with instructions for testing the processor
    initial begin
        imem[0] = 32'h20090005; // li $t1, 5
        imem[1] = 32'h200A000A; // li $t2, 10
        imem[2] = 32'h012A4020; // add $t0, $t1, $t2
        imem[3] = 32'h00000000; // nop
    end

    // Fetch the instruction corresponding to the address from memory
    assign instruction = imem[addr[11:2]];// Each instruction is 4 byters hence addr[11:2]

endmodule
