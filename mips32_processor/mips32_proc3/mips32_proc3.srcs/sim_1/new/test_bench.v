module test_bench;

    reg clk;
    reg reset;

    mip32_proc dut (
        .clk(clk),
        .reset(reset)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        reset = 1;
        #20 reset = 0;
        #500;

        $display("==== MIPS32 Test Result ====");
        $display("$t1 (Reg[9])  = %d", dut.RF.rf[9]);
        $display("$t2 (Reg[10]) = %d", dut.RF.rf[10]);
        $display("$t0 (Reg[8])  = %d", dut.RF.rf[8]);
        $display("============================");

        $finish;
    end

endmodule
