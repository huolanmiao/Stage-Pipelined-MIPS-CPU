# IF
直接按照注释要求即可，需要决定取哪个PC，以及是否需要等待

# ID
- 将inst 的高 3 位与 3 个 0 位拼接成一个 6 位向量，按`top level opcodes`对指令进行分组匹配。例如，`case 6'h10` 进入整型算术/逻辑指令组
- 根据 inst[31:26] 进入具体运算组。例如，`case 6'h10` 是 `INTA_GRP`；`6'h11` 是 `INTL_GRP`
- inst[11:5] 决定具体指令。例如，`case 7'h00` 是 `ADDL_INST`
- 给每一个具体指令，确认其alu_func 信号的值

# EX
实现`sys_defs.vh`中定义的所有ALU功能，比较大小可以调用前面定义的`signed_lt`实现

# MEM
直接按照注释要求即可。当需要进行内存读，但是尚未接受并分配tag，即`Dmem2proc_tag == 0`，或者当前tag与等待的tag不符，即`Dmem2proc_tag != mem_waiting_tag`，需要stall；当进行内存写，但是`Dmem2proc_response == 0`时，也需要stall

# WB
直接按照注释要求即可。在这个阶段需要将条件跳转实际选择的分支PC写回，因此需要根据`mem_wb_take_branch`来选择写回的数据是`mem_wb_result`还是`mem_wb_NPC`

# 测试结果
![测试结果](./test.png)