library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;            -- a testbench has no ports

architecture sim of tb is
  signal en : std_logic;
  signal a : std_logic_vector(2 downto 0);
  signal y_str, y_df, y_beh : std_logic_vector(7 downto 0);
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.dec3to8(structural) port map (a, en, y_str);
  u2: entity work.dec3to8(dataflow) port map (a, en, y_df);
  u3: entity work.dec3to8(behavioral) port map (a, en, y_beh);
  stim: process
    variable v   : std_logic_vector(3 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e8  : std_logic_vector(7 downto 0);
  begin
    for n in 0 to 15 loop
      v := std_logic_vector(to_unsigned(n, 4));
      a <= v(3 downto 1);  en <= v(0);
      wait for 10 ns;
      e8 := (others => '0');
      if en = '1' then e8(to_integer(unsigned(a))) := '1'; end if;
      ok := (y_str = (e8)) and (y_df = (e8)) and (y_beh = (e8));
      write(output, "inputs " & to_string(v) & " : " & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
