library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;            -- a testbench has no ports

architecture sim of tb is
  signal i0, i1, i2, i3, s1, s0 : std_logic;
  signal y_str, y_df, y_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.mux4(structural) port map (i0, i1, i2, i3, s1, s0, y_str);
  u2: entity work.mux4(dataflow) port map (i0, i1, i2, i3, s1, s0, y_df);
  u3: entity work.mux4(behavioral) port map (i0, i1, i2, i3, s1, s0, y_beh);
  stim: process
    variable v   : std_logic_vector(5 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    for n in 0 to 63 loop
      v := std_logic_vector(to_unsigned(n, 6));
      i0 <= v(5);  i1 <= v(4);  i2 <= v(3);  i3 <= v(2);  s1 <= v(1);  s0 <= v(0);
      wait for 10 ns;
      ok := (y_str = ((i0 and not s1 and not s0) or (i1 and not s1 and s0) or (i2 and s1 and not s0) or (i3 and s1 and s0))) and (y_df = ((i0 and not s1 and not s0) or (i1 and not s1 and s0) or (i2 and s1 and not s0) or (i3 and s1 and s0))) and (y_beh = ((i0 and not s1 and not s0) or (i1 and not s1 and s0) or (i2 and s1 and not s0) or (i3 and s1 and s0)));
      write(output, "inputs " & to_string(v) & " : " & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
