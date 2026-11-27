`include "defines.vh"

`timescale 1ns / 1ps

module ALU_EX (
    // from RF
    input inst_valid_i,                 // ALU指令有效标志
    input [5:0] rob_id_i,               // ALU ROB id
    input [7:0] mask_i,                 // ALU分支掩码
    input [3:0] subtype_i,              // ALU指令子类型
    input [31:0] op1_i,                 // ALU操作数1（RF阶段已选好，一定是rs1）
    input [31:0] op2_i,                 // ALU操作数2（RF阶段已选好：rs2 或 立即数）
    input [5:0] pwaddr_i,               // ALU物理寄存器写地址

    // from branch
    input jump_flag_i,                  // 跳转标志
    input [2:0] kill_mask_id_i,         // 分支掩码id

    // to wb
    output inst_valid_o,                 // ALU指令有效标志
    output [5:0] rob_id_o,               // ALU ROB id
    output [5:0] pwaddr_o,               // 物理寄存器写地址(同时传到forward_unit和issue阶段)
    output reg [31:0] reg_wdata_o        // 写寄存器数据(同时传到forward_unit)

);

// 冲刷逻辑
wire kill_mask = jump_flag_i && (mask_i != 8'b0);
assign inst_valid_o = inst_valid_i && !kill_mask; // 如果指令的掩码位被kill_mask覆盖，则无效
// 输出
assign rob_id_o = rob_id_i;
assign pwaddr_o = pwaddr_i;
// 1) 加减器：ADD/SUB/SLT/SLTU 共用一个33位加法器
wire is_sub = (subtype_i == `ALU_SUB) || (subtype_i == `ALU_SLT) || (subtype_i == `ALU_SLTU);
wire [32:0] addsub = {1'b0, op1_i} + ({1'b0, op2_i} ^ {33{is_sub}}) + {32'b0, is_sub};
// 无符号小于：减法时 bit32 为1表示没有借位，即 op1>=op2
wire alu_sltu = ~addsub[32];
// 有符号小于：符号不同时负数更小；符号相同则减法不溢出，直接看差的符号
wire alu_slt  = (op1_i[31] ^ op2_i[31]) ? op1_i[31] : addsub[31];

// 2) 移位器：SLL/SRL/SRA 共用一个5级桶形移位器
wire sh_left = (subtype_i == `ALU_SLL);
wire sh_sign = (subtype_i == `ALU_SRA);
wire [31:0] sh1 = op2_i[0] ? (sh_left ? (op1_i  << 1)  : (sh_sign ? ($signed(op1_i)  >>> 1)  : (op1_i  >> 1)))  : op1_i;
wire [31:0] sh2 = op2_i[1] ? (sh_left ? (sh1    << 2)  : (sh_sign ? ($signed(sh1)    >>> 2)  : (sh1    >> 2)))  : sh1;
wire [31:0] sh3 = op2_i[2] ? (sh_left ? (sh2    << 4)  : (sh_sign ? ($signed(sh2)    >>> 4)  : (sh2    >> 4)))  : sh2;
wire [31:0] sh4 = op2_i[3] ? (sh_left ? (sh3    << 8)  : (sh_sign ? ($signed(sh3)    >>> 8)  : (sh3    >> 8)))  : sh3;
wire [31:0] sh5 = op2_i[4] ? (sh_left ? (sh4    << 16) : (sh_sign ? ($signed(sh4)    >>> 16) : (sh4    >> 16))) : sh4;

// 3) 逻辑运算
wire [31:0] logic_res = (subtype_i == `ALU_AND) ? (op1_i & op2_i) :
                        (subtype_i == `ALU_OR)  ? (op1_i | op2_i) :
                                                  (op1_i ^ op2_i);

// 执行：4路结果最后选择
always @(*) begin
    case (subtype_i)
        `ALU_ADD,
        `ALU_SUB:   reg_wdata_o = addsub[31:0];
        `ALU_AND,
        `ALU_OR,
        `ALU_XOR:   reg_wdata_o = logic_res;
        `ALU_SLL,
        `ALU_SRL,
        `ALU_SRA:   reg_wdata_o = sh5;
        `ALU_SLT:   reg_wdata_o = {31'b0, alu_slt};
        `ALU_SLTU:  reg_wdata_o = {31'b0, alu_sltu};
        `ALU_LUI,
        `ALU_AUIPC: reg_wdata_o = op2_i;
        default:    reg_wdata_o = 32'b0;
    endcase
end




endmodule