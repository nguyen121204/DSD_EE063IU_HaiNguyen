library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal a, b, c : std_logic;
  signal y_str, y_df, y_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.majority(structural)
        port map (a, b, c, y_str);
  u2: entity work.majority(dataflow)
        port map (a, b, c, y_df);
  u3: entity work.majority(behavioral)
        port map (a, b, c, y_beh);
  stim: process
    variable v   : std_logic_vector(2 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_y : std_logic;
  begin
    for n in 0 to 7 loop
      v := std_logic_vector(to_unsigned(n, 3));
      a <= v(2);  b <= v(1);  c <= v(0);
      wait for 10 ns;
      e_y := (a and b) or (b and c) or (c and a);
      ok := y_str = e_y
        and y_df = e_y
        and y_beh = e_y;
      write(output, "abc = " & to_string(v) & "  y = "
          & to_string(y_str) & to_string(y_df) & to_string(y_beh)
          & "  " & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 8 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
