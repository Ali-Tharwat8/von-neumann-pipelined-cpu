library IEEE;
  use IEEE.STD_LOGIC_1164.all;

entity ALU_Control is
  port (
    OpCode       : in  std_logic_vector(4 downto 0);
    ALU_Sel      : out std_logic_vector(3 downto 0);
    Modify_flags : out std_logic
  );
end entity;

architecture Behavioral of ALU_Control is
begin
  process (OpCode)
  begin
    -- Default: NOP / MOV A (0000)
    ALU_Sel <= "0000";
    Modify_flags <= '0';

    case OpCode is

      -- === ARITHMETIC & LOGIC ===
      when "00000" => -- ADD
        ALU_Sel <= "0010";
        Modify_flags <= '1';

      when "00001" => -- SUB
        ALU_Sel <= "0011";
        Modify_flags <= '1';

      when "00010" => -- AND
        ALU_Sel <= "0100";
        Modify_flags <= '1';

      when "00011" => -- SWAP
        ALU_Sel <= "0000";
        Modify_flags <= '0';

      when "00100" => -- NOT
        ALU_Sel <= "0101";
        Modify_flags <= '1';

      when "00101" => -- MOV
        ALU_Sel <= "0000";
        Modify_flags <= '0';

      when "00110" => -- INC
        ALU_Sel <= "0110";
        Modify_flags <= '1';

      when "00111" => -- IADD
        ALU_Sel <= "0010";
        Modify_flags <= '1';

      -- === MEMORY ADDRESSING ===
      when "01000" => -- LDD
        ALU_Sel <= "0010";
        Modify_flags <= '0';

      when "01001" => -- STD
        ALU_Sel <= "0010";
        Modify_flags <= '0';

      when "01010" => -- LDM
        ALU_Sel <= "0001";
        Modify_flags <= '0';

      -- === STACK OPERATIONS ===
      when "01011" => -- PUSH
        ALU_Sel <= "0111";
        Modify_flags <= '0';

      when "01100" => -- POP
        ALU_Sel <= "0110";
        Modify_flags <= '0';

      -- === I/O ===
      when "01101" => -- OUT
        ALU_Sel <= "0000";
        Modify_flags <= '0';

      when "01110" => -- IN
        ALU_Sel <= "0001";
        Modify_flags <= '0';

      -- === BRANCHING ===
      when "01111" => -- JZ
        ALU_Sel <= "0000";
        Modify_flags <= '0';

      when "10000" => -- JN
        ALU_Sel <= "0000";
        Modify_flags <= '0';

      when "10001" => -- JC
        ALU_Sel <= "0000";
        Modify_flags <= '0';

      when "10010" => -- JMP
        ALU_Sel <= "0000";
        Modify_flags <= '0';

      -- === SUBROUTINES & INTERRUPTS ===
      when "10011" => -- CALL
        ALU_Sel <= "0111";
        Modify_flags <= '0';

      when "10100" => -- RTI
        ALU_Sel <= "0110";
        Modify_flags <= '0';

      when "10101" => -- INT1
        ALU_Sel <= "0111";
        Modify_flags <= '0';

      when "10110" => -- INT2
        ALU_Sel <= "0111";
        Modify_flags <= '0';

      when "10111" => -- INT3
        ALU_Sel <= "0111";
        Modify_flags <= '0';

      -- === SPECIAL / FLAGS ===
      when "11000" => -- HLT
        ALU_Sel <= "0000";
        Modify_flags <= '0';

      when "11001" => -- SETC
        ALU_Sel <= "1000";
        Modify_flags <= '1';

      when "11010" => -- RET
        ALU_Sel <= "0110";
        Modify_flags <= '0';

      when "11011" => -- NOP
        ALU_Sel <= "0000";
        Modify_flags <= '0';

      when others =>
        ALU_Sel <= "0000";
        Modify_flags <= '0';

    end case;

  end process;
end architecture;
