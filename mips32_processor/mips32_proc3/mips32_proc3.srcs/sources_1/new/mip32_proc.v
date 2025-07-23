`timescale 1ns / 1ps

module mip32_proc (
    input  clk,
    input  reset
);

    // ---------------------------------------
    // 1) DECLARE ALL SIGNALS & WIRES
    // ---------------------------------------
    reg  [31:0] PC;
    wire [31:0] pc_plus4;
    wire [31:0] pc_next;

    // Instruction fetch
    wire [31:0] instruction;

    // IF/ID pipeline registers
    reg  [31:0] IF_ID_IR, IF_ID_NPC;

    // Register-read wires
    wire [4:0]  rs = IF_ID_IR[25:21];
    wire [4:0]  rt = IF_ID_IR[20:16];
    wire [4:0]  rd = IF_ID_IR[15:11];
    wire [31:0] reg_data1, reg_data2;

    // Control signals from CU
    wire        reg_write, mem_to_reg, mem_read,
                mem_write, branch, alu_src;
    wire [1:0]  alu_op;

    // ID/EX pipeline registers
    reg  [31:0] ID_EX_A, ID_EX_B, ID_EX_Imm, ID_EX_NPC;
    reg  [4:0]  ID_EX_rd;
    reg         ID_EX_reg_write, ID_EX_mem_to_reg,
                ID_EX_mem_read,  ID_EX_mem_write,
                ID_EX_branch,    ID_EX_alu_src;
    reg  [1:0]  ID_EX_alu_op;

    // ALU result wire
    wire [31:0] alu_result_wire;

    // EX/MEM pipeline registers
    reg  [31:0] EX_MEM_ALUOut, EX_MEM_B;
    reg  [4:0]  EX_MEM_rd;
    reg         EX_MEM_zero,
                EX_MEM_reg_write, EX_MEM_mem_to_reg,
                EX_MEM_mem_read,  EX_MEM_mem_write,
                EX_MEM_branch;

    // Data memory read wire
    wire [31:0] dm_read_data;

    // MEM/WB pipeline registers
    reg  [31:0] MEM_WB_LMD, MEM_WB_ALUOut;
    reg  [4:0]  MEM_WB_rd;
    reg         MEM_WB_reg_write, MEM_WB_mem_to_reg;

    // ---------------------------------------
    // 2) PC COMPUTATION
    // ---------------------------------------
    assign pc_plus4 = PC + 4;
    assign pc_next  = (EX_MEM_branch && EX_MEM_zero)
                      ? EX_MEM_ALUOut
                      : pc_plus4;

    // ---------------------------------------
    // 3) INSTANTIATE BLOCKS
    // ---------------------------------------
    instruction_memory IM (
        .addr       (PC),
        .instruction(instruction)
    );

    register_file RF (
        .clk       (clk),
        .reg_write (MEM_WB_reg_write),
        .rs1       (rs),
        .rs2       (rt),
        .rd        (MEM_WB_rd),
        .wd        (MEM_WB_mem_to_reg ? MEM_WB_LMD : MEM_WB_ALUOut),
        .rd1       (reg_data1),
        .rd2       (reg_data2)
    );

    control_unit CU (
        .opcode     (IF_ID_IR[31:26]),
        .funct      (IF_ID_IR[5:0]),
        .reg_write  (reg_write),
        .mem_to_reg (mem_to_reg),
        .mem_read   (mem_read),
        .mem_write  (mem_write),
        .branch     (branch),
        .alu_src    (alu_src),
        .alu_op     (alu_op)
    );

    alu ALU (
        .a        (ID_EX_A),
        .b        (ID_EX_alu_src ? ID_EX_Imm : ID_EX_B),
        .alu_op   ({ID_EX_alu_op, ID_EX_alu_src}),
        .result   (alu_result_wire)
    );

    data_memory DM (
        .clk        (clk),
        .mem_read   (EX_MEM_mem_read),
        .mem_write  (EX_MEM_mem_write),
        .addr       (EX_MEM_ALUOut),
        .write_data (EX_MEM_B),
        .read_data  (dm_read_data)
    );

    // ---------------------------------------
    // 4) PIPELINE LATCHES (with Full Reset)
    // ---------------------------------------

    // IF/ID + full pipeline reset
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // IF/ID
            PC        <= 0;
            IF_ID_IR  <= 0;
            IF_ID_NPC <= 0;
            // ID/EX
            ID_EX_A          <= 0;
            ID_EX_B          <= 0;
            ID_EX_Imm        <= 0;
            ID_EX_NPC        <= 0;
            ID_EX_rd         <= 0;
            ID_EX_reg_write  <= 0;
            ID_EX_mem_to_reg <= 0;
            ID_EX_mem_read   <= 0;
            ID_EX_mem_write  <= 0;
            ID_EX_branch     <= 0;
            ID_EX_alu_src    <= 0;
            ID_EX_alu_op     <= 0;
            // EX/MEM
            EX_MEM_ALUOut     <= 0;
            EX_MEM_B          <= 0;
            EX_MEM_zero       <= 0;
            EX_MEM_rd         <= 0;
            EX_MEM_reg_write  <= 0;
            EX_MEM_mem_to_reg <= 0;
            EX_MEM_mem_read   <= 0;
            EX_MEM_mem_write  <= 0;
            EX_MEM_branch     <= 0;
            // MEM/WB
            MEM_WB_LMD        <= 0;
            MEM_WB_ALUOut     <= 0;
            MEM_WB_rd         <= 0;
            MEM_WB_reg_write  <= 0;
            MEM_WB_mem_to_reg <= 0;
        end else begin
            // IF/ID normal update
            PC        <= pc_next;
            IF_ID_IR  <= instruction;
            IF_ID_NPC <= pc_plus4;
        end
    end

    // ID/EX
    always @(posedge clk) begin
        ID_EX_NPC        <= IF_ID_NPC;
        ID_EX_A          <= reg_data1;
        ID_EX_B          <= reg_data2;
        ID_EX_Imm        <= {{16{IF_ID_IR[15]}}, IF_ID_IR[15:0]};
        ID_EX_rd         <= rd;
        ID_EX_reg_write  <= reg_write;
        ID_EX_mem_to_reg <= mem_to_reg;
        ID_EX_mem_read   <= mem_read;
        ID_EX_mem_write  <= mem_write;
        ID_EX_branch     <= branch;
        ID_EX_alu_src    <= alu_src;
        ID_EX_alu_op     <= alu_op;
    end

    // EX/MEM
    always @(posedge clk) begin
        EX_MEM_ALUOut     <= alu_result_wire;
        EX_MEM_B          <= ID_EX_B;
        EX_MEM_zero       <= (alu_result_wire == 0);
        EX_MEM_rd         <= ID_EX_rd;
        EX_MEM_reg_write  <= ID_EX_reg_write;
        EX_MEM_mem_to_reg <= ID_EX_mem_to_reg;
        EX_MEM_mem_read   <= ID_EX_mem_read;
        EX_MEM_mem_write  <= ID_EX_mem_write;
        EX_MEM_branch     <= ID_EX_branch;
    end

    // MEM/WB
    always @(posedge clk) begin
        MEM_WB_LMD        <= dm_read_data;
        MEM_WB_ALUOut     <= EX_MEM_ALUOut;
        MEM_WB_rd         <= EX_MEM_rd;
        MEM_WB_reg_write  <= EX_MEM_reg_write;
        MEM_WB_mem_to_reg <= EX_MEM_mem_to_reg;
    end

endmodule
