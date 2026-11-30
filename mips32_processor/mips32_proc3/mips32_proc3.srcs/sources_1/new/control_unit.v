module control_unit(
    input [5:0] opcode,
    input [5:0] funct,
    output reg reg_write,
    output reg mem_to_reg,
    output reg mem_read,
    output reg mem_write,
    output reg branch,
    output reg alu_src,
    output reg [1:0] alu_op
);

    // Control signals are set based on the opcode of the instruction
    always @(*) begin

        // Default values so that no unwanted latches are inferred
        reg_write = 0; mem_to_reg = 0; mem_read = 0;
        mem_write = 0; branch = 0; alu_src = 0;
        alu_op = 2'b00;

        // Checking the opcode to identify the instruction
        case (opcode)

            // R-type instructions (ADD, SUB, AND, OR etc.)
            6'b000000: begin
                reg_write = 1;   // Result will be written to a register
                alu_op    = 2'b10; // ALU control will use funct to decide the operation
            end

            // LW instruction: Load a word from memory into a register
            6'b100011: begin
                reg_write = 1;  // Enable register write
                mem_to_reg = 1; // Select data from memory for write-back
                mem_read = 1;   // Enable memory read
                alu_src = 1;    // Use immediate as the second ALU input
                alu_op = 2'b00; // ALU performs addition to calculate address
            end

            // SW instruction: Store a register value into memory
            6'b101011: begin
                mem_write = 1;  // Enable memory write
                alu_src = 1;    // Use immediate for address calculation
                alu_op = 2'b00; // ALU performs addition for effective address
            end

            // BEQ instruction: Branch if the two registers are equal
            6'b000100: begin
                branch = 1;     // Enable branch decision logic
                alu_op = 2'b01; // ALU performs subtraction to compare registers
            end

            // ADDI instruction: Add an immediate value to a register
            6'b001000: begin
                reg_write = 1;  // Write ALU result into the destination register
                alu_src = 1;    // Select immediate as the second ALU input
                alu_op = 2'b00; // ALU performs addition
            end

        endcase
    end
endmodule
