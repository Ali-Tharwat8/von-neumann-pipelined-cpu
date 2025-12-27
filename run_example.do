-- NOTICE: only use this once you have started the simulation of the cpu instance

restart
delete wave *

-- Config
set include_ifid_signals 0
set include_idex_signals 1
set include_exmem_signals 0
set include_memwb_signals 1 
set include_control_signals 0
set include_flush_signals 0
set include_hazard_signals 1

-- Waves
add wave -divider "General Signals"
add wave sim:/cpu/clk 
add wave sim:/cpu/reset 
add wave -radix hex sim:/cpu/in_port 
add wave -radix hex sim:/cpu/out_port 
add wave -radix hex sim:/cpu/int_signal
add wave -divider "Stage Outputs"
add wave  sim:/cpu/debug_instruction_inst/fetch
add wave  sim:/cpu/debug_instruction_inst/decode
add wave  sim:/cpu/debug_instruction_inst/execute
add wave  sim:/cpu/debug_instruction_inst/memory
add wave  sim:/cpu/debug_instruction_inst/write_back
add wave -divider "Important Signals"
add wave   sim:/cpu/PC_Write
add wave -radix hex  sim:/cpu/pc_out
add wave -radix hex  sim:/cpu/take_branch_address
add wave -radix hex  sim:/cpu/EX_MEM_SpAddress
add wave -radix hex  sim:/cpu/sp_value

add wave -divider "Registers"
add wave -radix hex sim:/cpu/registerfile_inst/registers 
add wave -divider "Memory Signals"
add wave /cpu/memory_data
add wave /cpu/memory_address
add wave -divider "ALU Signals"
add wave -position insertpoint sim:/cpu/forwardingunit_inst/Forward1
add wave -position insertpoint sim:/cpu/forwardingunit_inst/Forward2
add wave -radix hex /cpu/ID_EX_Alu_Op1
add wave -radix hex /cpu/ID_EX_Alu_Op2
add wave -radix hex /cpu/ID_EX_alu_result
add wave /cpu/ID_EX_alu_flags
add wave /cpu/ID_EX_alu_sel
add wave /cpu/ReadData2_sel

if {$include_control_signals} {
    add wave -divider "Control Unit Signals"

    add wave /cpu/IsRetINT
    add wave /cpu/IsRTI
    add wave /cpu/CallOrINT
    add wave /cpu/AddressType
    add wave /cpu/MemoryRead
    add wave /cpu/MemoryWrite
    add wave /cpu/SPDir
    add wave /cpu/Jump
    add wave /cpu/BranchType
    add wave /cpu/FlagRestore
    add wave /cpu/INTindex
    add wave /cpu/ALUSource
    add wave /cpu/RegDst
    add wave /cpu/NeedsImmediate
    add wave /cpu/RemoveFreeze
    add wave /cpu/HltFreeze
    add wave /cpu/MemToReg
    add wave /cpu/RegWrite
    add wave /cpu/WriteOutput
    add wave /cpu/IsSwap
    add wave /cpu/SPWrite
    add wave /cpu/IsINT
    add wave /cpu/IsRet
}

# IF/ID Stage Signals
if {$include_ifid_signals} {
    add wave -divider "IF/ID Pipeline Register"
    
    add wave /cpu/IF_ID_PCUpdated
    add wave /cpu/IF_ID_SP
    add wave /cpu/IF_ID_Instruction
    add wave /cpu/IF_ID_IN
}

# ID/EX Stage Signals
if {$include_idex_signals} {
    add wave -divider "ID/EX Pipeline Register"
    
    add wave -divider "ID/EX Data Signals"
    add wave -radix decimal /cpu/ID_EX_alu_result
    add wave /cpu/ID_EX_alu_flags
    add wave /cpu/ID_EX_write_address
    add wave /cpu/ID_EX_alu_sel
    add wave /cpu/ID_EX_PCUpdated
    add wave /cpu/ID_EX_SP
    add wave /cpu/ID_EX_IN
    add wave -radix decimal  /cpu/ID_EX_ReadData1
    add wave -radix decimal /cpu/ID_EX_ReadData2
    add wave /cpu/ID_EX_Immediate
    add wave /cpu/ID_EX_Rs
    add wave /cpu/ID_EX_Rt
    add wave /cpu/ID_EX_Rd
    add wave /cpu/ID_EX_FuncCode
    
    add wave -divider "ID/EX Control Signals"
    add wave /cpu/ID_EX_IsRetINT
    add wave /cpu/ID_EX_IsRTI
    add wave /cpu/ID_EX_CallOrINT
    add wave /cpu/ID_EX_AddressType
    add wave /cpu/ID_EX_MemoryRead
    add wave /cpu/ID_EX_MemoryWrite
    add wave /cpu/ID_EX_SPDir
    add wave /cpu/ID_EX_SPWrite
    add wave /cpu/ID_EX_IsINT
    add wave /cpu/ID_EX_IsRet
    add wave /cpu/ID_EX_Jump
    add wave /cpu/ID_EX_BranchType
    add wave /cpu/ID_EX_FlagRestore
    add wave /cpu/ID_EX_INTindex
    add wave /cpu/ID_EX_ALUSource
    add wave /cpu/ID_EX_RegDst
    add wave /cpu/ID_EX_NeedsImmediate
    add wave /cpu/ID_EX_RemoveFreeze
    add wave /cpu/ID_EX_HltFreeze
    add wave /cpu/ID_EX_MemToReg
    add wave /cpu/ID_EX_RegWrite
    add wave /cpu/ID_EX_WriteOutput
    add wave /cpu/ID_EX_IsSwap
    add wave /cpu/ID_EX_Branch_Taken 
}

# EX/MEM Stage Signals
if {$include_exmem_signals} {
    add wave -divider "EX/MEM Pipeline Register"
    
    add wave -divider "EX/MEM Data Signals"
    add wave /cpu/EX_MEM_PCchosen
    add wave /cpu/EX_MEM_OLD_SP
    add wave /cpu/EX_MEM_IN
    add wave /cpu/EX_MEM_ALU_RESULT
    add wave /cpu/EX_MEM_ReadData2
    add wave /cpu/EX_MEM_Rs
    add wave /cpu/EX_MEM_writeAddress
    add wave /cpu/EX_MEM_INTindex
    
    add wave -divider "EX/MEM Control Signals"
    add wave /cpu/EX_MEM_IsRetINT
    add wave /cpu/EX_MEM_IsRTI
    add wave /cpu/EX_MEM_CallOrINT
    add wave /cpu/EX_MEM_AddressType
    add wave /cpu/EX_MEM_MemoryRead
    add wave /cpu/EX_MEM_MemoryWrite
    add wave /cpu/EX_MEM_SPDir
    add wave /cpu/EX_MEM_SPWrite
    add wave /cpu/EX_MEM_IsINT
    add wave /cpu/EX_MEM_IsRet
    add wave /cpu/EX_MEM_MemToReg
    add wave /cpu/EX_MEM_RegWrite
    add wave /cpu/EX_MEM_WriteOutput
    add wave /cpu/EX_MEM_IsSwap
}

# MEM/WB Stage Signals
if {$include_memwb_signals} {
    add wave -divider "MEM/WB Pipeline Register"
    
    add wave -divider "MEM/WB Data Signals"
    add wave /cpu/MEM_WB_ALU_RESULT
    add wave /cpu/MEM_WB_IN
    add wave /cpu/MEM_WB_MemoryRead_data
    add wave /cpu/MEM_WB_ReadData2
    add wave /cpu/MEM_WB_Rs
    add wave /cpu/MEM_WB_writeAddress
    
    add wave -divider "MEM/WB Control Signals"
    add wave /cpu/MEM_WB_SPWrite
    add wave /cpu/MEM_WB_MemToReg
    add wave /cpu/MEM_WB_RegWrite
    add wave /cpu/MEM_WB_WriteOutput
    add wave /cpu/MEM_WB_IsSwap
}

# Flush Unit Signals
if {$include_flush_signals} {
    add wave -position insertpoint sim:/cpu/flushingunit_inst/flush_if_stage
    add wave -position insertpoint sim:/cpu/flushingunit_inst/flush_id_stage
    add wave -position insertpoint sim:/cpu/flushingunit_inst/flush_ex_stage
}
# Hazard Unit Signals
if {$include_hazard_signals} {
     add wave -divider "Hazard Signals"
    add wave -position insertpoint sim:/cpu/hazarddetection_inst/PC_Write
    add wave -position insertpoint sim:/cpu/hazarddetection_inst/IF_ID_Write
    add wave -position insertpoint sim:/cpu/hazarddetection_inst/ID_EX_Write
    add wave -position insertpoint sim:/cpu/hazarddetection_inst/EX_MEM_Write
    add wave -position insertpoint sim:/cpu/hazarddetection_inst/MEM_WB_Write
}



-- Memory Loading
-- change the path to the appropriate path on your computer
mem load -i D:/Projects/arch-pipelined-cpu/scripts/out.mem /cpu/id_memory_inst/mem
mem load -i D:/Projects/arch-pipelined-cpu/scripts/reg.mem /cpu/registerfile_inst/registers

force -freeze sim:/cpu/int_signal 0 0

-- Force values
force -freeze sim:/cpu/in_port 32'h00000001 0
force -freeze sim:/cpu/clk 0 0, 1 {50 ps} -r 100

-- Reset first before beginning the simulation
force -freeze sim:/cpu/reset 1 0
run
force -freeze sim:/cpu/reset 0 0
run