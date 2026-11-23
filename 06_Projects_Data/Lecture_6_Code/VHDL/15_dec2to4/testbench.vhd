library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;            -- a testbench has no ports

architecture sim of tb is
  signal a1, a0 : std_logic;
  signal d0_str, d0_df, d0_beh : std_logic;
  signal d1_str, d1_df, d1_beh : std_logic;
  signal d2_str, d2_df, d2_beh : std_logic;
  signal d3_str, d3_df, d3_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.dec2to4(structural) port map (a1, a0, d0_str, d1_str, d2_str, d3_str);
  u2: entity work.dec2to4(dataflow) port map (a1, a0, d0_df, d1_df, d2_df, d3_df);
  u3: entity work.dec2to4(behavioral) port map (a1, a0, d0_beh, d1_beh, d2_beh, d3_beh);
  stim: process
    variable v   : std_logic_vector(1 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    for n in 0 to 3 loop
      v := std_logic_vector(to_unsigned(n, 2));
      a1 <= v(1);  a0 <= v(0);
      wait for 10 ns;
      ok := (d0_str = (not a1 and not a0)) and (d0_df = (not a1 and not a0)) and (d0_beh = (not a1 and not a0)) and
            (d1_str = (not a1 and a0)) and (d1_df = (not a1 and a0)) and (d1_beh = (not a1 and a0)) and
            (d2_str = (a1 and not a0)) and (d2_df = (a1 and not a0)) and (d2_beh = (a1 and not a0)) and
            (d3_str = (a1 and a0)) and (d3_df = (a1 and a0)) and (d3_beh = (a1 and a0));
      write(output, "inputs " & to_string(v) & " : " & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
