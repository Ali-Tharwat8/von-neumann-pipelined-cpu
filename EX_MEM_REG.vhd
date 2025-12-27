library IEEE;
  use IEEE.std_logic_1164.all;
  use IEEE.numeric_std.all;

entity EX_MEM_REG is
  port (
    clk              : in  std_logic;
    EX_MEM_Write     : in  std_logic;
    EX_MEM_Flush     : in  std_logic;

    PCchosen_in      : in  std_logic_vector(31 downto 0);
    OLD_SP_in        : in  std_logic_vector(31 downto 0);
    IN_in            : in  std_logic_vector(31 downto 0);
    ALU_RESULT_in    : in  std_logic_vector(31 downto 0);
    ReadData2_in     : in  std_logic_vector(31 downto 0);

    ReadAddress1_in  : in  std_logic_vector(2 downto 0);
    writeAddress_in  : in  std_logic_vector(2 downto 0);
    INTindex_in      : in  std_logic_vector(1 downto 0);

    IsRetINT_in      : in  std_logic;
    IsRTI_in         : in  std_logic;
    CallOrINT_in     : in  std_logic;
    AddressType_in   : in  std_logic_vector(1 downto 0);
    MemoryRead_in    : in  std_logic;
    MemoryWrite_in   : in  std_logic;
    SPDir_in         : in  std_logic;
    SPWrite_in       : in  std_logic;
    IsINT_in         : in  std_logic;
    IsRet_in         : in  std_logic;
    MemToReg_in      : in  std_logic_vector(1 downto 0);
    RegWrite_in      : in  std_logic;
    WriteOutput_in   : in  std_logic;
    IsSwap_in        : in  std_logic;

    debug_opcode_in  : in  std_logic_vector(4 downto 0);
    flags_in         : in  std_logic_vector(2 downto 0);

    PCchosen_out     : out std_logic_vector(31 downto 0);
    OLD_SP_out       : out std_logic_vector(31 downto 0);
    IN_out           : out std_logic_vector(31 downto 0);
    ALU_RESULT_out   : out std_logic_vector(31 downto 0);
    ReadData2_out    : out std_logic_vector(31 downto 0);

    ReadAddress1_out : out std_logic_vector(2 downto 0);
    writeAddress_out : out std_logic_vector(2 downto 0);
    INTindex_out     : out std_logic_vector(1 downto 0);

    IsRetINT_out     : out std_logic;
    IsRTI_out        : out std_logic;
    CallOrINT_out    : out std_logic;
    AddressType_out  : out std_logic_vector(1 downto 0);
    MemoryRead_out   : out std_logic;
    MemoryWrite_out  : out std_logic;
    SPDir_out        : out std_logic;
    SPWrite_out      : out std_logic;
    IsINT_out        : out std_logic;
    IsRet_out        : out std_logic;
    MemToReg_out     : out std_logic_vector(1 downto 0);
    RegWrite_out     : out std_logic;
    WriteOutput_out  : out std_logic;
    IsSwap_out       : out std_logic;
    debug_opcode_out : out std_logic_vector(4 downto 0);
    flags_out        : out std_logic_vector(2 downto 0)
  );
end entity;

architecture EXMEMReg of EX_MEM_REG is
  signal reg_PCchosen, reg_OLD_SP, reg_IN, reg_ALU_RESULT, reg_ReadData2 : std_logic_vector(31 downto 0) := (others => '0');
  signal reg_INTindex_2                                                  : std_logic_vector(1 downto 0)  := "00";

  signal reg_ReadAddress1, reg_writeAddress : std_logic_vector(2 downto 0) := "000";

  signal reg_IsRetINT, reg_IsRTI, reg_CallOrINT, reg_MemoryRead, reg_MemoryWrite, reg_SPDir, reg_SPWrite, reg_IsINT, reg_IsRet, reg_RegWrite, reg_WriteOutput, reg_IsSwap : std_logic := '0';

  signal reg_AddressType, reg_MemToReg : std_logic_vector(1 downto 0) := "00";
  signal reg_debug_opcode              : std_logic_vector(4 downto 0) := "11011";
  signal reg_flags                     : std_logic_vector(2 downto 0) := "000";

begin
  process (clk)
  begin
    if (rising_edge(clk)) then
      if (EX_MEM_Flush = '1') then
        -- 3-bit signals
        reg_ReadAddress1 <= "000";
        reg_writeAddress <= "000";

        -- single-bit signals
        reg_IsRetINT <= '0';
        reg_IsRTI <= '0';
        reg_CallOrINT <= '0';
        reg_MemoryRead <= '0';
        reg_MemoryWrite <= '0';
        reg_SPDir <= '0';
        reg_SPWrite <= '0';
        reg_IsINT <= '0';
        reg_IsRet <= '0';
        reg_RegWrite <= '0';
        reg_WriteOutput <= '0';
        reg_IsSwap <= '0';

        -- Multi bit signals
        reg_AddressType <= "00";
        reg_MemToReg <= "00";
        reg_debug_opcode <= "11011";
        reg_flags <= "000";
      elsif (EX_MEM_Write = '1') then
        reg_PCchosen <= PCchosen_in;
        reg_OLD_SP <= OLD_SP_in;
        reg_IN <= IN_in;
        reg_ALU_RESULT <= ALU_RESULT_in;
        reg_ReadData2 <= ReadData2_in;
        reg_INTindex_2 <= INTindex_in;

        reg_ReadAddress1 <= ReadAddress1_in;
        reg_writeAddress <= writeAddress_in;

        reg_IsRetINT <= IsRetINT_in;
        reg_IsRTI <= IsRTI_in;
        reg_CallOrINT <= CallOrINT_in;
        reg_MemoryRead <= MemoryRead_in;
        reg_MemoryWrite <= MemoryWrite_in;
        reg_SPDir <= SPDir_in;
        reg_SPWrite <= SPWrite_in;
        reg_IsINT <= IsINT_in;
        reg_IsRet <= IsRet_in;
        reg_RegWrite <= RegWrite_in;
        reg_WriteOutput <= WriteOutput_in;
        reg_IsSwap <= IsSwap_in;

        reg_AddressType <= AddressType_in;
        reg_MemToReg <= MemToReg_in;
        reg_debug_opcode <= debug_opcode_in;
        reg_flags <= flags_in;
      end if;
    end if;
  end process;

  PCchosen_out   <= reg_PCchosen;
  OLD_SP_out     <= reg_OLD_SP;
  IN_out         <= reg_IN;
  ALU_RESULT_out <= reg_ALU_RESULT;
  ReadData2_out  <= reg_ReadData2;
  INTindex_out   <= reg_INTindex_2;

  ReadAddress1_out <= reg_ReadAddress1;
  writeAddress_out <= reg_writeAddress;

  IsRetINT_out     <= reg_IsRetINT;
  IsRTI_out        <= reg_IsRTI;
  CallOrINT_out    <= reg_CallOrINT;
  AddressType_out  <= reg_AddressType;
  MemoryRead_out   <= reg_MemoryRead;
  MemoryWrite_out  <= reg_MemoryWrite;
  SPDir_out        <= reg_SPDir;
  SPWrite_out      <= reg_SPWrite;
  IsINT_out        <= reg_IsINT;
  IsRet_out        <= reg_IsRet;
  MemToReg_out     <= reg_MemToReg;
  RegWrite_out     <= reg_RegWrite;
  WriteOutput_out  <= reg_WriteOutput;
  IsSwap_out       <= reg_IsSwap;
  debug_opcode_out <= reg_debug_opcode;
  flags_out        <= reg_flags;

end architecture;
