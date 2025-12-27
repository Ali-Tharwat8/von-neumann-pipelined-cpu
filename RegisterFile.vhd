library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;

entity RegisterFile is
  port (
    clk          : in  STD_LOGIC;
    rst          : in  STD_LOGIC;
    write_enable : in  STD_LOGIC;

    -- Address Inputs (3 bits for 8 registers)
    read_addr_1  : in  STD_LOGIC_VECTOR(2 downto 0);
    read_addr_2  : in  STD_LOGIC_VECTOR(2 downto 0);
    write_addr   : in  STD_LOGIC_VECTOR(2 downto 0);

    -- Data Inputs/Outputs (32 bits)
    write_data   : in  STD_LOGIC_VECTOR(31 downto 0);
    read_data_1  : out STD_LOGIC_VECTOR(31 downto 0);
    read_data_2  : out STD_LOGIC_VECTOR(31 downto 0)
  );
end entity;

architecture Behavioral of RegisterFile is
  -- Define an array type: 8 registers x 32 bits
  type reg_array_type is array (0 to 7) of std_logic_vector(31 downto 0);

  -- Initialize registers to zero
  signal registers : reg_array_type := (others => (others => '0'));

begin

  -- READ PROCESS (Asynchronous / Combinational)
  -- Reading happens immediately, no clock needed.
  read_data_1 <= registers(to_integer(unsigned(read_addr_1)));
  read_data_2 <= registers(to_integer(unsigned(read_addr_2)));

  -- WRITE PROCESS (Synchronous / Clocked)
  process (clk, rst)
  begin
    if rst = '1' then
      registers <= (others => (others => '0'));

    elsif falling_edge(clk) then
      if write_enable = '1' then
        -- Write data to the selected register
        registers(to_integer(unsigned(write_addr))) <= write_data;
      end if;
    end if;
  end process;

end architecture;
