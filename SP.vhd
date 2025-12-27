
library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

entity SP is
  generic (
    WIDTH : integer := 32
  );
  port (
    clock     : in  std_logic;
    sp_enable : in  std_logic;
    new_sp    : in  std_logic_vector(WIDTH - 1 downto 0);
    sp_value  : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of SP is
  signal sp_q : std_logic_vector(WIDTH - 1 downto 0) := std_logic_vector(to_unsigned((2 ** 18) - 1, 32));
begin
  sp_value <= sp_q;

  process (clock)
  begin
    if falling_edge(clock) then
      if sp_enable = '1' then
        sp_q <= new_sp;
      else
        sp_q <= sp_q;
      end if;
    end if;
  end process;
end architecture;
