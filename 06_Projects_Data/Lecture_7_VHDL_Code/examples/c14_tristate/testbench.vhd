library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal a, b : std_logic_vector(3 downto 0);
  signal en_a, en_b : std_logic;
  signal y_str, y_df, y_beh : std_logic_vector(3 downto 0);
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.busmux(structural)
        port map (a, b, en_a, en_b, y_str);
  u2: entity work.busmux(dataflow)
        port map (a, b, en_a, en_b, y_df);
  u3: entity work.busmux(behavioral)
        port map (a, b, en_a, en_b, y_beh);
  stim: process
    variable v   : std_logic_vector(9 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_y : std_logic_vector(3 downto 0);
  begin
    for n in 0 to 1023 loop
      v := std_logic_vector(to_unsigned(n, 10));
      a <= v(9 downto 6);  b <= v(5 downto 2);  en_a <= v(1);
      en_b <= v(0);
      wait for 10 ns;
      for i in 0 to 3 loop
        if en_a = '1' and en_b = '1' then
          if a(i) = b(i) then e_y(i) := a(i);
          else e_y(i) := 'X'; end if;      -- bus fight
        elsif en_a = '1' then e_y(i) := a(i);
        elsif en_b = '1' then e_y(i) := b(i);
        else e_y(i) := 'Z';
        end if;
      end loop;
      ok := y_str = e_y
        and y_df = e_y
        and y_beh = e_y;
      if n = 808 or n = 809 or n = 810 or n = 811 or not ok then
        write(output, "a = " & to_string(a) & "  b = "
            & to_string(b) & "  en_a en_b = " & to_string(en_a)
            & to_string(en_b) & "  y = " & to_string(y_str) & "  "
            & pass_fail(ok) & LF);
      end if;
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 1024 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
