
library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

entity PC is
  generic (
    WIDTH : integer := 32
  );
  port (
    clock           : in  std_logic;
    reset           : in  std_logic;
    initial_address : in  std_logic_vector(31 downto 0);
    write_enable    : in  std_logic;
    write_data      : in  std_logic_vector(WIDTH - 1 downto 0);
    pc_value        : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of PC is
  signal pc_q : std_logic_vector(WIDTH - 1 downto 0) := (others => '0');
begin
  pc_value <= pc_q;

  process (clock, reset)
  begin
    if falling_edge(reset) then
      pc_q <= initial_address;
    elsif rising_edge(clock) then
      if write_enable = '1' then
        pc_q <= write_data;
      else
        pc_q <= pc_q;
      end if;
    end if;
  end process;
end architecture;
