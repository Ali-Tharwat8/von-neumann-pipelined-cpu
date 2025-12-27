library ieee;
  use ieee.std_logic_1164.all;

entity hazarddetection is
  port (
    reset               : in  std_logic;
    opcode              : in  std_logic_vector(4 downto 0);

    -- Structural Hazard Inputs
    EX_MEM_memory_write : in  std_logic;
    EX_MEM_memory_read  : in  std_logic;

    -- Load-Use Hazard Inputs
    ID_EX_memory_read   : in  std_logic;
    ID_EX_rt            : in  std_logic_vector(2 downto 0);
    IF_ID_rs            : in  std_logic_vector(2 downto 0);
    IF_ID_rt            : in  std_logic_vector(2 downto 0);

    -- Branch Related Inputs
    ID_EX_Branch_Taken  : in  std_logic;

    -- Special Stalls
    int_stall           : in  std_logic;
    swap_stall          : in  std_logic;
    hlt_stall           : in  std_logic;

    -- Outputs
    PC_Write            : out std_logic;
    IF_ID_Write         : out std_logic;
    ID_EX_Write         : out std_logic;
    EX_MEM_Write        : out std_logic;
    MEM_WB_Write        : out std_logic;
    memory_read_hazard  : out std_logic;
    memory_use_hazard   : out std_logic
  );
end entity;

architecture Behavioral of hazarddetection is
  constant ADD_OP  : std_logic_vector(4 downto 0) := "00000";
  constant SUB_OP  : std_logic_vector(4 downto 0) := "00001";
  constant AND_OP  : std_logic_vector(4 downto 0) := "00010";
  constant SWAP_OP : std_logic_vector(4 downto 0) := "00011";
  constant STD_OP  : std_logic_vector(4 downto 0) := "01001";
  constant NOT_OP  : std_logic_vector(4 downto 0) := "00100";
  constant INC_OP  : std_logic_vector(4 downto 0) := "00110";
  constant PUSH_OP : std_logic_vector(4 downto 0) := "01011";
  constant OUT_OP  : std_logic_vector(4 downto 0) := "01101";
  constant MOV_OP  : std_logic_vector(4 downto 0) := "00101";
  constant IADD_OP : std_logic_vector(4 downto 0) := "00111";
  constant LDD_OP  : std_logic_vector(4 downto 0) := "01000";

begin
  process (reset, opcode, EX_MEM_memory_write, EX_MEM_memory_read, ID_EX_memory_read, ID_EX_rt, IF_ID_rs, IF_ID_rt, int_stall, swap_stall, hlt_stall, ID_EX_Branch_Taken)
  begin
    ----------------------------------------------------------
    -- 1. DEFAULT STATE: EVERYTHING RUNS (Write = '1')
    ----------------------------------------------------------
    PC_Write <= '1';
    IF_ID_Write <= '1';
    ID_EX_Write <= '1';
    EX_MEM_Write <= '1';
    MEM_WB_Write <= '1';
    memory_read_hazard <= '0';
    memory_use_hazard <= '0';
    ----------------------------------------------------------
    -- 2. PRIORITY LOGIC (Sequential "Last Assignment Wins")
    ----------------------------------------------------------

    -- A. STRUCTURAL HAZARD (Memory Bus Busy)
    if (EX_MEM_memory_read = '1' or EX_MEM_memory_write = '1') then
      PC_Write <= '0';
      IF_ID_Write <= '0';
      if (ID_EX_Branch_Taken = '1') then
        ID_EX_Write <= '0';
      end if;
      memory_use_hazard <= '1';
    end if;

    -- B. HLT STALL
    if (hlt_stall = '1') then
      PC_Write <= '0';
      IF_ID_Write <= '0';
    end if;

    -- C. LOAD-USE HAZARD (Data Dependency)
    if (ID_EX_memory_read = '1') then
      -- GROUP 1: Read Both Rs & Rt
      if ((opcode = ADD_OP or opcode = SUB_OP or opcode = AND_OP or
             opcode = SWAP_OP or opcode = STD_OP) and
           (ID_EX_rt = IF_ID_rs or ID_EX_rt = IF_ID_rt)) then

        PC_Write <= '0';
        IF_ID_Write <= '0';
        memory_read_hazard <= '1';

        -- GROUP 2: Read Only Rt
      elsif ((opcode = NOT_OP or opcode = INC_OP or opcode = PUSH_OP or opcode = OUT_OP) and (ID_EX_rt = IF_ID_rt)) then

        PC_Write <= '0';
        IF_ID_Write <= '0';
        memory_read_hazard <= '1';

        -- GROUP 3: Read Only Rs
      elsif ((opcode = MOV_OP or opcode = IADD_OP or opcode = LDD_OP) and (ID_EX_rt = IF_ID_rs)) then

        PC_Write <= '0';
        IF_ID_Write <= '0';
        memory_read_hazard <= '1';
      end if;
    end if;

    -- D. INTERRUPT & SWAP (Control Stalls)
    if (int_stall = '1') then
      PC_Write <= '0';
      IF_ID_Write <= '0';
      ID_EX_Write <= '0';
      EX_MEM_Write <= '0';
      -- MEM_WB continues
    elsif (swap_stall = '1') then
      PC_Write <= '0';
      IF_ID_Write <= '0';
      ID_EX_Write <= '0';
      EX_MEM_Write <= '0';
      MEM_WB_Write <= '0';
    end if;

    -- F. RESET (Ultimate Override)
    -- To close everything until the reset it turned off
    if (falling_edge(reset)) then
      PC_Write <= '1';
      IF_ID_Write <= '1';
      ID_EX_Write <= '1';
      EX_MEM_Write <= '1';
      MEM_WB_Write <= '1';
      memory_read_hazard <= '0';
    end if;

  end process;
end architecture;
