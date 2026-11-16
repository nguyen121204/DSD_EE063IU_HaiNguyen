-- Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal n : std_logic_vector(3 downto 0);
  signal p_str, p_df, p_beh : std_logic;
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.prime4(structural) port map (n, p_str);
  u2: entity work.prime4(dataflow)   port map (n, p_df);
  u3: entity work.prime4(behavioral) port map (n, p_beh);

  stim: process
    variable is_p  : boolean;
    variable exp_p : std_logic;
    variable ok    : boolean;
    variable err   : natural := 0;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P1_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);
    write(output, "n    bin   exp | str df beh | status" & LF);
    for i in 0 to 15 loop
      n <= std_logic_vector(to_unsigned(i, 4));
      wait for 10 ns;
      if i < 2 then
        is_p := false;
      else
        is_p := true;
        for d in 2 to i - 1 loop
          if (i mod d) = 0 then is_p := false; end if;
        end loop;
      end if;
      if is_p then exp_p := '1'; else exp_p := '0'; end if;
      ok := (p_str = exp_p) and (p_df = exp_p) and (p_beh = exp_p);
      write(output, integer'image(i) & "   " & to_string(n) & "   " & to_string(exp_p)
            & "  |  " & to_string(p_str) & "  " & to_string(p_df) & "  " & to_string(p_beh)
            & "  | " & pf(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 16 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
