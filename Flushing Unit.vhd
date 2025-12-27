library ieee;
  use ieee.std_logic_1164.all;

entity FlushingUnit is
  port (
    reset                   : in  std_logic;
    memory_read_hazard      : in  std_logic;
    memory_use_hazard       : in  std_logic;
    need_immediate_redirect : in  std_logic;
    branch_jump_taken       : in  std_logic;
    take_memory_value       : in  std_logic;
    flush_if_stage          : out std_logic;
    flush_id_stage          : out std_logic;
    flush_ex_stage          : out std_logic
  );
end entity;

architecture comb of FlushingUnit is
begin
  flush_if_stage <= (need_immediate_redirect and not memory_use_hazard) or take_memory_value or (memory_use_hazard and not need_immediate_redirect) or reset;
  flush_id_stage <= take_memory_value or memory_read_hazard or (memory_use_hazard and need_immediate_redirect);
  flush_ex_stage <= take_memory_value or (branch_jump_taken and memory_use_hazard);
end architecture;
-- flush_if_stage <= branch_jump_taken or need_immediate_redirect or is_return_or_interrupt;
-- flush_id_stage <= is_return_or_interrupt or memory_read_hazard or memory_use_hazard;
-- flush_ex_stage <= is_return_or_interrupt;

