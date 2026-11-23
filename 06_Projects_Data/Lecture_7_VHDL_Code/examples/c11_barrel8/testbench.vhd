library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal d : std_logic_vector(7 downto 0);
  signal sh : std_logic_vector(2 downto 0);
  signal y_str, y_df, y_beh : std_logic_vector(7 downto 0);
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.barrel8(structural)
        port map (d, sh, y_str);
  u2: entity work.barrel8(dataflow)
        port map (d, sh, y_df);
  u3: entity work.barrel8(behavioral)
        port map (d, sh, y_beh);
  stim: process
    variable v   : std_logic_vector(10 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_y : std_logic_vector(7 downto 0);
  begin
    for n in 0 to 2047 loop
      v := std_logic_vector(to_unsigned(n, 11));
      d <= v(10 downto 3);  sh <= v(2 downto 0);
      wait for 10 ns;
      e_y := std_logic_vector(rotate_left(unsigned(d),
          to_integer(unsigned(sh))));
      ok := y_str = e_y
        and y_df = e_y
        and y_beh = e_y;
      if n = 1200 or n = 1201 or n = 1202 or n = 1203 or n = 1204
          or n = 1205 or n = 1206 or n = 1207 or not ok then
        write(output, "d = " & to_string(d) & "  sh = "
            & integer'image(to_integer(unsigned(sh))) & "  y = "
            & to_string(y_str) & "  " & pass_fail(ok) & LF);
      end if;
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 2048 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
