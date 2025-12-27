library IEEE;
  use IEEE.std_logic_1164.all;
  use IEEE.numeric_std.all;

entity STD_PUSH_Forward_Unit is
  port (
    EX_MEM_Rd       : in  std_logic_vector(2 downto 0);
    EX_MEM_RegWrite : in  std_logic;
    MEM_WB_Rd       : in  std_logic_vector(2 downto 0);
    MEM_WB_RegWrite : in  std_logic;
    ID_EX_Rt        : in  std_logic_vector(2 downto 0);
    EX_MEM_Rs       : in  std_logic_vector(2 downto 0);
    MEM_WB_Rs       : in  std_logic_vector(2 downto 0);
    EX_MEM_IsSwap   : in  std_logic;
    MEM_WB_IsSwap   : in  std_logic;
    Special_Forward : out std_logic_vector(2 downto 0)
  );
end entity;

architecture stdPushUnit of STD_PUSH_Forward_Unit is
begin
  Special_Forward <= "001" when (EX_MEM_RegWrite = '1' and EX_MEM_Rd = ID_EX_Rt) else -- EX Forwarding
                     "011" when (EX_MEM_IsSwap = '1' and EX_MEM_Rs = ID_EX_Rt) else
                     "010" when (MEM_WB_RegWrite = '1' and MEM_WB_Rd = ID_EX_Rt) else -- Memory Forwarding (lower priority)
                     "100" when (MEM_WB_IsSwap = '1' and MEM_WB_Rs = ID_EX_Rt) else
                     "000";
end architecture;
