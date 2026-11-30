-- Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal a, b, bin : std_logic;
  signal d_str, d_df, d_beh, bo_str, bo_df, bo_beh : std_logic;
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.full_sub(structural) port map (a, b, bin, d_str, bo_str);
  u2: entity work.full_sub(dataflow)   port map (a, b, bin, d_df,  bo_df);
  u3: entity work.full_sub(behavioral) port map (a, b, bin, d_beh, bo_beh);

  stim: process
    variable v   : std_logic_vector(2 downto 0);
    variable r   : integer;
    variable e_d, e_b : std_logic;
    variable ok  : boolean;
    variable err : natural := 0;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P0_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);
    write(output, "a b bin    diff(str df beh)  bout(str df beh)" & LF);
    for n in 0 to 7 loop
      v := std_logic_vector(to_unsigned(n, 3));
      a <= v(2);  b <= v(1);  bin <= v(0);
      wait for 10 ns;
      r := to_integer(unsigned(v(2 downto 2))) - to_integer(unsigned(v(1 downto 1)))
           - to_integer(unsigned(v(0 downto 0)));
      if r < 0 then e_b := '1'; r := r + 2; else e_b := '0'; end if;
      if r = 1 then e_d := '1'; else e_d := '0'; end if;
      ok := d_str = e_d and d_df = e_d and d_beh = e_d
            and bo_str = e_b and bo_df = e_b and bo_beh = e_b;
      write(output, "abc = " & to_string(v) & "  diff = " & to_string(d_str) & to_string(d_df)
            & to_string(d_beh) & "  bout = " & to_string(bo_str) & to_string(bo_df)
            & to_string(bo_beh) & "  " & pf(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 8 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
