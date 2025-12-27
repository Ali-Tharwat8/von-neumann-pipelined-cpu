
library ieee;
  use ieee.std_logic_1164.all;

entity ForwardingUnit is
  port (
    ID_EX_Rs            : in  std_logic_vector(2 downto 0);
    ID_EX_Rt            : in  std_logic_vector(2 downto 0);
    ID_EX_SPWrite       : in  std_logic;
    ID_EX_ALUSource     : in  std_logic_vector(1 downto 0);

    EX_MEM_RegWrite     : in  std_logic;
    EX_MEM_writeAddress : in  std_logic_vector(2 downto 0);
    EX_MEM_SPWrite      : in  std_logic;

    MEM_WB_RegWrite     : in  std_logic;
    MEM_WB_writeAddress : in  std_logic_vector(2 downto 0);
    MEM_WB_SPWrite      : in  std_logic;

    EX_MEM_IsSwap       : in  std_logic;
    EX_MEM_Rs           : in  std_logic_vector(2 downto 0);

    MEM_WB_IsSwap       : in  std_logic;
    MEM_WB_Rs           : in  std_logic_vector(2 downto 0);

    Forward1            : out std_logic_vector(2 downto 0);
    Forward2            : out std_logic_vector(2 downto 0)
  );
end entity;

architecture comb of ForwardingUnit is
  signal F1_ex_hit       : std_logic;
  signal F1_mem_hit      : std_logic;
  signal F1_swap_ex_hit  : std_logic;
  signal F1_swap_mem_hit : std_logic;
  signal F2_swap_ex_hit  : std_logic;
  signal F2_swap_mem_hit : std_logic;

  signal F2_ex_hit  : std_logic;
  signal F2_mem_hit : std_logic;

  signal F2_sp_alu : std_logic;
  signal F2_sp_mem : std_logic;
begin
  F1_ex_hit  <= '1' when (EX_MEM_RegWrite = '1' and EX_MEM_writeAddress = ID_EX_Rs) else '0';
  F1_mem_hit <= '1' when (MEM_WB_RegWrite = '1' and MEM_WB_writeAddress = ID_EX_Rs) else '0';

  F1_swap_ex_hit  <= '1' when (EX_MEM_IsSwap = '1' and EX_MEM_Rs = ID_EX_Rs) else '0';
  F1_swap_mem_hit <= '1' when (MEM_WB_IsSwap = '1' and MEM_WB_Rs = ID_EX_Rs) else '0';

  F2_ex_hit  <= '1' when (EX_MEM_RegWrite = '1' and EX_MEM_writeAddress = ID_EX_Rt and ID_EX_ALUSource = "00") else '0';
  F2_mem_hit <= '1' when (MEM_WB_RegWrite = '1' and MEM_WB_writeAddress = ID_EX_Rt and ID_EX_ALUSource = "00") else '0';

  F2_swap_ex_hit  <= '1' when (EX_MEM_IsSwap = '1' and EX_MEM_Rs = ID_EX_Rt and ID_EX_ALUSource = "00") else '0';
  F2_swap_mem_hit <= '1' when (MEM_WB_IsSwap = '1' and MEM_WB_Rs = ID_EX_Rt and ID_EX_ALUSource = "00") else '0';

  F2_sp_alu <= '1' when (EX_MEM_SPWrite = '1' and ID_EX_SPWrite = '1') else '0';
  F2_sp_mem <= '1' when (MEM_WB_SPWrite = '1' and ID_EX_SPWrite = '1') else '0';

  Forward1 <= "001" when (F1_ex_hit = '1') else
              "011" when (F1_swap_ex_hit = '1') else
              "010" when (F1_mem_hit = '1') else
              "100" when (F1_swap_mem_hit = '1') else
              "000";

  -- hope this ordering for the swap doesn't cause an issue
  Forward2 <= "001" when (F2_ex_hit = '1' and ID_EX_SPWrite = '0') else
              "010" when (F2_mem_hit = '1' and ID_EX_SPWrite = '0') else
              "011" when (F2_swap_ex_hit = '1' and ID_EX_SPWrite = '0') else
              "100" when (F2_swap_mem_hit = '1' and ID_EX_SPWrite = '0') else
              "101" when (F2_sp_alu = '1') else
              "110" when (F2_sp_mem = '1') else
              "000";
end architecture;
