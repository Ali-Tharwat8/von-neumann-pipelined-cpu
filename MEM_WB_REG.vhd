library IEEE;
  use IEEE.std_logic_1164.all;
  use IEEE.numeric_std.all;

entity MEM_WB_REG is
  port (
    clk                 : in  std_logic;
    MEM_WB_Write        : in  std_logic;

    ALU_RESULT_in       : in  std_logic_vector(31 downto 0);
    IN_in               : in  std_logic_vector(31 downto 0);
    MemoryRead_data_in  : in  std_logic_vector(31 downto 0);
    ReadData2_in        : in  std_logic_vector(31 downto 0);
    ReadAddress1_in     : in  std_logic_vector(2 downto 0);
    writeAddress_in     : in  std_logic_vector(2 downto 0);

    SPWrite_in          : in  std_logic;
    MemToReg_in         : in  std_logic_vector(1 downto 0);
    RegWrite_in         : in  std_logic;
    WriteOutput_in      : in  std_logic;
    IsSwap_in           : in  std_logic;

    debug_opcode_in     : in  std_logic_vector(4 downto 0);

    ALU_RESULT_out      : out std_logic_vector(31 downto 0);
    IN_out              : out std_logic_vector(31 downto 0);
    MemoryRead_data_out : out std_logic_vector(31 downto 0);
    ReadData2_out       : out std_logic_vector(31 downto 0);
    ReadAddress1_out    : out std_logic_vector(2 downto 0);
    writeAddress_out    : out std_logic_vector(2 downto 0);

    SPWrite_out         : out std_logic;
    MemToReg_out        : out std_logic_vector(1 downto 0);
    RegWrite_out        : out std_logic;
    WriteOutput_out     : out std_logic;
    IsSwap_out          : out std_logic;
    debug_opcode_out    : out std_logic_vector(4 downto 0)
  );
end entity;

architecture MEMWBReg of MEM_WB_REG is

  signal reg_ALU_RESULT, reg_IN, reg_MemoryRead_data, reg_ReadData2 : std_logic_vector(31 downto 0) := (others => '0');
  signal reg_ReadAddress1, reg_writeAddress                         : std_logic_vector(2 downto 0)  := "000";

  signal reg_SPWrite, reg_RegWrite, reg_WriteOutput, reg_IsSwap : std_logic                    := '0';
  signal reg_MemToReg                                           : std_logic_vector(1 downto 0) := "00";
  signal reg_debug_opcode                                       : std_logic_vector(4 downto 0) := "11011";

begin
  process (clk)
  begin
    if (rising_edge(clk)) then
      if (MEM_WB_Write = '1') then
        reg_ALU_RESULT <= ALU_RESULT_in;
        reg_IN <= IN_in;
        reg_MemoryRead_data <= MemoryRead_data_in;
        reg_ReadData2 <= ReadData2_in;
        reg_ReadAddress1 <= ReadAddress1_in;
        reg_writeAddress <= writeAddress_in;

        reg_SPWrite <= SPWrite_in;
        reg_MemToReg <= MemToReg_in;
        reg_RegWrite <= RegWrite_in;
        reg_WriteOutput <= WriteOutput_in;
        reg_IsSwap <= IsSwap_in;
        reg_debug_opcode <= debug_opcode_in;
      end if;
    end if;
  end process;

  ALU_RESULT_out      <= reg_ALU_RESULT;
  IN_out              <= reg_IN;
  MemoryRead_data_out <= reg_MemoryRead_data;
  ReadData2_out       <= reg_ReadData2;
  ReadAddress1_out    <= reg_ReadAddress1;
  writeAddress_out    <= reg_writeAddress;

  SPWrite_out      <= reg_SPWrite;
  MemToReg_out     <= reg_MemToReg;
  RegWrite_out     <= reg_RegWrite;
  WriteOutput_out  <= reg_WriteOutput;
  IsSwap_out       <= reg_IsSwap;
  debug_opcode_out <= reg_debug_opcode;

end architecture;
