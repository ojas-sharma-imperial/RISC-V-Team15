// TESTBENCH FOR control.sv MODULE

#include "base_testbench.h"

unsigned int ticks = 0;

struct Instr {
    int opcode;
    int funct3;
};

// U-type
const Instr LUI   = {0x37, 0};
const Instr AUIPC = {0x17, 0};

// Jumps
const Instr JAL   = {0x6F, 0};
const Instr JALR  = {0x67, 0b000};

// Branches
const Instr BEQ   = {0x63, 0b000};
const Instr BNE   = {0x63, 0b001};
const Instr BLT   = {0x63, 0b100};
const Instr BGE   = {0x63, 0b101};
const Instr BLTU  = {0x63, 0b110};
const Instr BGEU  = {0x63, 0b111};

// Load and store (control ignores funct3, so one of each)
const Instr LW    = {0x03, 0b010};
const Instr SW    = {0x23, 0b010};

// ALU immediate (two values to check funct3 passes through)
const Instr ADDI  = {0x13, 0b000};
const Instr XORI  = {0x13, 0b100};

// ALU register
const Instr ADD   = {0x33, 0b000};
const Instr AND   = {0x33, 0b111};

// Invalid opcode, for the "nothing gets written" test
const Instr INVALID = {0x00, 0};
// Every output of control, in one place

struct ControlOut {
    int result_src, alu_src_1, alu_src_2, imm_src,
        alu_control, mem_wen, reg_wen, branch_D, jump_D;
};

class ControlTestbench : public BaseTestbench
{
protected:
    void initializeInputs() override
    {
        top->instruction = 0;
        top->funct3 = 0;
        top->funct7 = 0;
        top->rst = 0;
    }

    // Apply inputs, evaluate (combinational, no clock), check every output
    void check(Instr op, ControlOut exp)
    {
        top->instruction = op.opcode;
        top->funct3 = op.funct3;
        top->eval();

        EXPECT_EQ(top->result_src,  exp.result_src);
        EXPECT_EQ(top->alu_src_1,   exp.alu_src_1);
        EXPECT_EQ(top->alu_src_2,   exp.alu_src_2);
        EXPECT_EQ(top->imm_src,     exp.imm_src);
        EXPECT_EQ(top->alu_control, exp.alu_control);
        EXPECT_EQ(top->mem_wen,     exp.mem_wen);
        EXPECT_EQ(top->reg_wen,     exp.reg_wen);
        EXPECT_EQ(top->branch_D,    exp.branch_D);
        EXPECT_EQ(top->jump_D,      exp.jump_D);
    }
};

// U-type 
TEST_F(ControlTestbench, LUI)
{
    check(LUI, {0, 2, 1, 4, 0, 0, 1, 0, 0});
}

TEST_F(ControlTestbench, AUIPC)
{
    check(AUIPC, {0, 1, 1, 4, 0, 0, 1, 0, 0});
}

// Jumps 
TEST_F(ControlTestbench, JAL)
{
    check(JAL, {2, 0, 0, 3, 0, 0, 1, 0, 1});
}

TEST_F(ControlTestbench, JALR)
{
    check(JALR, {2, 0, 1, 0, 0, 0, 1, 0, 1});
}

TEST_F(ControlTestbench, BEQ_Decode)
{
    check(BEQ, {0, 0, 0, 2, 0, 0, 0, 1, 0});
}

TEST_F(ControlTestbench, BNE_Decode)
{
    check(BNE, {0, 0, 0, 2, 0, 0, 0, 1, 0});
}

TEST_F(ControlTestbench, BLT_Decode)
{
    check(BLT, {0, 0, 0, 2, 2, 0, 0, 1, 0});
}

TEST_F(ControlTestbench, BGE_Decode)
{
    check(BGE, {0, 0, 0, 2, 2, 0, 0, 1, 0});
}

TEST_F(ControlTestbench, BLTU_Decode)
{
    check(BLTU, {0, 0, 0, 2, 3, 0, 0, 1, 0});
}

TEST_F(ControlTestbench, BGEU_Decode)
{
    check(BGEU, {0, 0, 0, 2, 3, 0, 0, 1, 0});
}

// Load / store
TEST_F(ControlTestbench, LW)
{
    check(LW, {1, 0, 1, 0, 0, 0, 1, 0, 0});
}

TEST_F(ControlTestbench, SW)
{
    check(SW, {0, 0, 1, 1, 0, 1, 0, 0, 0});
}

// ALU immediate
TEST_F(ControlTestbench, ADDI)
{
    check(ADDI, {0, 0, 1, 0, 0, 0, 1, 0, 0});
}

TEST_F(ControlTestbench, XORI)
{
    check(XORI, {0, 0, 1, 0, 4, 0, 1, 0, 0});
}

// ALU register
TEST_F(ControlTestbench, ADD_REG)
{
    check(ADD, {0, 0, 0, 5, 0, 0, 1, 0, 0});
}

TEST_F(ControlTestbench, AND_REG)
{
    check(AND, {0, 0, 0, 5, 7, 0, 1, 0, 0});
}

// Invalid opcode: nothing should be written
TEST_F(ControlTestbench, INVALID)
{
    check(INVALID, {0, 0, 0, 7, 0, 0, 0, 0, 0});
}

// Reset blocks writes
TEST_F(ControlTestbench, ResetBlocksRegWrite)
{
    top->rst = 1;
    top->instruction = ADD.opcode;
    top->eval();
    EXPECT_EQ(top->reg_wen, 0);
    EXPECT_EQ(top->mem_wen, 0);
}

TEST_F(ControlTestbench, ResetBlocksMemWrite)
{
    top->rst = 1;
    top->instruction = SW.opcode;
    top->eval();
    EXPECT_EQ(top->reg_wen, 0);
    EXPECT_EQ(top->mem_wen, 0);
}

int main(int argc, char **argv)
{
    testing::InitGoogleTest(&argc, argv);
    return RUN_ALL_TESTS();
}