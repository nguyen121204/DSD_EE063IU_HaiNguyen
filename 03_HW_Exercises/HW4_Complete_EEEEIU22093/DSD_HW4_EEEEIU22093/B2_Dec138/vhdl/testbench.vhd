-- Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal a            : std_logic_vector(2 downto 0);
  signal g1, g2a_n, g2b_n : std_logic;
  signal y_str, y_df, y_beh : std_logic_vector(7 downto 0);
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.dec138(structural) port map (a, g1, g2a_n, g2b_n, y_str);
  u2: entity work.dec138(dataflow)   port map (a, g1, g2a_n, g2b_n, y_df);
  u3: entity work.dec138(behavioral) port map (a, g1, g2a_n, g2b_n, y_beh);

  stim: process
    variable v     : std_logic_vector(5 downto 0);
    variable exp_y : std_logic_vector(7 downto 0);
    variable en    : boolean;
    variable ok    : boolean;
    variable err   : natural := 0;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P2_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);
    write(output, "g1 g2a g2b a   | exp_y    | str      df       beh      | status" & LF);
    for k in 0 to 63 loop
      v := std_logic_vector(to_unsigned(k, 6));
      g1    <= v(5);
      g2a_n <= v(4);
      g2b_n <= v(3);
      a     <= v(2 downto 0);
      wait for 10 ns;
      en := (v(5) = '1') and (v(4) = '0') and (v(3) = '0');
      for b in 0 to 7 loop
        if en and (to_integer(unsigned(v(2 downto 0))) = b) then
          exp_y(b) := '0';
        else
          exp_y(b) := '1';
        end if;
      end loop;
      ok := (y_str = exp_y) and (y_df = exp_y) and (y_beh = exp_y);
      if (not ok) or en or k = 0 or k = 8 or k = 16 or k = 40 or k = 48 then
        write(output, to_string(v(5)) & "  " & to_string(v(4)) & "   " & to_string(v(3)) & "   "
              & to_string(v(2 downto 0)) & " | " & to_string(exp_y) & " | "
              & to_string(y_str) & " " & to_string(y_df) & " " & to_string(y_beh)
              & " | " & pf(ok) & LF);
      end if;
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 64 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
