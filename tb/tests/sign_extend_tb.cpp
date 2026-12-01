// TESTBENCH FOR sign_extend.sv MODULE 

#include "base_testbench.h"

const int Imm_I = 0;
const int Imm_U = 4;
const int Imm_S = 1;
const int Imm_B = 2;
const int Imm_J = 3;

class SignExtendTestbench : public BaseTestbench
{
protected:
    void initializeInputs() override
    {
        top->instr = 0;
        top->imm_src = 0;
    }

    void check(int instr, int imm_src, int ext_im)
    {
        top->instr = instr;
        top->imm_src = imm_src;
        top->eval();

        EXPECT_EQ(top->ext_im, ext_im);
    }
};

TEST_F(SignExtendTestbench, Imm_I) {
}