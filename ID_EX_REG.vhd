library IEEE;
  use IEEE.std_logic_1164.all;
  use IEEE.numeric_std.all;

entity ID_EX_REG is
  port (
    clk                : in  std_logic;
    ID_EX_Write        : in  std_logic;
    ID_EX_Flush        : in  std_logic;
    -- DATA INPUT
    PCchosen_in        : in  std_logic_vector(31 downto 0);
    SP_in              : in  std_logic_vector(31 downto 0);
    IN_in              : in  std_logic_vector(31 downto 0);
    ReadData2_in       : in  std_logic_vector(31 downto 0);
    ReadData1_in       : in  std_logic_vector(31 downto 0);
    Immediate_in       : in  std_logic_vector(31 downto 0);
    ReadAddress1       : in  std_logic_vector(2 downto 0);
    Rt                 : in  std_logic_vector(2 downto 0);
    Rd                 : in  std_logic_vector(2 downto 0);
    FuncCode           : in  std_logic_vector(4 downto 0);

    -- CONTROL UNIT 
    IsRetINT           : in  std_logic;
    IsRTI              : in  std_logic;
    CallOrINT          : in  std_logic;
    AddressType        : in  std_logic_vector(1 downto 0);
    MemoryRead         : in  std_logic;
    MemoryWrite        : in  std_logic;
    SPDir              : in  std_logic;
    SPWrite            : in  std_logic;
    IsINT              : in  std_logic;
    IsRet              : in  std_logic;
    Jump               : in  std_logic;
    BranchType         : in  std_logic_vector(1 downto 0);
    FlagRestore        : in  std_logic;
    INTindex           : in  std_logic_vector(1 downto 0);
    ALUSource          : in  std_logic_vector(1 downto 0);
    RegDst             : in  std_logic;
    NeedsImmediate     : in  std_logic;
    RemoveFreeze       : in  std_logic;
    HltFreeze          : in  std_logic;
    MemToReg           : in  std_logic_vector(1 downto 0);
    RegWrite           : in  std_logic;
    WriteOutput        : in  std_logic;
    IsSwap             : in  std_logic;

    -- DATA OUTPUT
    PCUpdated_out      : out std_logic_vector(31 downto 0);
    SP_out             : out std_logic_vector(31 downto 0);
    IN_out             : out std_logic_vector(31 downto 0);
    ReadData2_out      : out std_logic_vector(31 downto 0);
    ReadData1_out      : out std_logic_vector(31 downto 0);
    Immediate_out      : out std_logic_vector(31 downto 0);
    ReadAddress1_out   : out std_logic_vector(2 downto 0);
    Rt_out             : out std_logic_vector(2 downto 0);
    Rd_out             : out std_logic_vector(2 downto 0);
    FuncCode_out       : out std_logic_vector(4 downto 0);

    -- CONTROL OUTPUT
    IsRetINT_out       : out std_logic;
    IsRTI_out          : out std_logic;
    CallOrINT_out      : out std_logic;
    AddressType_out    : out std_logic_vector(1 downto 0);
    MemoryRead_out     : out std_logic;
    MemoryWrite_out    : out std_logic;
    SPDir_out          : out std_logic;
    SPWrite_out        : out std_logic;
    IsINT_out          : out std_logic;
    IsRet_out          : out std_logic;
    Jump_out           : out std_logic;
    BranchType_out     : out std_logic_vector(1 downto 0);
    FlagRestore_out    : out std_logic;
    INTindex_out       : out std_logic_vector(1 downto 0);
    ALUSource_out      : out std_logic_vector(1 downto 0);
    RegDst_out         : out std_logic;
    NeedsImmediate_out : out std_logic;
    RemoveFreeze_out   : out std_logic;
    HltFreeze_out      : out std_logic;
    MemToReg_out       : out std_logic_vector(1 downto 0);
    RegWrite_out       : out std_logic;
    WriteOutput_out    : out std_logic;
    IsSwap_out         : out std_logic
  );
end entity;

architecture IDEXReg of ID_EX_REG is

  -- data registers
  signal reg_PCUpdated, reg_SP, reg_IN, reg_ReadData1, reg_ReadData2, reg_Immediate : std_logic_vector(31 downto 0) := (others => '0');
  signal reg_ReadAddress1, reg_Rt, reg_Rd                                           : std_logic_vector(2 downto 0)  := "000";
  signal reg_FuncCode                                                               : std_logic_vector(4 downto 0)  := "11011";

  --    control one-bit 
  signal reg_IsRetINT, reg_IsRTI, reg_CallOrINT, reg_MemoryRead, reg_MemoryWrite, reg_SPDir, reg_SPWrite, reg_IsINT, reg_IsRet, reg_Jump, reg_FlagRestore, reg_RegDst, reg_NeedsImmediate, reg_RemoveFreeze, reg_HltFreeze, reg_RegWrite, reg_WriteOutput, reg_IsSwap : std_logic                    := '0';
  signal reg_ALUSource                                                                                                                                                                                                                                                : std_logic_vector(1 downto 0) := "00";

  -- control multi-bit
  signal reg_AddressType, reg_BranchType : std_logic_vector(1 downto 0) := "00";
  signal reg_INTindex                    : std_logic_vector(1 downto 0) := "00";
  signal reg_MemToReg                    : std_logic_vector(1 downto 0) := "00";

begin

  process (clk)
  begin
    if (rising_edge(clk)) then
      if (ID_EX_Flush = '1') then
        -- Single-bit signals
        reg_IsRetINT <= '0';
        reg_IsRTI <= '0';
        reg_CallOrINT <= '0';
        reg_MemoryRead <= '0';
        reg_MemoryWrite <= '0';
        reg_SPDir <= '0';
        reg_SPWrite <= '0';
        reg_IsINT <= '0';
        reg_IsRet <= '0';
        reg_Jump <= '0';
        reg_FlagRestore <= '0';
        reg_RegDst <= '0';
        reg_NeedsImmediate <= '0';
        reg_RemoveFreeze <= '0';
        reg_HltFreeze <= '0';
        reg_RegWrite <= '0';
        reg_WriteOutput <= '0';
        reg_IsSwap <= '0';

        -- Multi-bit signals
        reg_ALUSource <= "00";
        reg_AddressType <= "00";
        reg_BranchType <= "00";
        reg_INTindex <= "00";
        reg_MemToReg <= "00";
        reg_FuncCode <= "11011";
      elsif (ID_EX_Write = '1') then

        reg_PCUpdated <= PCchosen_in;
        reg_SP <= SP_in;
        reg_IN <= IN_in;
        reg_ReadData1 <= ReadData1_in;
        reg_ReadData2 <= ReadData2_in;
        reg_Immediate <= Immediate_in;

        reg_ReadAddress1 <= ReadAddress1;
        reg_Rt <= Rt;
        reg_Rd <= Rd;
        reg_FuncCode <= FuncCode;

        reg_IsRetINT <= IsRetINT;
        reg_IsRTI <= IsRTI;
        reg_CallOrINT <= CallOrINT;
        reg_MemoryRead <= MemoryRead;
        reg_MemoryWrite <= MemoryWrite;
        reg_SPDir <= SPDir;
        reg_SPWrite <= SPWrite;
        reg_IsINT <= IsINT;
        reg_IsRet <= IsRet;
        reg_Jump <= Jump;
        reg_FlagRestore <= FlagRestore;
        reg_ALUSource <= ALUSource;
        reg_RegDst <= RegDst;
        reg_NeedsImmediate <= NeedsImmediate;
        reg_RemoveFreeze <= RemoveFreeze;
        reg_HltFreeze <= HltFreeze;
        reg_RegWrite <= RegWrite;
        reg_WriteOutput <= WriteOutput;
        reg_IsSwap <= IsSwap;

        -- 
        reg_AddressType <= AddressType;
        reg_BranchType <= BranchType;
        reg_INTindex <= INTindex;
        reg_MemToReg <= MemToReg;
      end if;
    end if;
  end process;

  --    data output
  PCUpdated_out    <= reg_PCUpdated;
  SP_out           <= reg_SP;
  IN_out           <= reg_IN;
  ReadData1_out    <= reg_ReadData1;
  ReadData2_out    <= reg_ReadData2;
  Immediate_out    <= reg_Immediate;
  ReadAddress1_out <= reg_ReadAddress1;
  Rt_out           <= reg_Rt;
  Rd_out           <= reg_Rd;
  FuncCode_out     <= reg_FuncCode;

  -- control output
  IsRetINT_out       <= reg_IsRetINT;
  IsRTI_out          <= reg_IsRTI;
  CallOrINT_out      <= reg_CallOrINT;
  AddressType_out    <= reg_AddressType;
  MemoryRead_out     <= reg_MemoryRead;
  MemoryWrite_out    <= reg_MemoryWrite;
  SPDir_out          <= reg_SPDir;
  SPWrite_out        <= reg_SPWrite;
  IsINT_out          <= reg_IsINT;
  IsRet_out          <= reg_IsRet;
  Jump_out           <= reg_Jump;
  BranchType_out     <= reg_BranchType;
  FlagRestore_out    <= reg_FlagRestore;
  INTindex_out       <= reg_INTindex;
  ALUSource_out      <= reg_ALUSource;
  RegDst_out         <= reg_RegDst;
  NeedsImmediate_out <= reg_NeedsImmediate;
  RemoveFreeze_out   <= reg_RemoveFreeze;
  HltFreeze_out      <= reg_HltFreeze;
  MemToReg_out       <= reg_MemToReg;
  RegWrite_out       <= reg_RegWrite;
  WriteOutput_out    <= reg_WriteOutput;
  IsSwap_out         <= reg_IsSwap;

end architecture;
