library ieee;
use ieee.std_logic_1164.all;
entity inv_t is                                     -- technology model
  generic (tplh : time := 3 ns;                     -- low -> high delay
           tphl : time := 2 ns);                    -- high -> low delay
  port (a : in std_logic; y : out std_logic);
end entity;
architecture timing of inv_t is
begin
  y <= '1' after tplh when a = '0' else '0' after tphl;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;
entity gendelay is end entity;
architecture demo of gendelay is
  signal a, y_fast, y_slow : std_logic := '1';
begin
  u1: entity work.inv_t port map (a, y_fast);                    -- defaults
  u2: entity work.inv_t generic map (tplh => 7 ns, tphl => 4 ns) -- slower cell
        port map (a, y_slow);
  process
  begin
    wait for 20 ns;  a <= '0';  wait for 20 ns;  a <= '1';
    wait for 20 ns;  std.env.finish;
  end process;
  mon: process (y_fast, y_slow)
  begin
    write(output, to_string(now, ns) & ": y_fast = " & to_string(y_fast)
                  & "  y_slow = " & to_string(y_slow) & LF);
  end process;
end architecture;
