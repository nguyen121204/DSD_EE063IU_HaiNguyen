-- ============================================================================
--  DSD Lab 2 - Experiment 6 (VHDL exercise) : BCD counter in VHDL
--  Drop-in replacement for the Verilog bcd_counter of Experiment 4.
--  Same ports, same behaviour: async active-low reset, synchronous clear,
--  counts 0..MAX when en = '1', co = en AND (q = MAX).
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bcd_counter_vhd is
  generic (MAX : natural := 9);
  port (clk   : in  std_logic;
        rst_n : in  std_logic;
        clr   : in  std_logic;
        en    : in  std_logic;
        q     : out std_logic_vector(3 downto 0);
        co    : out std_logic);
end entity bcd_counter_vhd;

architecture rtl of bcd_counter_vhd is
  signal cnt : unsigned(3 downto 0);
begin
  -- TODO: Clocked process: async reset (rst_n = '0'), then on rising_edge(clk): clr -> 0,
  --       else if en = '1' count with wrap at MAX.


  -- TODO: Drive the outputs: q from cnt, co = '1' when en = '1' and cnt = MAX.

end architecture rtl;
