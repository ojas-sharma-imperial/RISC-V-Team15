#include "testbench.h"
#include <cstdlib>
#include <string>

#define CYCLES 10000

unsigned int ticks = 0;

class CpuTestbench : public Testbench
{
protected:
    /*
    void SetUp() override
    {
        Testbench::SetUp();
        initializeInputs();
        runReset();
    }
    */
    
    void initializeInputs() override
    {
        top->clk = 1;
        top->rst = 0;
    }

    void runReset()
    {
        top->rst = 1;
        for (int i = 0; i < 5; i++) { // 5 cycle reset
            runSimulation();
        }
        top->rst = 0;
    }

    void runProgram(const std::string &program, int expected)
{
    ASSERT_EQ(system(("./compile.sh asm/" + program).c_str()), 0);

    runReset();
    runSimulation(CYCLES);

    EXPECT_EQ(top->a0, expected);
    }
};

/*
TEST_F(CpuTestbench, RUN_100_CYCLES)
{
    for (int i=0; i<100; i++) {
        runSimulation();
    }
}
*/

/*
TEST_F(CpuTestbench, BaseProgramTest)
{
    bool success = false;
    system("./compile.sh asm/program.S");

    for (int i = 0; i < CYCLES; i++)
    {
        runSimulation(1);
        if (top->a0 == 254)
        {
            SUCCEED();
            success = true;
            break;
        }
    }
    if (!success)
    {
        FAIL() << "Counter did not reach 254";
    }
}
*/

TEST_F(CpuTestbench, BaseProgramTest)
{
    bool success = false;
    ASSERT_EQ(system("./compile.sh asm/program.S"), 0);

    runReset();
    for (int i = 0; i < CYCLES; i++)
    {
        runSimulation(1);
        if (top->a0 == 254)
        {
            SUCCEED();
            success = true;
            break;
        }
    }
    if (!success)
    {
        FAIL() << "Counter did not reach 254";
    }
}

TEST_F(CpuTestbench, TestAddiBne)
{
    runProgram("1_addi_bne.s", 254);
}

TEST_F(CpuTestbench, TestLiAdd)
{
    runProgram("2_li_add.s", 1000);
}

TEST_F(CpuTestbench, TestLbuSb)
{
    runProgram("3_lbu_sb.s", 300);
}

TEST_F(CpuTestbench, TestJalRet)
{
    runProgram("4_jal_ret.s", 53);
}

TEST_F(CpuTestbench, TestPdf)
{
    ASSERT_EQ(system("cp reference/gaussian.mem data.hex"), 0);
    ASSERT_EQ(system("./compile.sh asm/5_pdf.s"), 0);

    runReset();
    runSimulation(CYCLES * 100);

    EXPECT_EQ(top->a0, 15363);
    system("rm -f data.hex");
}

// Note this is how we are going to test your CPU. Do not worry about this for
// now, as it requires a lot more instructions to function
// TEST_F(CpuTestbench, Return5Test)
// {
//     system("./compile.sh c/return_5.c");
//     runSimulation(100);
//     EXPECT_EQ(top->a0, 5);
// }

int main(int argc, char **argv)
{
    testing::InitGoogleTest(&argc, argv);
    auto res = RUN_ALL_TESTS();
    return res;
}
