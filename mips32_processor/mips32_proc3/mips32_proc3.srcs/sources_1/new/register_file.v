module register_file(
    input clk,
    input reg_write,
    input [4:0] rs1, rs2, rd,
    input [31:0] wd,
    output [31:0] rd1, rd2
);
    reg [31:0] rf[0:31];
    integer i;

    // Initialize all registers to 0
    initial begin
        for (i = 0; i < 32; i = i + 1) rf[i] = 32'd0;
    end

    // Read from the two selected registers (register 0 always returns 0)
    assign rd1 = (rs1 == 0) ? 32'd0 : rf[rs1];
    assign rd2 = (rs2 == 0) ? 32'd0 : rf[rs2];

    // Write at the positive edge of the clock
    always @(posedge clk) begin
        if (reg_write && rd != 0)
            rf[rd] <= wd;
    end
endmodule
