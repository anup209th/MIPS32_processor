module data_memory(
    input clk,
    input mem_read,
    input mem_write,
    input [31:0] addr,
    input [31:0] write_data,
    output [31:0] read_data
);

    // 1024 locations, each storing a 32-bit word
    reg [31:0] dmem[0:1023];

    // Read data from memory only when mem_read is enabled
    // addr[11:2] is used to select the word from memory
    assign read_data = mem_read ? dmem[addr[11:2]] : 32'd0;

    // Memory write operation takes place at the rising edge of the clock
    always @(posedge clk) begin

        // Write data into the selected memory location when mem_write is high
        if (mem_write)
            dmem[addr[11:2]] <= write_data;
    end

endmodule
