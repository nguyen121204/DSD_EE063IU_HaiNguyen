library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;
entity sigvar is end entity;
architecture demo of sigvar is
  signal a, b : integer := 1;            -- two signals
  signal trig : bit := '0';
begin
  -- process 1: signals are updated only when the process suspends
  p_sig: process (trig)
  begin
    if trig = '1' then
      a <= a + 1;                        -- schedules a = 2
      b <= a + 1;                        -- still reads OLD a = 1 -> b = 2
    end if;
  end process;
  -- process 2: variables are updated immediately
  p_var: process (trig)
    variable x, y : integer := 1;
  begin
    if trig = '1' then
      x := x + 1;                        -- x = 2 now
      y := x + 1;                        -- reads NEW x -> y = 3
      write(output, "variables: x = " & integer'image(x) &
                    "  y = " & integer'image(y) & LF);
    end if;
  end process;
  stim: process
  begin
    trig <= '1';  wait for 1 ns;
    write(output, "signals:   a = " & integer'image(a) &
                  "  b = " & integer'image(b) & LF);
    wait;
  end process;
end architecture;
