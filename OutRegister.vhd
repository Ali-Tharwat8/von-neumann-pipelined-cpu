library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

entity OutRegister is
  port (
    clock        : in  std_logic;
    write_enable : in  std_logic;
    write_data   : in  std_logic_vector(31 downto 0);
    out_value    : out std_logic_vector(31 downto 0)
  );
end entity;

architecture rtl of OutRegister is
  signal q : std_logic_vector(31 downto 0) := (others => '0');
begin
  out_value <= q;

  process (clock)
  begin
    if falling_edge(clock) then
      if write_enable = '1' then
        q <= write_data;
      else
        q <= q;
      end if;
    end if;
  end process;
end architecture;
