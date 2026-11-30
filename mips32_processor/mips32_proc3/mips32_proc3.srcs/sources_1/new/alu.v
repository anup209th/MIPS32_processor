module alu(
    input [31:0] a,
    input [31:0] b,
    input [2:0] alu_op, // To select different ALU Operation
    output reg [31:0] result
);
    always @(*) begin
        // Different ALU operations
        case (alu_op)
            3'b000: result = a + b; 
            3'b001: result = a - b; 
            3'b010: result = a & b; 
            3'b011: result = a | b;
            3'b100: result = (a < b) ? 32'd1 : 32'd0;
            default: result = 32'd0;
        endcase
    end
endmodule
