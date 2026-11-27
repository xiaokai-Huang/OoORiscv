`include "defines.vh"

`timescale 1ns / 1ps

// 转发单元
module Forwarding_Unit (
    // from RF
    // from ALU_0
    input [5:0] alu0_rf_raddr1_i,     // ALU_0 RF阶段读寄存器1地址
    input [5:0] alu0_rf_raddr2_i,     // ALU_0 RF阶段读寄存器2地址
    // from ALU_1
    input [5:0] alu1_rf_raddr1_i,     // ALU_1 RF阶段读寄存器1地址
    input [5:0] alu1_rf_raddr2_i,     // ALU_1 RF阶段读寄存器2地址
    // from mem
    input [5:0] mem_rf_raddr1_i,      // mem RF阶段读寄存器1地址
    input [5:0] mem_rf_raddr2_i,      // mem RF阶段读寄存器2地址
    // from branch
    input [5:0] branch_rf_raddr1_i,   // branch RF阶段读寄存器1地址
    input [5:0] branch_rf_raddr2_i,   // branch RF阶段读寄存器2地址
    `ifdef use_m_extension
    // from mul
    input [5:0] mul_rf_raddr1_i,       // mul RF阶段读寄存器1地址
    input [5:0] mul_rf_raddr2_i,       // mul RF阶段读寄存器2地址
    // from div
    input [5:0] div_rf_raddr1_i,       // div RF阶段读寄存器1地址
    input [5:0] div_rf_raddr2_i,       // div RF阶段读寄存器2地址
    `endif

    // from ex
    // from ALU_0
    input [5:0] alu0_exe_waddr_i,     // ALU_0 执行阶段写寄存器地址
    input [31:0] alu0_exe_wdata_i,     // ALU_0 执行阶段写寄存器数据
    // from ALU_1
    input [5:0] alu1_exe_waddr_i,     // ALU_1 执行阶段写寄存器地址
    input [31:0] alu1_exe_wdata_i,     // ALU_1 执行阶段写寄存器数据
    // from mem
    input [5:0] mem_exe_waddr_i,      // mem 执行阶段写寄存器地址
    input [31:0] mem_exe_wdata_i,      // mem 执行阶段写寄存器数据
    // `ifdef use_m_extension
    // // from mul
    // input [5:0] mul_exe_waddr_i,      // mul 执行阶段写寄存器地址
    // input [31:0] mul_exe_wdata_i,      // mul 执行阶段写寄存器数据
    // `endif

    // to RF
    // to ALU_0（只送 2 位 one-hot 选择，32 位转发数据由 alu0/1_exe_wdata 直连到 ALU_RF 选择）
    output reg [1:0] alu0_rs1_fwd_sel_o,           // ALU_0 rs1转发选择：01=ALU0, 10=ALU1, 00=不转发
    output reg [1:0] alu0_rs2_fwd_sel_o,           // ALU_0 rs2转发选择：01=ALU0, 10=ALU1, 00=不转发
    // to ALU_1（只送 2 位 one-hot 选择，32 位转发数据由 alu0/1_exe_wdata 直连到 ALU_RF 选择）
    output reg [1:0] alu1_rs1_fwd_sel_o,           // ALU_1 rs1转发选择：01=ALU0, 10=ALU1, 00=不转发
    output reg [1:0] alu1_rs2_fwd_sel_o,           // ALU_1 rs2转发选择：01=ALU0, 10=ALU1, 00=不转发
    // to mem（rs1/rs2 只送 2 位 one-hot 选择，32 位转发数据由 ALU 直连到 LSU）
    output reg [1:0] mem_rs1_fwd_sel_o,           // mem rs1转发选择：01=ALU0, 10=ALU1, 00=不转发
    output reg [1:0] mem_rs2_fwd_sel_o,           // mem rs2转发选择：01=ALU0, 10=ALU1, 00=不转发
    // to branch（只送 2 位 one-hot 选择，32 位数据由 br_rf 直连 ALU 结果选）
    output reg [1:0] branch_rs1_fwd_sel_o,        // branch rs1转发选择：01=ALU0, 10=ALU1, 00=不转发
    output reg [1:0] branch_rs2_fwd_sel_o         // branch rs2转发选择
    `ifdef use_m_extension
    // to mul
    ,
    output reg [1:0] mul_rs1_fwd_sel_o,           // mul rs1转发选择
    output reg [1:0] mul_rs2_fwd_sel_o,           // mul rs2转发选择
    // to div
    output reg [1:0] div_rs1_fwd_sel_o,           // div rs1转发选择
    output reg [1:0] div_rs2_fwd_sel_o            // div rs2转发选择
    `endif
);

// ALU0_rs1转发（只产生 2 位 one-hot 选择，32 位数据由 ALU_RF 直连 alu0/1_exe_wdata 选择）
always @(*) begin
    alu0_rs1_fwd_sel_o = 2'b00;
    if (alu0_rf_raddr1_i != 6'b0) begin
        if (alu0_rf_raddr1_i == alu0_exe_waddr_i) begin
            alu0_rs1_fwd_sel_o = 2'b01;
        end
        else if (alu0_rf_raddr1_i == alu1_exe_waddr_i) begin
            alu0_rs1_fwd_sel_o = 2'b10;
        end
    end 
end
// ALU0_rs2转发
always @(*) begin
    alu0_rs2_fwd_sel_o = 2'b00;
    if (alu0_rf_raddr2_i != 6'b0) begin
        if (alu0_rf_raddr2_i == alu0_exe_waddr_i) begin
            alu0_rs2_fwd_sel_o = 2'b01;
        end
        else if (alu0_rf_raddr2_i == alu1_exe_waddr_i) begin
            alu0_rs2_fwd_sel_o = 2'b10;
        end
    end 
end
// ALU1_rs1转发
always @(*) begin
    alu1_rs1_fwd_sel_o = 2'b00;
    if (alu1_rf_raddr1_i != 6'b0) begin
        if (alu1_rf_raddr1_i == alu0_exe_waddr_i) begin
            alu1_rs1_fwd_sel_o = 2'b01;
        end
        else if (alu1_rf_raddr1_i == alu1_exe_waddr_i) begin
            alu1_rs1_fwd_sel_o = 2'b10;
        end
    end 
end
// ALU1_rs2转发
always @(*) begin
    alu1_rs2_fwd_sel_o = 2'b00;
    if (alu1_rf_raddr2_i != 6'b0) begin
        if (alu1_rf_raddr2_i == alu0_exe_waddr_i) begin
            alu1_rs2_fwd_sel_o = 2'b01;
        end
        else if (alu1_rf_raddr2_i == alu1_exe_waddr_i) begin
            alu1_rs2_fwd_sel_o = 2'b10;
        end
    end 
end
// mem_rs1转发（只产生 2 位 one-hot 选择，不再搬运 32 位数据）
always @(*) begin
    mem_rs1_fwd_sel_o = 2'b00;
    if (mem_rf_raddr1_i != 6'b0) begin
        if (mem_rf_raddr1_i == alu0_exe_waddr_i) begin
            mem_rs1_fwd_sel_o = 2'b01;
        end
        else if (mem_rf_raddr1_i == alu1_exe_waddr_i) begin
            mem_rs1_fwd_sel_o = 2'b10;
        end
    end 
    else begin
        mem_rs1_fwd_sel_o = 2'b00;
    end
end
// mem_rs2转发（只产生 2 位 one-hot 选择，32 位数据由 LSU_RF 直连 alu0/1_exe_wdata 选择）
always @(*) begin
    mem_rs2_fwd_sel_o = 2'b00;
    if (mem_rf_raddr2_i != 6'b0) begin
        if (mem_rf_raddr2_i == alu0_exe_waddr_i) begin
            mem_rs2_fwd_sel_o = 2'b01;
        end
        else if (mem_rf_raddr2_i == alu1_exe_waddr_i) begin
            mem_rs2_fwd_sel_o = 2'b10;
        end
    end
end
// branch_rs1转发
always @(*) begin
    branch_rs1_fwd_sel_o = 2'b00;
    if (branch_rf_raddr1_i != 6'b0) begin
        if (branch_rf_raddr1_i == alu0_exe_waddr_i) begin
            branch_rs1_fwd_sel_o = 2'b01;
        end
        else if (branch_rf_raddr1_i == alu1_exe_waddr_i) begin
            branch_rs1_fwd_sel_o = 2'b10;
        end
    end
end
// branch_rs2转发
always @(*) begin
    branch_rs2_fwd_sel_o = 2'b00;
    if (branch_rf_raddr2_i != 6'b0) begin
        if (branch_rf_raddr2_i == alu0_exe_waddr_i) begin
            branch_rs2_fwd_sel_o = 2'b01;
        end
        else if (branch_rf_raddr2_i == alu1_exe_waddr_i) begin
            branch_rs2_fwd_sel_o = 2'b10;
        end
    end
end

`ifdef use_m_extension
// mul_rs1转发
always @(*) begin
    mul_rs1_fwd_sel_o = 2'b00;
    if (mul_rf_raddr1_i != 6'b0) begin
        if (mul_rf_raddr1_i == alu0_exe_waddr_i) begin
            mul_rs1_fwd_sel_o = 2'b01;
        end
        else if (mul_rf_raddr1_i == alu1_exe_waddr_i) begin
            mul_rs1_fwd_sel_o = 2'b10;
        end
    end
end
// mul_rs2转发
always @(*) begin
    mul_rs2_fwd_sel_o = 2'b00;
    if (mul_rf_raddr2_i != 6'b0) begin
        if (mul_rf_raddr2_i == alu0_exe_waddr_i) begin
            mul_rs2_fwd_sel_o = 2'b01;
        end
        else if (mul_rf_raddr2_i == alu1_exe_waddr_i) begin
            mul_rs2_fwd_sel_o = 2'b10;
        end
    end
end
// div_rs1转发
always @(*) begin
    div_rs1_fwd_sel_o = 2'b00;
    if (div_rf_raddr1_i != 6'b0) begin
        if (div_rf_raddr1_i == alu0_exe_waddr_i) begin
            div_rs1_fwd_sel_o = 2'b01;
        end
        else if (div_rf_raddr1_i == alu1_exe_waddr_i) begin
            div_rs1_fwd_sel_o = 2'b10;
        end
    end
end
// div_rs2转发
always @(*) begin
    div_rs2_fwd_sel_o = 2'b00;
    if (div_rf_raddr2_i != 6'b0) begin
        if (div_rf_raddr2_i == alu0_exe_waddr_i) begin
            div_rs2_fwd_sel_o = 2'b01;
        end
        else if (div_rf_raddr2_i == alu1_exe_waddr_i) begin
            div_rs2_fwd_sel_o = 2'b10;
        end
    end
end
`endif



endmodule