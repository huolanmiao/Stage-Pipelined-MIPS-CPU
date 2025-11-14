/////////////////////////////////////////////////////////////////////////
//                                                                     //
//   Modulename :  if_stage.v                                          //
//                                                                     //
//  Description :  instruction fetch (IF) stage of the pipeline;       // 
//                 fetch instruction, compute next PC location, and    //
//                 send them down the pipeline.                        //
//                                                                     //
//                                                                     //
/////////////////////////////////////////////////////////////////////////

`timescale 1ns/100ps

module if_stage(// Inputs
                clock,
                reset,
                mem_wb_valid_inst,
                ex_mem_take_branch,
                ex_mem_target_pc,
                Imem2proc_data,
                Imem_valid,
                    
                // Outputs
                if_NPC_out,        // PC+4 of fetched instruction
                if_IR_out,         // fetched instruction out
                proc2Imem_addr,
                if_valid_inst_out  // when low, instruction is garbage
               );

  input         clock;              // system clock
  input         reset;              // system reset
  input         mem_wb_valid_inst;  // only go to next instruction when true
                                    // makes pipeline behave as single-cycle
  input         ex_mem_take_branch; // taken-branch signal
  input  [63:0] ex_mem_target_pc;   // target pc: use if take_branch is TRUE
  input  [63:0] Imem2proc_data;     // Data coming back from instruction-memory
  input         Imem_valid;

  output [63:0] proc2Imem_addr;     // Address sent to Instruction memory
  output [63:0] if_NPC_out;         // PC of instruction after fetched (PC+4).
  output [31:0] if_IR_out;          // fetched instruction
  output        if_valid_inst_out;

  reg    [63:0] PC_reg;               // PC we are currently fetching
  reg           ready_for_valid;

  wire   [63:0] PC_plus_4;
  wire   [63:0] next_PC;
  wire          PC_enable;
  wire          next_ready_for_valid;
   
  assign proc2Imem_addr = {PC_reg[63:3], 3'b0};

    // this mux is because the Imem gives us 64 bits not 32 bits
  assign if_IR_out = PC_reg[2] ? Imem2proc_data[63:32] : Imem2proc_data[31:0];

    // 在此处插入你的代码
    // 此处你需要完成以下信号的赋值(Tips: 全部都是通过组合逻辑实现)
    // 1. PC_plus_4: 下一个PC
    // 2. next_PC: 你需要根据是否发生branch来选择下一个PC
    // 3. PC_enable: 只有发生branch 或 输出的指令有效时(if_valid_inst_out==1)，才允许PC更新
    // 4. if_valid_inst_out: 指令有效信号, 只有获取指令的ready信号和Imem返回的valid信号都为1时，才允许输出有效指令
    // 5. if_NPC_out: PC of instruction after fetched (PC+4).
    // Insert your code below

  assign PC_plus_4 = PC_reg + 64'd4;
  assign next_PC = ex_mem_take_branch ? ex_mem_target_pc : PC_plus_4;
  assign PC_enable = ex_mem_take_branch | if_valid_inst_out;
  assign if_valid_inst_out = ready_for_valid & Imem_valid;
  assign if_NPC_out = PC_plus_4;

    // Insert your code above

  assign next_ready_for_valid = (ready_for_valid | mem_wb_valid_inst) & 
                                !if_valid_inst_out;

  // This register holds the PC value
  always @(posedge clock)
  begin
    if(reset)
      PC_reg <= `SD 0;       // initial PC value is 0
    else if(PC_enable)
      PC_reg <= `SD next_PC; // transition to next PC
  end  // always

    // This FF controls the stall signal that artificially forces
    // fetch to stall until the previous instruction has completed
  always @(posedge clock)
  begin
    if (reset)
      ready_for_valid <= `SD 1;  // must start with something
    else
      ready_for_valid <= `SD next_ready_for_valid;
  end
  
endmodule  // module if_stage
