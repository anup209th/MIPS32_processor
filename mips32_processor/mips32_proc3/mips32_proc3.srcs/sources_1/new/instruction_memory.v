module instruction_memory(
    input [31:0] addr,
    output [31:0] instruction
);
    reg [31:0] imem[0:1023];
    initial begin
        imem[0] = 32'h20090005; // li $t1, 5
        imem[1] = 32'h200A000A; // li $t2, 10
        imem[2] = 32'h012A4020; // add $t0, $t1, $t2
        imem[3] = 32'h00000000; // nop
    end
    assign instruction = imem[addr[11:2]];
endmodule
