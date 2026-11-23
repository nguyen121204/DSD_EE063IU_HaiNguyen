library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;
entity waits is end entity;
architecture demo of waits is
  signal clk : std_logic := '0';
  signal a, b, y1, y2 : std_logic := '0';
begin
  clk <= not clk after 5 ns;
  -- the two processes below are equivalent
  p1: process (a, b)               -- sensitivity list
  begin
    y1 <= a and b;
  end process;
  p2: process                      -- wait on at the END
  begin
    y2 <= a and b;
    wait on a, b;
  end process;
  stim: process
  begin
    wait until rising_edge(clk);   -- condition clause
    a <= '1';  b <= '1';
    wait for 2 ns;                 -- timeout clause
    write(output, to_string(now, ns) & ": y1 = " & to_string(y1)
                  & "  y2 = " & to_string(y2) & LF);
    wait on clk;                   -- sensitivity clause
    write(output, to_string(now, ns) & ": clk changed to " & to_string(clk) & LF);
    std.env.finish;
  end process;
end architecture;
