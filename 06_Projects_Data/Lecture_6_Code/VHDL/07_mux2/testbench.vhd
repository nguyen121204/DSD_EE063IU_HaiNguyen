library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;            -- a testbench has no ports

architecture sim of tb is
  signal i0, i1, s : std_logic;
  signal y_str, y_df, y_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.mux2(structural) port map (i0, i1, s, y_str);
  u2: entity work.mux2(dataflow) port map (i0, i1, s, y_df);
  u3: entity work.mux2(behavioral) port map (i0, i1, s, y_beh);
  stim: process
    variable v   : std_logic_vector(2 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    for n in 0 to 7 loop
      v := std_logic_vector(to_unsigned(n, 3));
      i0 <= v(2);  i1 <= v(1);  s <= v(0);
      wait for 10 ns;
      ok := (y_str = ((i0 and not s) or (i1 and s))) and (y_df = ((i0 and not s) or (i1 and s))) and (y_beh = ((i0 and not s) or (i1 and s)));
      write(output, "inputs " & to_string(v) & " : " & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
