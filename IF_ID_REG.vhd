
library IEEE;
  use IEEE.std_logic_1164.all;
  use IEEE.numeric_std.all;

  --NOTE:  Behaviour is that flush is sync with clk not async 

entity IF_ID_REG is
  port (
    clk             : in  std_logic;
    PCchosen_in     : in  std_logic_vector(31 downto 0);
    SP_in           : in  std_logic_vector(31 downto 0);
    Instruction_in  : in  std_logic_vector(31 downto 0);
    IN_in           : in  std_logic_vector(31 downto 0);

    IF_Flush        : in  std_logic;
    IF_ID_Write     : in  std_logic;

    PCUpdated_out   : out std_logic_vector(31 downto 0);
    SP_out          : out std_logic_vector(31 downto 0);
    Instruction_out : out std_logic_vector(31 downto 0);
    IN_out          : out std_logic_vector(31 downto 0)
  );
end entity;

architecture FDReg of IF_ID_REG is
  type storage32 is array (0 to 3) of std_logic_vector(31 downto 0);
  -- type storage1 is array(0 to 1)of std_logic;
  signal register32 : storage32 := (2 => ("11011000000000000000000000000000"), others => (others => '0'));
  -- signal register1:storage1:=(0=>'0',1=>'1');
  -- Flush is initially false and Write is initially 1

begin
  process (clk)
  begin
    if (rising_edge(clk)) then
      if (IF_Flush = '1') then
        -- INSERT NOP
        register32(2) <= ("11011000000000000000000000000000");
      elsif (IF_ID_Write = '1') then
        register32(2) <= Instruction_in;
        register32(0) <= PCchosen_in;
        register32(1) <= SP_in;
        register32(3) <= IN_in;
      end if;

    end if;
  end process;
  PCUpdated_out   <= register32(0);
  SP_out          <= register32(1);
  Instruction_out <= register32(2);
  IN_out          <= register32(3);
end architecture;
