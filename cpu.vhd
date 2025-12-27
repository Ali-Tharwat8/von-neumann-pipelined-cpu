library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

entity cpu is
  port (
    clk        : in  std_logic;
    reset      : in  std_logic;
    int_signal : in  std_logic;
    in_port    : in  std_logic_vector(31 downto 0);
    out_port   : out std_logic_vector(31 downto 0)
  );
end entity;

architecture arch of cpu is
  -- ============================== Signals ==============================
  -- Control unit signals
  signal IsRetINT       : std_logic;
  signal IsRTI          : std_logic;
  signal CallOrINT      : std_logic;
  signal AddressType    : std_logic_vector(1 downto 0);
  signal MemoryRead     : std_logic;
  signal MemoryWrite    : std_logic;
  signal SPDir          : std_logic;
  signal Jump           : std_logic;
  signal BranchType     : std_logic_vector(1 downto 0);
  signal FlagRestore    : std_logic;
  signal INTindex       : std_logic_vector(1 downto 0);
  signal ALUSource      : std_logic_vector(1 downto 0);
  signal RegDst         : std_logic;
  signal NeedsImmediate : std_logic;
  signal RemoveFreeze   : std_logic;
  signal HltFreeze      : std_logic;
  signal MemToReg       : std_logic_vector(1 downto 0);
  signal RegWrite       : std_logic;
  signal WriteOutput    : std_logic;
  signal IsSwap         : std_logic;
  signal SPWrite        : std_logic;
  signal IsINT          : std_logic;
  signal IsRet          : std_logic;
  -- Fetch stage signals
  signal pc_inc, pc_out, pc_in   : std_logic_vector(31 downto 0);
  signal take_branch_address     : std_logic_vector(31 downto 0);
  signal memory_data             : std_logic_vector(31 downto 0);
  signal memory_address          : std_logic_vector(17 downto 0);
  signal memory_write_data       : std_logic_vector(31 downto 0);
  signal take_reset_address      : std_logic_vector(17 downto 0);
  signal sp_value                : std_logic_vector(31 downto 0);
  signal pc_chosen               : std_logic_vector(31 downto 0);
  signal take_hw_int_instruction : std_logic_vector(31 downto 0);
  -- Decode Stage signals
  signal IF_ID_Rs, IF_ID_Rt, IF_ID_Rd           : std_logic_vector(2 downto 0);
  signal IF_ID_ReadData1_in, IF_ID_ReadData2_in : std_logic_vector(31 downto 0);

  signal IF_ID_PCUpdated   : std_logic_vector(31 downto 0);
  signal IF_ID_SP          : std_logic_vector(31 downto 0);
  signal IF_ID_Instruction : std_logic_vector(31 downto 0);
  signal IF_ID_IN          : std_logic_vector(31 downto 0);
  -- Execute Stage signals
  signal ID_EX_alu_result       : std_logic_vector(32 downto 0);
  signal ID_EX_alu_flags        : std_logic_vector(2 downto 0);
  signal ID_EX_write_address    : std_logic_vector(2 downto 0);
  signal ID_EX_ALU_Source_Value : std_logic_vector(31 downto 0);
  signal ID_EX_ALU_Op1          : std_logic_vector(31 downto 0);
  signal ID_EX_ALU_Op2          : std_logic_vector(31 downto 0);
  signal ID_EX_TakeSpValue      : std_logic_vector(31 downto 0);
  signal ID_EX_Branch_Flag      : std_logic;
  signal ID_EX_Branch_Taken     : std_logic;
  signal ID_EX_Modify_flags     : std_logic;

  -- normal forwared
  signal ID_EX_alu_sel                  : std_logic_vector(3 downto 0);
  signal ID_EX_Forward1, ID_EX_Forward2 : std_logic_vector(2 downto 0);

  --  the STD glorious forward (0.0 Okay bruh -aj) 
  signal ReadData2_sel  : std_logic_vector(2 downto 0);
  signal RightReadData2 : std_logic_vector(31 downto 0);

  signal ID_EX_PCUpdated : std_logic_vector(31 downto 0);
  signal ID_EX_SP        : std_logic_vector(31 downto 0);
  signal ID_EX_IN        : std_logic_vector(31 downto 0);
  signal ID_EX_ReadData2 : std_logic_vector(31 downto 0);
  signal ID_EX_ReadData1 : std_logic_vector(31 downto 0);
  signal ID_EX_Immediate : std_logic_vector(31 downto 0);
  signal ID_EX_Rs        : std_logic_vector(2 downto 0);
  signal ID_EX_Rt        : std_logic_vector(2 downto 0);
  signal ID_EX_Rd        : std_logic_vector(2 downto 0);
  signal ID_EX_FuncCode  : std_logic_vector(4 downto 0);

  signal ID_EX_IsRetINT       : std_logic;
  signal ID_EX_IsRTI          : std_logic;
  signal ID_EX_CallOrINT      : std_logic;
  signal ID_EX_AddressType    : std_logic_vector(1 downto 0);
  signal ID_EX_MemoryRead     : std_logic;
  signal ID_EX_MemoryWrite    : std_logic;
  signal ID_EX_SPDir          : std_logic;
  signal ID_EX_SPWrite        : std_logic;
  signal ID_EX_IsINT          : std_logic;
  signal ID_EX_IsRet          : std_logic;
  signal ID_EX_Jump           : std_logic;
  signal ID_EX_BranchType     : std_logic_vector(1 downto 0);
  signal ID_EX_FlagRestore    : std_logic;
  signal ID_EX_INTindex       : std_logic_vector(1 downto 0);
  signal ID_EX_ALUSource      : std_logic_vector(1 downto 0);
  signal ID_EX_RegDst         : std_logic;
  signal ID_EX_NeedsImmediate : std_logic;
  signal ID_EX_RemoveFreeze   : std_logic;
  signal ID_EX_HltFreeze      : std_logic;
  signal ID_EX_MemToReg       : std_logic_vector(1 downto 0);
  signal ID_EX_RegWrite       : std_logic;
  signal ID_EX_WriteOutput    : std_logic;
  signal ID_EX_IsSwap         : std_logic;
  -- Memory Stage Signals
  signal EX_MEM_PCchosen      : std_logic_vector(31 downto 0);
  signal EX_MEM_FinalPCchosen : std_logic_vector(31 downto 0);
  signal EX_MEM_OLD_SP        : std_logic_vector(31 downto 0);
  signal EX_MEM_IN            : std_logic_vector(31 downto 0);
  signal EX_MEM_ALU_RESULT    : std_logic_vector(31 downto 0);
  signal EX_MEM_ReadData2     : std_logic_vector(31 downto 0);
  signal EX_MEM_SpAddress     : std_logic_vector(31 downto 0);
  signal EX_MEM_Rs            : std_logic_vector(2 downto 0);
  signal EX_MEM_writeAddress  : std_logic_vector(2 downto 0);
  signal EX_MEM_INTindex      : std_logic_vector(1 downto 0);

  signal EX_MEM_IsRetINT         : std_logic;
  signal EX_MEM_IsRTI            : std_logic;
  signal EX_MEM_CallOrINT        : std_logic;
  signal EX_MEM_AddressType      : std_logic_vector(1 downto 0);
  signal EX_MEM_FinalAddressType : std_logic_vector(1 downto 0);
  signal EX_MEM_MemoryRead       : std_logic;
  signal EX_MEM_MemoryWrite      : std_logic;
  signal EX_MEM_FinalMemoryWrite : std_logic;
  signal EX_MEM_SPDir            : std_logic;
  signal EX_MEM_SPWrite          : std_logic;
  signal EX_MEM_IsINT            : std_logic;
  signal EX_MEM_IsRet            : std_logic;
  signal EX_MEM_MemToReg         : std_logic_vector(1 downto 0);
  signal EX_MEM_RegWrite         : std_logic;
  signal EX_MEM_WriteOutput      : std_logic;
  signal EX_MEM_IsSwap           : std_logic;
  signal EX_MEM_debug_opcode     : std_logic_vector(4 downto 0);
  signal EX_MEM_flags            : std_logic_vector(2 downto 0);
  signal EX_MEM_StageSelector    : std_logic;
  signal EX_MEM_IsIntStall       : std_logic;
  signal EX_MEM_TakeMemoryValue  : std_logic;
  -- Writeback Stagle signals
  signal MEM_WB_ALU_RESULT      : std_logic_vector(31 downto 0);
  signal MEM_WB_IN              : std_logic_vector(31 downto 0);
  signal MEM_WB_MemoryRead_data : std_logic_vector(31 downto 0);
  signal MEM_WB_ReadData2       : std_logic_vector(31 downto 0);

  signal MEM_WB_Rs           : std_logic_vector(2 downto 0);
  signal MEM_WB_writeAddress : std_logic_vector(2 downto 0);

  signal MEM_WB_SPWrite             : std_logic;
  signal MEM_WB_MemToReg            : std_logic_vector(1 downto 0);
  signal MEM_WB_RegWrite            : std_logic;
  signal MEM_WB_WriteOutput         : std_logic;
  signal MEM_WB_IsSwap              : std_logic;
  signal MEM_WB_debug_opcode        : std_logic_vector(4 downto 0);
  signal RightWriteBack             : std_logic_vector(31 downto 0);
  signal MEM_WB_SwapAddressType     : std_logic;
  signal MEM_WB_SwapStall           : std_logic;
  signal MEM_WB_RegFileWriteAddress : std_logic_vector(2 downto 0);
  signal MEM_WB_RegFileWriteData    : std_logic_vector(31 downto 0);

  -- Flush Stage signals
  signal IF_Flush                : std_logic;
  signal ID_EX_Flush             : std_logic;
  signal EX_MEM_Flush            : std_logic;
  signal need_immediate_redirect : std_logic;

  -- Hazard Detection signals
  signal PC_Write           : std_logic;
  signal IF_ID_Write        : std_logic;
  signal ID_EX_Write        : std_logic;
  signal EX_MEM_Write       : std_logic;
  signal MEM_WB_Write       : std_logic;
  signal memory_read_hazard : std_logic;
  signal memory_use_hazard  : std_logic;

  -- Constants
  constant CALL_OP   : std_logic_vector(4 downto 0)  := "10011";
  constant INT_M1_OP : std_logic_vector(4 downto 0)  := "10111";
  constant HW_INT    : std_logic_vector(31 downto 0) := INT_M1_OP & (26 downto 0 => '0');
begin

  -- ============================== Units  ==================================
  std_push_forward_unit_inst: entity work.STD_PUSH_Forward_Unit
    port map (
      EX_MEM_Rd       => EX_MEM_writeAddress,
      EX_MEM_RegWrite => EX_MEM_RegWrite,
      MEM_WB_Rd       => MEM_WB_writeAddress,
      MEM_WB_RegWrite => MEM_WB_RegWrite,
      ID_EX_Rt        => ID_EX_write_address,
      EX_MEM_Rs       => EX_MEM_Rs,
      MEM_WB_Rs       => MEM_WB_Rs,
      EX_MEM_IsSwap   => EX_MEM_IsSwap,
      MEM_WB_IsSwap   => MEM_WB_IsSwap,
      Special_Forward => ReadData2_sel
    );
  controlunit_inst: entity work.ControlUnit
    port map (
      OpCode         => IF_ID_Instruction(31 downto 27),
      reset          => '0',
      IsRetINT       => IsRetINT,
      IsRTI          => IsRTI,
      CallOrINT      => CallOrINT,
      AddressType    => AddressType,
      MemoryRead     => MemoryRead,
      MemoryWrite    => MemoryWrite,
      SPDir          => SPDir,
      Jump           => Jump,
      BranchType     => BranchType,
      FlagRestore    => FlagRestore,
      INTindex       => INTindex,
      ALUSource      => ALUSource,
      RegDst         => RegDst,
      NeedsImmediate => NeedsImmediate,
      RemoveFreeze   => RemoveFreeze,
      HltFreeze      => HltFreeze,
      MemToReg       => MemToReg,
      RegWrite       => RegWrite,
      WriteOutput    => WriteOutput,
      IsSwap         => IsSwap,
      SPWrite        => SPWrite,
      IsINT          => IsINT,
      IsRet          => IsRet
    );

  debug_instruction_inst: entity work.debug_instruction
    port map (
      fetch_opcode      => memory_data(31 downto 27),
      decode_opcode     => IF_ID_Instruction(31 downto 27),
      execute_opcode    => ID_EX_FuncCode,
      memory_opcode     => EX_MEM_debug_opcode,
      write_back_opcode => MEM_WB_debug_opcode
    );
  forwardingunit_inst: entity work.ForwardingUnit
    port map (
      ID_EX_Rs            => ID_EX_Rs,
      ID_EX_Rt            => ID_EX_Rt,
      ID_EX_ALUSource     => ID_EX_ALUSource,
      ID_EX_SPWrite       => ID_EX_SPWrite,
      EX_MEM_RegWrite     => EX_MEM_RegWrite,
      EX_MEM_writeAddress => EX_MEM_writeAddress,
      EX_MEM_SPWrite      => EX_MEM_SPWrite,
      MEM_WB_RegWrite     => MEM_WB_RegWrite,
      MEM_WB_writeAddress => MEM_WB_writeAddress,
      MEM_WB_SPWrite      => MEM_WB_SPWrite,
      EX_MEM_IsSwap       => EX_MEM_IsSwap,
      EX_MEM_Rs           => EX_MEM_Rs,
      MEM_WB_IsSwap       => MEM_WB_IsSwap,
      MEM_WB_Rs           => MEM_WB_Rs,
      Forward1            => ID_EX_Forward1,
      Forward2            => ID_EX_Forward2
    );

  hazarddetection_inst: entity work.hazarddetection
    port map (
      reset               => reset,
      opcode              => IF_ID_Instruction(31 downto 27),
      EX_MEM_memory_write => EX_MEM_FinalMemoryWrite,
      EX_MEM_memory_read  => EX_MEM_MemoryRead,
      ID_EX_memory_read   => ID_EX_MemoryRead,
      ID_EX_Branch_Taken  => ID_EX_Branch_Taken,
      ID_EX_rt            => ID_EX_rt,
      IF_ID_rs            => IF_ID_rs,
      IF_ID_rt            => IF_ID_rt,
      int_stall           => EX_MEM_IsIntStall,
      swap_stall          => MEM_WB_SwapStall,
      hlt_stall           => HltFreeze,
      PC_Write            => PC_Write,
      IF_ID_Write         => IF_ID_Write,
      ID_EX_Write         => ID_EX_Write,
      EX_MEM_Write        => EX_MEM_Write,
      MEM_WB_Write        => MEM_WB_Write,
      memory_read_hazard  => memory_read_hazard,
      memory_use_hazard   => memory_use_hazard
    );

  need_immediate_redirect <= (NeedsImmediate);
  -- need_immediate_redirect <= (NeedsImmediate and not EX_MEM_MemoryRead and not EX_MEM_MemoryWrite);
  flushingunit_inst: entity work.FlushingUnit
    port map (
      reset                   => reset,
      memory_read_hazard      => memory_read_hazard,
      memory_use_hazard       => memory_use_hazard,
      need_immediate_redirect => need_immediate_redirect,
      take_memory_value       => EX_MEM_TakeMemoryValue,
      branch_jump_taken       => ID_EX_Branch_Taken,
      flush_if_stage          => IF_Flush,
      flush_id_stage          => ID_EX_Flush,
      flush_ex_stage          => EX_MEM_Flush
    );
  -- ============================== Fetch Stage ==============================
  pc_inc              <= std_logic_vector(unsigned(pc_out) + 1);
  take_branch_address <= memory_data when ID_EX_Branch_Taken = '1' else pc_inc;
  pc_in               <= memory_data when EX_MEM_TakeMemoryValue = '1' else take_branch_address;
  pc_inst: entity work.PC
    generic map (
      WIDTH => 32
    )
    port map (
      clock           => clk,
      reset           => reset,
      write_enable    => PC_Write,
      initial_address => memory_data,
      write_data      => pc_in,
      pc_value        => pc_out
    );

  sp_inst: entity work.SP
    generic map (
      WIDTH => 32
    )
    port map (
      clock     => clk,
      sp_enable => MEM_WB_SPWrite,
      new_sp    => MEM_WB_ALU_RESULT,
      sp_value  => sp_value
    );
  memory_address <= EX_MEM_SpAddress(17 downto 0)            when EX_MEM_FinalAddressType = "01" else
                    EX_MEM_ALU_RESULT(17 downto 0)           when EX_MEM_FinalAddressType = "10" else
                      (17 downto 2 => '0') & EX_MEM_INTindex when EX_MEM_FinalAddressType = "11" else
                    pc_out(17 downto 0);

  memory_write_data <= EX_MEM_FinalPCchosen when EX_MEM_CallOrINT = '1' else EX_MEM_ReadData2;

  take_reset_address <= (others => '0') when reset = '1' else memory_address;
  id_memory_inst: entity work.ID_Memory
    generic map (
      ADDR_WIDTH => 18,
      DATA_WIDTH => 32
    )
    port map (
      clk          => clk,
      address_word => take_reset_address,
      write_enable => EX_MEM_FinalMemoryWrite,
      write_data   => memory_write_data,
      read_data    => memory_data
    );

  pc_chosen <= std_logic_vector(unsigned(pc_inc) + 1) when memory_data(31 downto 27) = CALL_OP else
               pc_in                                  when int_signal = '1' else
               pc_inc;

  take_hw_int_instruction <= HW_INT when int_signal = '1' else memory_data;
  if_id_reg_inst: entity work.IF_ID_REG
    port map (
      clk             => clk,
      PCchosen_in     => pc_chosen,
      -- this isn't needed anymore
      SP_in           => (others => '0'),
      Instruction_in  => take_hw_int_instruction,
      IN_in           => in_port,
      IF_Flush        => IF_Flush,
      IF_ID_Write     => IF_ID_Write,

      PCUpdated_out   => IF_ID_PCUpdated,
      SP_out          => IF_ID_SP,
      Instruction_out => IF_ID_Instruction,
      IN_out          => IF_ID_IN
    );
  -- ============================== Decode Stage =============================
  IF_ID_Rs <= IF_ID_Instruction(26 downto 24);
  IF_ID_Rt <= IF_ID_Instruction(23 downto 21);
  IF_ID_Rd <= IF_ID_Instruction(20 downto 18);

  MEM_WB_RegFileWriteData    <= MEM_WB_ReadData2 when MEM_WB_SwapAddressType = '1' else RightWriteBack;
  MEM_WB_RegFileWriteAddress <= MEM_WB_Rs when MEM_WB_SwapAddressType = '1' else MEM_WB_writeAddress;

  registerfile_inst: entity work.RegisterFile
    port map (
      clk          => clk,
      rst          => '0',
      write_enable => MEM_WB_RegWrite,
      read_addr_1  => IF_ID_Rs,
      read_addr_2  => IF_ID_Rt,
      write_addr   => MEM_WB_RegFileWriteAddress,
      write_data   => MEM_WB_RegFileWriteData,
      read_data_1  => IF_ID_ReadData1_in,
      read_data_2  => IF_ID_ReadData2_in
    );

  id_ex_reg_inst: entity work.ID_EX_REG
    port map (
      clk                => clk,
      ID_EX_Write        => ID_EX_Write,
      ID_EX_Flush        => ID_EX_Flush,
      PCchosen_in        => IF_ID_PCUpdated,
      SP_in              => sp_value,
      IN_in              => IF_ID_IN,
      ReadData2_in       => IF_ID_ReadData2_in,
      ReadData1_in       => IF_ID_ReadData1_in,
      Immediate_in       => memory_data,
      ReadAddress1       => IF_ID_Rs,
      Rt                 => IF_ID_Rt,
      Rd                 => IF_ID_Rd,
      FuncCode           => IF_ID_Instruction(31 downto 27),

      IsRetINT           => IsRetINT,
      IsRTI              => IsRTI,
      CallOrINT          => CallOrINT,
      AddressType        => AddressType,
      MemoryRead         => MemoryRead,
      MemoryWrite        => MemoryWrite,
      SPDir              => SPDir,
      SPWrite            => SPWrite,
      IsINT              => IsINT,
      IsRet              => IsRet,
      Jump               => Jump,
      BranchType         => BranchType,
      FlagRestore        => FlagRestore,
      INTindex           => INTindex,
      ALUSource          => ALUSource,
      RegDst             => RegDst,
      NeedsImmediate     => NeedsImmediate,
      RemoveFreeze       => RemoveFreeze,
      HltFreeze          => HltFreeze,
      MemToReg           => MemToReg,
      RegWrite           => RegWrite,
      WriteOutput        => WriteOutput,
      IsSwap             => IsSwap,

      PCUpdated_out      => ID_EX_PCUpdated,
      SP_out             => ID_EX_SP,
      IN_out             => ID_EX_IN,
      ReadData2_out      => ID_EX_ReadData2,
      ReadData1_out      => ID_EX_ReadData1,
      Immediate_out      => ID_EX_Immediate,
      ReadAddress1_out   => ID_EX_Rs,
      Rt_out             => ID_EX_Rt,
      Rd_out             => ID_EX_Rd,
      FuncCode_out       => ID_EX_FuncCode,
      IsRetINT_out       => ID_EX_IsRetINT,
      IsRTI_out          => ID_EX_IsRTI,
      CallOrINT_out      => ID_EX_CallOrINT,
      AddressType_out    => ID_EX_AddressType,
      MemoryRead_out     => ID_EX_MemoryRead,
      MemoryWrite_out    => ID_EX_MemoryWrite,
      SPDir_out          => ID_EX_SPDir,
      SPWrite_out        => ID_EX_SPWrite,
      IsINT_out          => ID_EX_IsINT,
      IsRet_out          => ID_EX_IsRet,
      Jump_out           => ID_EX_Jump,
      BranchType_out     => ID_EX_BranchType,
      FlagRestore_out    => ID_EX_FlagRestore,
      INTindex_out       => ID_EX_INTindex,
      ALUSource_out      => ID_EX_ALUSource,
      RegDst_out         => ID_EX_RegDst,
      NeedsImmediate_out => ID_EX_NeedsImmediate,
      RemoveFreeze_out   => ID_EX_RemoveFreeze,
      HltFreeze_out      => ID_EX_HltFreeze,
      MemToReg_out       => ID_EX_MemToReg,
      RegWrite_out       => ID_EX_RegWrite,
      WriteOutput_out    => ID_EX_WriteOutput,
      IsSwap_out         => ID_EX_IsSwap
    );
  -- ============================== Execute Stage ============================
  ID_EX_write_address <= ID_EX_Rd when ID_EX_RegDst = '1' else ID_EX_Rt;
  alu_control_inst: entity work.ALU_Control
    port map (
      OpCode       => ID_EX_FuncCode,
      ALU_Sel      => ID_EX_alu_sel,
      Modify_flags => ID_EX_Modify_flags
    );

  ID_EX_TakeSpValue      <= ID_EX_SP when ID_EX_SPWrite = '1' else ID_EX_ReadData2;
  ID_EX_ALU_Source_Value <= ID_EX_Immediate when ID_EX_ALUSource = "01" else ID_EX_IN when ID_EX_ALUSource = "10" else ID_EX_TakeSpValue;

  ID_EX_ALU_Op1 <= EX_MEM_ALU_RESULT when ID_EX_Forward1 = "001" else
                   RightWriteBack    when ID_EX_Forward1 = "010" else
                   EX_MEM_ReadData2  when ID_EX_Forward1 = "011" else
                   MEM_WB_ReadData2  when ID_EX_Forward1 = "100" else
                   ID_EX_ReadData1;

  ID_EX_ALU_Op2 <= EX_MEM_ALU_RESULT when ID_EX_Forward2 = "001" else
                   RightWriteBack    when ID_EX_Forward2 = "010" else
                   EX_MEM_ReadData2  when ID_EX_Forward2 = "011" else
                   MEM_WB_ReadData2  when ID_EX_Forward2 = "100" else
                   EX_MEM_ALU_RESULT when ID_EX_Forward2 = "101" else
                   MEM_WB_ALU_RESULT when ID_EX_Forward2 = "110" else
                   ID_EX_ALU_Source_Value;

  --  STD_PUSH forwarding unit
  RightReadData2 <= EX_MEM_ALU_RESULT when ReadData2_sel = "001" else
                    RightWriteBack    when ReadData2_sel = "010" else
                    EX_MEM_ReadData2  when ReadData2_sel = "011" else
                    MEM_WB_ReadData2  when ReadData2_sel = "100" else
                    ID_EX_ReadData2;

  alu_inst: entity work.ALU
    port map (
      clk     => clk,
      A       => ID_EX_ALU_Op1,
      B       => ID_EX_ALU_Op2,
      ALU_Sel => ID_EX_alu_sel,
      Result  => ID_EX_alu_result
    );

  flagsregister_inst: entity work.FlagsRegister
    port map (
      clk                => clk,
      EX_MEM_IsRTI       => EX_MEM_IsRTI,
      opcode             => ID_EX_FuncCode,
      ID_EX_Branch_Taken => ID_EX_Branch_Taken,
      alu_sel            => ID_EX_alu_sel,
      alu_result         => ID_EX_alu_result,
      modify_flags       => ID_EX_Modify_flags,
      memory_flags       => memory_data(20 downto 18),
      flags              => ID_EX_alu_flags
    );

  ID_EX_Branch_Flag <= ID_EX_alu_flags(0) when BranchType = "00" else
                       ID_EX_alu_flags(1) when BranchType = "01" else
                       ID_EX_alu_flags(2) when BranchType = "10" else
                       '1';
  ID_EX_Branch_Taken <= Jump and ID_EX_Branch_Flag;
  ex_mem_reg_inst: entity work.EX_MEM_REG
    port map (
      clk              => clk,
      EX_MEM_Write     => EX_MEM_Write,
      EX_MEM_Flush     => EX_MEM_Flush,

      PCchosen_in      => ID_EX_PCUpdated,
      OLD_SP_in        => ID_EX_ALU_Op2,
      Flags_In         => ID_EX_alu_flags,
      IN_in            => ID_EX_IN,
      ALU_RESULT_in    => ID_EX_alu_result(31 downto 0),
      ReadData2_in     => RightReadData2,
      ReadAddress1_in  => ID_EX_Rs,
      writeAddress_in  => ID_EX_write_address,
      INTindex_in      => ID_EX_INTindex,
      IsRetINT_in      => ID_EX_IsRetINT,
      IsRTI_in         => ID_EX_IsRTI,
      CallOrINT_in     => ID_EX_CallOrINT,
      AddressType_in   => ID_EX_AddressType,
      MemoryRead_in    => ID_EX_MemoryRead,
      MemoryWrite_in   => ID_EX_MemoryWrite,
      SPDir_in         => ID_EX_SPDir,
      SPWrite_in       => ID_EX_SPWrite,
      IsINT_in         => ID_EX_IsINT,
      IsRet_in         => ID_EX_IsRet,
      MemToReg_in      => ID_EX_MemToReg,
      RegWrite_in      => ID_EX_RegWrite,
      WriteOutput_in   => ID_EX_WriteOutput,
      IsSwap_in        => ID_EX_IsSwap,
      debug_opcode_in  => ID_EX_FuncCode,
      PCchosen_out     => EX_MEM_PCchosen,
      OLD_SP_out       => EX_MEM_OLD_SP,
      IN_out           => EX_MEM_IN,
      ALU_RESULT_out   => EX_MEM_ALU_RESULT,
      ReadData2_out    => EX_MEM_ReadData2,
      ReadAddress1_out => EX_MEM_Rs,
      writeAddress_out => EX_MEM_writeAddress,
      INTindex_out     => EX_MEM_INTindex,
      IsRetINT_out     => EX_MEM_IsRetINT,
      IsRTI_out        => EX_MEM_IsRTI,
      CallOrINT_out    => EX_MEM_CallOrINT,
      AddressType_out  => EX_MEM_AddressType,
      MemoryRead_out   => EX_MEM_MemoryRead,
      MemoryWrite_out  => EX_MEM_MemoryWrite,
      SPDir_out        => EX_MEM_SPDir,
      SPWrite_out      => EX_MEM_SPWrite,
      IsINT_out        => EX_MEM_IsINT,
      IsRet_out        => EX_MEM_IsRet,
      MemToReg_out     => EX_MEM_MemToReg,
      RegWrite_out     => EX_MEM_RegWrite,
      WriteOutput_out  => EX_MEM_WriteOutput,
      IsSwap_out       => EX_MEM_IsSwap,
      debug_opcode_out => EX_MEM_debug_opcode,
      flags_out        => EX_MEM_flags
    );

  -- ============================== Memory Stage =============================
  EX_MEM_SpAddress        <= EX_MEM_ALU_RESULT when EX_MEM_SPDir = '1' else EX_MEM_OLD_SP;
  EX_MEM_FinalPCchosen    <= (31 downto 21 => '0') & (EX_MEM_Flags) & EX_MEM_PCchosen(17 downto 0) when EX_MEM_IsINT = '1' else EX_MEM_PCchosen;
  EX_MEM_FinalAddressType <= "11" when EX_MEM_StageSelector = '1' else EX_MEM_AddressType;
  EX_MEM_FinalMemoryWrite <= not EX_MEM_StageSelector and EX_MEM_MemoryWrite;
  EX_MEM_IsIntStall       <= EX_MEM_IsINT and not EX_MEM_StageSelector;
  EX_MEM_TakeMemoryValue  <= EX_MEM_IsRet or EX_MEM_StageSelector;

  stageselector_inst_memory: entity work.StageSelector
    port map (
      clk      => clk,
      selector => EX_MEM_IsINT,
      q        => EX_MEM_StageSelector
    );

  mem_wb_reg_inst: entity work.MEM_WB_REG
    port map (
      clk                 => clk,
      MEM_WB_Write        => MEM_WB_Write,
      ALU_RESULT_in       => EX_MEM_ALU_RESULT,
      IN_in               => EX_MEM_IN,
      MemoryRead_data_in  => memory_data,
      ReadData2_in        => EX_MEM_ReadData2,
      ReadAddress1_in     => EX_MEM_Rs,
      writeAddress_in     => EX_MEM_writeAddress,
      SPWrite_in          => EX_MEM_SPWrite,
      MemToReg_in         => EX_MEM_MemToReg,
      RegWrite_in         => EX_MEM_RegWrite,
      WriteOutput_in      => EX_MEM_WriteOutput,
      IsSwap_in           => EX_MEM_IsSwap,
      debug_opcode_in     => EX_MEM_debug_opcode,

      ALU_RESULT_out      => MEM_WB_ALU_RESULT,
      IN_out              => MEM_WB_IN,
      MemoryRead_data_out => MEM_WB_MemoryRead_data,
      ReadData2_out       => MEM_WB_ReadData2,
      ReadAddress1_out    => MEM_WB_Rs,
      writeAddress_out    => MEM_WB_writeAddress,
      SPWrite_out         => MEM_WB_SPWrite,
      MemToReg_out        => MEM_WB_MemToReg,
      RegWrite_out        => MEM_WB_RegWrite,
      WriteOutput_out     => MEM_WB_WriteOutput,
      IsSwap_out          => MEM_WB_IsSwap,
      debug_opcode_out    => MEM_WB_debug_opcode
    );
  -- ============================== Writeback Stage ==========================
  outregister_inst: entity work.OutRegister
    port map (
      clock        => clk,
      write_enable => MEM_WB_WriteOutput,
      write_data   => MEM_WB_ReadData2,
      out_value    => out_port
    );

  RightWriteBack <= MEM_WB_MemoryRead_data when MEM_WB_MemToReg = "10" else
                    MEM_WB_ALU_RESULT;

  stageselector_inst: entity work.StageSelector
    port map (
      clk      => clk,
      selector => MEM_WB_IsSwap,
      q        => MEM_WB_SwapAddressType
    );
  MEM_WB_SwapStall <= not MEM_WB_SwapAddressType and MEM_WB_IsSwap;
end architecture;
