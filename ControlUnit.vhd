library IEEE;
  use IEEE.std_logic_1164.all;
  use IEEE.numeric_std.all;

entity ControlUnit is
  port (OpCode         : in  std_logic_vector(4 downto 0);
        reset          : in  std_logic;
        -- MEMORY
        IsRetINT       : out std_logic;
        --  This seams to be the or of isRet and isINT signals
        IsRTI          : out std_logic;
        CallOrINT      : out std_logic;
        AddressType    : out std_logic_vector(1 downto 0);
        MemoryRead     : out std_logic;
        MemoryWrite    : out std_logic;
        SPDir          : out std_logic;
        IsINT          : out std_logic;
        IsRet          : out std_logic;

        -- Execute
        Jump           : out std_logic;
        BranchType     : out std_logic_vector(1 downto 0);
        FlagRestore    : out std_logic;
        INTindex       : out std_logic_vector(1 downto 0);
        ALUSource      : out std_logic_vector(1 downto 0);
        RegDst         : out std_logic;

        -- ALUOP:out std_logic;
        -- DECODE 
        NeedsImmediate : out std_logic;
        RemoveFreeze   : out std_logic;
        HltFreeze      : out std_logic;

        -- WriteBack
        SPWrite        : out std_logic;
        MemToReg       : out std_logic_vector(1 downto 0);
        RegWrite       : out std_logic;

        -- SPInc:out std_logic ;
        WriteOutput    : out std_logic;
        IsSwap         : out std_logic
       );
end entity;

architecture CU of ControlUnit is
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
  signal isINTSignal : std_logic;
  signal isRetSignal : std_logic;
begin

  RemoveFreeze <= reset;

  HltFreeze <= '1' when OpCode = HLT_OP else
               '0';

  Jump <= '1' when OpCode = "01111" or OpCode = "10000" or OpCode = "10001" or OpCode = "10010" or OpCode = "10011" else
          '0';
  -- IN CASE OF JMP , JZ ,JN ,JC, CALL 
  BranchType <= "00" when OpCode = JZ_OP else
                "01" when OpCode = JN_OP else
                "10" when OpCode = JC_OP else
                "11";
  -- BRANCHTYPE IS 11 FOR JC OR ANY OTHER INSTRUCTION THAT DOESN'T BRANCH
  FlagRestore <= '1' when OpCode = RTI_OP else
                 '0';

  NeedsImmediate <= '1' when OpCode = IADD_OP or OpCode = LDD_OP or OpCode = STD_OP or OpCode = LDM_OP or OpCode = JZ_OP or OpCode = JN_OP or OpCode = JC_OP or OpCode = JMP_OP or OpCode = CALL_OP else
                    '0';

  IsRTI <= '1' when OpCode = RTI_OP else
           '0';

  CallOrINT <= '1' when OpCode = INT_M1_OP or OpCode = INT_M2_OP or OpCode = INT_M3_OP or OpCode = CALL_OP else
               '0';

  AddressType <= "11" when OpCode = "11111"
    -- the control unit AddressType is never 11 (the intThing overrides it to 11 in case of int)
else
                 "01" when OpCode = PUSH_OP or OpCode = POP_OP or OpCode = CALL_OP or OpCode = RET_OP or OpCode = RTI_OP or OpCode = INT_M1_OP or OpCode = INT_M2_OP or OpCode = INT_M3_OP else
                 "10" when OpCode = LDD_OP or OpCode = STD_OP else
                 "00";
  -- THE DEFAULT VALUE IS 00 
  -- be careful when integrating with the intThing
  MemoryRead <= '1' when OpCode = LDD_OP or OpCode = STD_OP or OpCode = POP_OP else
                '0';

  MemoryWrite <= '1' when OpCode = STD_OP or OpCode = PUSH_OP or OpCode = CALL_OP or OpCode = INT_M1_OP or OpCode = INT_M2_OP or OpCode = INT_M3_OP else
                 '0';
  -- iNTURREUPTS ENABLES MEMORY READ AND MEMORY WRITE
  SPDir <= '0' when OpCode = PUSH_OP or OpCode = INT_M1_OP or OpCode = INT_M2_OP or OpCode = INT_M3_OP or OpCode = CALL_OP else
           '1';

  INTindex <= "01" when OpCode = INT_M1_OP else
              "10" when OpCode = INT_M2_OP else
              "11" when OpCode = INT_M3_OP else
              "00";

  ALUSource <= "01" when OpCode = IADD_OP or OpCode = LDD_OP or OpCode = STD_OP or OpCode = LDM_OP or OpCode = JMP_OP or OpCode = JZ_OP or OpCode = JC_OP or OpCode = JN_OP else
               "10" when OpCode = IN_OP else
               "00";
  -- INSTRUCTION THAT DOESN'T MATTER WHETHER THEY USE READ DATA2 OR IMM WILL USE READ DATA2
  RegDst <= '1' when OpCode = ADD_OP or OpCode = SUB_OP or OpCode = AND_OP or OpCode = IADD_OP else '0';

  -- ALUOP <='1' WHEN 
  MemToReg <= "01" when OpCode = IN_OP else
              "10" when OpCode = LDD_OP or OpCode = POP_OP else
              "00";
  -- DEFAULT BEHAVIOUR IS TO TAKE THE ALU_RESULT

  -- RegWrite<='0' WHEN OpCode=STD_OP OR OpCode=POP_OP OR OpCode=OUT_OP OR OpCode=JMP_OP OR OpCode=JC_OP OR OpCode=JZ_OP OR OpCode= JN_OP OR OpCode=CALL_OP OR OpCode=RTI_OP OR OpCode=INT_M1_OP OR OpCode=INT_M2_OP OR OpCode=INT_M3_OP OR OpCode=HLT_OP OR OpCode=SETC_OP OR OpCode=RET_OP OR OpCode=NOP_OP
  --             ELSE '1';
  RegWrite <= '1' when OpCode = ADD_OP or OpCode = SUB_OP or OpCode = AND_OP or OpCode = SWAP_OP or OpCode = NOT_OP or OpCode = MOV_OP or OpCode = INC_OP or OpCode = IADD_OP or OpCode = LDD_OP or OpCode = LDM_OP or OpCode = IN_OP or OpCode = POP_OP else
              '0';

  -- SPInc<='1'
  WriteOutput <= '1' when OpCode = OUT_OP else
                 '0';

  IsSwap <= '1' when OpCode = SWAP_OP else
            '0';

  SPWrite <= '1' when OpCode = PUSH_OP or OpCode = POP_OP or OpCode = CALL_OP or OpCode = RTI_OP or OpCode = RET_OP or OpCode = INT_M1_OP or OpCode = INT_M2_OP or OpCode = INT_M3_OP else
             '0';

  isINTSignal <= '1' when OpCode = INT_M1_OP or OpCode = INT_M2_OP or OpCode = INT_M3_OP else
                 '0';

  IsRetSignal <= '1' when OpCode = RET_OP or OpCode = RTI_OP else -- Added RTI here -AJ
                 '0';

  isINT    <= isINTSignal;
  isRet    <= isRetSignal;
  IsRetINT <= isINTSignal or isRetSignal;

end architecture;

