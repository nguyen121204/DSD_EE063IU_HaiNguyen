library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;
entity latch_demo is end entity;
architecture demo of latch_demo is
  signal en, d, q_bad, q_good : std_logic := '0';
begin
  bad: process (all)                -- missing else: q_bad keeps its value
  begin
    if en = '1' then q_bad <= d; end if;          -- => LATCH
  end process;
  good: process (all)
  begin
    if en = '1' then q_good <= d; else q_good <= '0'; end if;   -- combinational
  end process;
  process
  begin
    en <= '1'; d <= '1'; wait for 1 ns;
    en <= '0';           wait for 1 ns;
    write(output, "en = 0: q_bad = " & to_string(q_bad) &
                  " (remembered!)  q_good = " & to_string(q_good) & LF);
    wait;
  end process;
end architecture;
