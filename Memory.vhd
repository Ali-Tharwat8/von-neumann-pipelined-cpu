library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

entity ID_Memory is
  generic (
    ADDR_WIDTH : integer := 18;
    DATA_WIDTH : integer := 32
  );
  port (
    clk          : in  std_logic;
    address_word : in  std_logic_vector(ADDR_WIDTH - 1 downto 0);
    write_enable : in  std_logic;
    write_data   : in  std_logic_vector(DATA_WIDTH - 1 downto 0);
    read_data    : out std_logic_vector(DATA_WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of ID_Memory is
  type ram_t is array (0 to (2 ** ADDR_WIDTH) - 1) of std_logic_vector(DATA_WIDTH - 1 downto 0);
  signal mem : ram_t;
begin
  read_data <= mem(to_integer(unsigned(address_word)));

  process (clk)
  begin
    if falling_edge(clk) then
      if write_enable = '1' then
        mem(to_integer(unsigned(address_word))) <= write_data;
      end if;
    end if;
  end process;

end architecture;
