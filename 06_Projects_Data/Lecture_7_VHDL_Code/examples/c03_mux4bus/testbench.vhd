library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal i0, i1, i2, i3 : std_logic_vector(3 downto 0);
  signal s : std_logic_vector(1 downto 0);
  signal y_str, y_df, y_beh : std_logic_vector(3 downto 0);
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.mux4bus(structural)
        port map (i0, i1, i2, i3, s, y_str);
  u2: entity work.mux4bus(dataflow)
        port map (i0, i1, i2, i3, s, y_df);
  u3: entity work.mux4bus(behavioral)
        port map (i0, i1, i2, i3, s, y_beh);
  stim: process
    variable v   : std_logic_vector(17 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_y : std_logic_vector(3 downto 0);
  begin
    for n in 0 to 4095 loop
      v := std_logic_vector(to_unsigned((n * 40503) mod 262144,
          18));
      i0 <= v(17 downto 14);
      i1 <= v(13 downto 10);
      i2 <= v(9 downto 6);
      i3 <= v(5 downto 2);  s <= v(1 downto 0);
      wait for 10 ns;
      case s is
        when "00" => e_y := i0;  when "01" => e_y := i1;
        when "10" => e_y := i2;  when others => e_y := i3;
      end case;
      ok := y_str = e_y
        and y_df = e_y
        and y_beh = e_y;
      if n = 0 or n = 1 or n = 2 or n = 3 or n = 4 or n = 5
          or n = 6 or n = 7 or not ok then
        write(output, "i0 i1 i2 i3 = "
            & to_hstring(v(17 downto 2)) & "  s = " & to_string(s)
            & "  y = " & to_hstring(y_str) & "  " & pass_fail(ok)
            & LF);
      end if;
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 4096 spread samples of 262144 combinations"
        & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
