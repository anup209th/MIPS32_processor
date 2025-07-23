module data_memory(
    input clk,
    input mem_read,
    input mem_write,
    input [31:0] addr,
    input [31:0] write_data,
    output [31:0] read_data
);
    reg [31:0] dmem[0:1023];
    assign read_data = mem_read ? dmem[addr[11:2]] : 32'd0;

    always @(posedge clk) begin
        if (mem_write)
            dmem[addr[11:2]] <= write_data;
    end
endmodule
