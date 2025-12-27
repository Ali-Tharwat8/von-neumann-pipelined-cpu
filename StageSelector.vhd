
library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

entity StageSelector is
  port (
    clk      : in  std_logic;
    selector : in  std_logic;
    q        : out std_logic
  );
end entity;

architecture arch of StageSelector is
  signal in_reg : std_logic := '0';
begin
  process (clk)
  begin
    if (rising_edge(clk))
    then
      if (selector = '0')
      then
        in_reg <= '0';
      else
        in_reg <= not in_reg;
      end if;
    end if;
  end process;

  q <= in_reg;
end architecture;


