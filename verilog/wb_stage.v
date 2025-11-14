/////////////////////////////////////////////////////////////////////////
//                                                                     //
//   Modulename :  wb_stage.v                                          //
//                                                                     //
//  Description :   writeback (WB) stage of the pipeline;              //
//                  determine the destination register of the          //
//                  instruction and write the result to the register   //
//                  file (if not to the zero register), also reset the //
//                  NPC in the fetch stage to the correct next PC      //
//                  address.                                           // 
//                                                                     //
//                                                                     //
/////////////////////////////////////////////////////////////////////////

`timescale 1ns/100ps


module wb_stage(// Inputs
                clock,
                reset,
                mem_wb_NPC,
                mem_wb_result,
                mem_wb_take_branch,
                mem_wb_dest_reg_idx,
                mem_wb_valid_inst,
                
                // Outputs
                reg_wr_data_out,
                reg_wr_idx_out,
                reg_wr_en_out
               );

  input         clock;               // system clock
  input         reset;               // system reset
  input  [63:0] mem_wb_NPC;          // incoming instruction PC+4
  input  [63:0] mem_wb_result;       // incoming instruction result
  input         mem_wb_take_branch; 
  input   [4:0] mem_wb_dest_reg_idx; // dest index (ZERO_REG if no writeback)
  input         mem_wb_valid_inst;

  output [63:0] reg_wr_data_out;     // register writeback data
  output  [4:0] reg_wr_idx_out;      // register writeback index
  output        reg_wr_en_out;       // register writeback enable
                                     // Always enabled if valid inst
  wire   [63:0] result_mux;

  // 在此处插入你的代码
  // 你需要完成以下型号的赋值：
  // 1. result_mux: 如果发生了branch，需要将跳回的地址写入寄存器
  // 2. reg_wr_en_out
  // 3. reg_wr_idx_out
  // 4. reg_wr_data_out
  // Insert your code below

  assign result_mux = mem_wb_take_branch ? mem_wb_NPC : mem_wb_result;
  assign reg_wr_en_out = mem_wb_valid_inst & (mem_wb_dest_reg_idx != `ZERO_REG);
  assign reg_wr_idx_out = mem_wb_dest_reg_idx;
  assign reg_wr_data_out = result_mux;


  // Insert your code above

endmodule // module wb_stage

