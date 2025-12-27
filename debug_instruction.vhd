library ieee;
  use ieee.std_logic_1164.all;

entity debug_instruction is
  port (
    fetch_opcode      : in std_logic_vector(4 downto 0);
    decode_opcode     : in std_logic_vector(4 downto 0);
    execute_opcode    : in std_logic_vector(4 downto 0);
    memory_opcode     : in std_logic_vector(4 downto 0);
    write_back_opcode : in std_logic_vector(4 downto 0)
  );
end entity;

architecture arch of debug_instruction is
  constant ADD_OP    : std_logic_vector(4 downto 0) := "00000";
  constant SUB_OP    : std_logic_vector(4 downto 0) := "00001";
  constant AND_OP    : std_logic_vector(4 downto 0) := "00010";
  constant SWAP_OP   : std_logic_vector(4 downto 0) := "00011";
  constant NOT_OP    : std_logic_vector(4 downto 0) := "00100";
  constant MOV_OP    : std_logic_vector(4 downto 0) := "00101";
  constant INC_OP    : std_logic_vector(4 downto 0) := "00110";
  constant IADD_OP   : std_logic_vector(4 downto 0) := "00111";
  constant LDD_OP    : std_logic_vector(4 downto 0) := "01000";
  constant STD_OP    : std_logic_vector(4 downto 0) := "01001";
  constant LDM_OP    : std_logic_vector(4 downto 0) := "01010";
  constant PUSH_OP   : std_logic_vector(4 downto 0) := "01011";
  constant POP_OP    : std_logic_vector(4 downto 0) := "01100";
  constant OUT_OP    : std_logic_vector(4 downto 0) := "01101";
  constant IN_OP     : std_logic_vector(4 downto 0) := "01110";
  constant JZ_OP     : std_logic_vector(4 downto 0) := "01111";
  constant JN_OP     : std_logic_vector(4 downto 0) := "10000";
  constant JC_OP     : std_logic_vector(4 downto 0) := "10001";
  constant JMP_OP    : std_logic_vector(4 downto 0) := "10010";
  constant CALL_OP   : std_logic_vector(4 downto 0) := "10011";
  constant RTI_OP    : std_logic_vector(4 downto 0) := "10100";
  constant INT_M1_OP : std_logic_vector(4 downto 0) := "10111";
  constant INT_M2_OP : std_logic_vector(4 downto 0) := "10101";
  constant INT_M3_OP : std_logic_vector(4 downto 0) := "10110";
  constant HLT_OP    : std_logic_vector(4 downto 0) := "11000";
  constant SETC_OP   : std_logic_vector(4 downto 0) := "11001";
  constant RET_OP    : std_logic_vector(4 downto 0) := "11010";
  constant NOP_OP    : std_logic_vector(4 downto 0) := "11011";

  type instruction_type is (
      ADD_INST,
      SUB_INST,
      AND_INST,
      SWAP_INST,
      NOT_INST,
      MOV_INST,
      INC_INST,
      IADD_INST,
      LDD_INST,
      STD_INST,
      LDM_INST,
      PUSH_INST,
      POP_INST,
      OUT_INST,
      IN_INST,
      JZ_INST,
      JN_INST,
      JC_INST,
      JMP_INST,
      CALL_INST,
      RTI_INST,
      INT_M1_INST,
      INT_M2_INST,
      INT_M3_INST,
      HLT_INST,
      SETC_INST,
      RET_INST,
      NOP_INST
    );

  function opcode_to_instruction(opcode : std_logic_vector(4 downto 0))
    return instruction_type is
  begin
    case opcode is
      when ADD_OP => return ADD_INST;
      when SUB_OP => return SUB_INST;
      when AND_OP => return AND_INST;
      when SWAP_OP => return SWAP_INST;
      when NOT_OP => return NOT_INST;
      when MOV_OP => return MOV_INST;
      when INC_OP => return INC_INST;
      when IADD_OP => return IADD_INST;
      when LDD_OP => return LDD_INST;
      when STD_OP => return STD_INST;
      when LDM_OP => return LDM_INST;
      when PUSH_OP => return PUSH_INST;
      when POP_OP => return POP_INST;
      when OUT_OP => return OUT_INST;
      when IN_OP => return IN_INST;
      when JZ_OP => return JZ_INST;
      when JN_OP => return JN_INST;
      when JC_OP => return JC_INST;
      when JMP_OP => return JMP_INST;
      when CALL_OP => return CALL_INST;
      when RTI_OP => return RTI_INST;
      when INT_M1_OP => return INT_M1_INST;
      when INT_M2_OP => return INT_M2_INST;
      when INT_M3_OP => return INT_M3_INST;
      when HLT_OP => return HLT_INST;
      when SETC_OP => return SETC_INST;
      when RET_OP => return RET_INST;
      when NOP_OP => return NOP_INST;
      when others => return NOP_INST;
    end case;
  end function;

  signal fetch      : instruction_type := NOP_INST;
  signal decode     : instruction_type := NOP_INST;
  signal execute    : instruction_type := NOP_INST;
  signal memory     : instruction_type := NOP_INST;
  signal write_back : instruction_type := NOP_INST;
begin
  fetch      <= opcode_to_instruction(fetch_opcode);
  decode     <= opcode_to_instruction(decode_opcode);
  execute    <= opcode_to_instruction(execute_opcode);
  memory     <= opcode_to_instruction(memory_opcode);
  write_back <= opcode_to_instruction(write_back_opcode);
end architecture;
