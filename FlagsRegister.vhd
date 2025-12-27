library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;

entity FlagsRegister is
  port (
    clk                : in  std_logic;
    EX_MEM_IsRTI       : in  std_logic;
    opcode             : in  std_logic_vector(4 downto 0);
    ID_EX_Branch_Taken : in  std_logic;
    alu_sel            : in  std_logic_vector(3 downto 0);
    alu_result         : in  std_logic_vector(32 downto 0);
    modify_flags       : in  std_logic;
    memory_flags       : in  std_logic_vector(2 downto 0); -- Z N C
    flags              : out std_logic_vector(2 downto 0)  -- C N Z
  );
end entity;

architecture arch of FlagsRegister is
  signal zero_flag     : std_logic := '0';
  signal negative_flag : std_logic := '0';
  signal carry_flag    : std_logic := '0';

  -- Mask to prevent branch logic right after RTI
  signal rti_mask : std_logic := '0';

  -- Opcode Constants
  constant JZ_OP : std_logic_vector(4 downto 0) := "01111";
  constant JN_OP : std_logic_vector(4 downto 0) := "10000";
  constant JC_OP : std_logic_vector(4 downto 0) := "10001";
begin

  process (clk, EX_MEM_IsRTI)
  begin
    --------------------------------------------------------------------------
    -- 1) Asynchronous RTI restore (highest priority)
    --------------------------------------------------------------------------
    if EX_MEM_IsRTI = '1' then
      zero_flag <= memory_flags(0);
      negative_flag <= memory_flags(1);
      carry_flag <= memory_flags(2);
      rti_mask <= '1'; -- block branch logic next edge

      --------------------------------------------------------------------------
      -- 2) Rising edge: branch consumption / clears
      --------------------------------------------------------------------------
    elsif rising_edge(clk) then
      -- clear RTI mask
      rti_mask <= '0';

      if rti_mask = '0' then
        if opcode = JZ_OP then
          zero_flag <= '0';
        elsif opcode = JN_OP then
          negative_flag <= '0';
        elsif opcode = JC_OP then
          carry_flag <= '0';
        end if;
      end if;

      --------------------------------------------------------------------------
      -- 3) Falling edge: ALU flag update
      --------------------------------------------------------------------------
    elsif falling_edge(clk) then
      if modify_flags = '1' then

        -- Zero
        if alu_result(31 downto 0) = x"00000000" then
          zero_flag <= '1';
        else
          zero_flag <= '0';
        end if;

        -- Negative
        negative_flag <= alu_result(31);

        -- Carry
        if alu_sel = "1000" then
          carry_flag <= '1';
        else
          carry_flag <= alu_result(32);
        end if;

      end if;
    end if;
  end process;

  -- Output: C N Z
  flags <= carry_flag & negative_flag & zero_flag;

end architecture;
