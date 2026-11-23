library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal d : std_logic_vector(7 downto 0);
  signal y_str, y_df, y_beh : std_logic_vector(2 downto 0);
  signal valid_str, valid_df, valid_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.prienc8(structural)
        port map (d, y_str, valid_str);
  u2: entity work.prienc8(dataflow)
        port map (d, y_df, valid_df);
  u3: entity work.prienc8(behavioral)
        port map (d, y_beh, valid_beh);
  stim: process
    variable v   : std_logic_vector(7 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_y : std_logic_vector(2 downto 0);
    variable e_valid : std_logic;
  begin
    for n in 0 to 255 loop
      v := std_logic_vector(to_unsigned(n, 8));
      d <= v(7 downto 0);
      wait for 10 ns;
      e_y := "000";  e_valid := '0';
      for i in 0 to 7 loop
        if d(i) = '1' then
          e_y := std_logic_vector(to_unsigned(i, 3));
          e_valid := '1';
        end if;
      end loop;
      ok := y_str = e_y
        and y_df = e_y
        and y_beh = e_y
        and valid_str = e_valid
        and valid_df = e_valid
        and valid_beh = e_valid;
      if n = 0 or n = 1 or n = 2 or n = 3 or n = 6 or n = 8
          or n = 20 or n = 48 or n = 64 or n = 100 or n = 128
          or n = 255 or not ok then
        write(output, "d = " & to_string(d) & "  y = "
            & to_string(y_str) & "  valid = "
            & to_string(valid_str) & "  " & pass_fail(ok) & LF);
      end if;
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 256 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
