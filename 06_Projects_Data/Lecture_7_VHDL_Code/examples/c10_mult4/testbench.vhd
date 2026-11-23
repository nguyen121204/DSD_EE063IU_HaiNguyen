library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal a, b : std_logic_vector(3 downto 0);
  signal p_str, p_df, p_beh : std_logic_vector(7 downto 0);
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.mult4(structural)
        port map (a, b, p_str);
  u2: entity work.mult4(dataflow)
        port map (a, b, p_df);
  u3: entity work.mult4(behavioral)
        port map (a, b, p_beh);
  stim: process
    variable v   : std_logic_vector(7 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_p : std_logic_vector(7 downto 0);
  begin
    for n in 0 to 255 loop
      v := std_logic_vector(to_unsigned(n, 8));
      a <= v(7 downto 4);  b <= v(3 downto 0);
      wait for 10 ns;
      e_p := std_logic_vector(unsigned(a) * unsigned(b));
      ok := p_str = e_p
        and p_df = e_p
        and p_beh = e_p;
      if n = 0 or n = 17 or n = 35 or n = 53 or n = 119 or n = 156
          or n = 201 or n = 242 or n = 255 or not ok then
        write(output, integer'image(to_integer(unsigned(a)))
            & " x " & integer'image(to_integer(unsigned(b)))
            & " = " & integer'image(to_integer(unsigned(p_str)))
            & "  (" & to_string(p_str) & ")" & "  "
            & pass_fail(ok) & LF);
      end if;
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 256 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
