library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;

entity ALU is
  port (
    clk     : in  std_logic;
    A       : in  STD_LOGIC_VECTOR(31 downto 0); -- Operand 1 (Register)
    B       : in  STD_LOGIC_VECTOR(31 downto 0);
    ALU_Sel : in  STD_LOGIC_VECTOR(3 downto 0);  -- Operation Selector
    Result  : out STD_LOGIC_VECTOR(32 downto 0)  -- Result
  );
end entity;

architecture Behavioral of ALU is
  -- 33-bit signal to capture Carry (Overflow)
  signal result_temp : unsigned(32 downto 0);

  signal a_u : unsigned(32 downto 0);
  signal b_u : unsigned(32 downto 0);
begin

  -- Resize to 33 bits (zero padding MSB)
  a_u <= resize(unsigned(A), 33);
  b_u <= resize(unsigned(B), 33);

  process (ALU_Sel, a_u, b_u)
  begin
    result_temp <= (others => '0');

    case ALU_Sel is
      when "0000" => result_temp <= a_u; -- MOV A (Pass A)
      when "0001" => result_temp <= b_u; -- MOV B (Pass B / Immediate)
      when "0010" => result_temp <= a_u + b_u; -- ADD
      when "0011" => result_temp <= a_u - b_u; -- SUB
      when "0100" => result_temp <= a_u and b_u; -- AND
      when "0101" => result_temp <= not b_u; -- NOT
      when "0110" => result_temp <= b_u + 1; -- INC
      when "0111" => result_temp <= b_u - 1; -- DEC
      when "1000" => result_temp <= (others => '0'); -- SETC (Handled in flags)
      when others => result_temp <= (others => '0');
    end case;
  end process;

  -- Drive Result (lower 32 bits)
  Result <= std_logic_vector(result_temp);
end architecture;
