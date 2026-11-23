library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;            -- a testbench has no ports

architecture sim of tb is
  signal d, s1, s0 : std_logic;
  signal y0_str, y0_df, y0_beh : std_logic;
  signal y1_str, y1_df, y1_beh : std_logic;
  signal y2_str, y2_df, y2_beh : std_logic;
  signal y3_str, y3_df, y3_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.demux4(structural) port map (d, s1, s0, y0_str, y1_str, y2_str, y3_str);
  u2: entity work.demux4(dataflow) port map (d, s1, s0, y0_df, y1_df, y2_df, y3_df);
  u3: entity work.demux4(behavioral) port map (d, s1, s0, y0_beh, y1_beh, y2_beh, y3_beh);
  stim: process
    variable v   : std_logic_vector(2 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    for n in 0 to 7 loop
      v := std_logic_vector(to_unsigned(n, 3));
      d <= v(2);  s1 <= v(1);  s0 <= v(0);
      wait for 10 ns;
      ok := (y0_str = (d and not s1 and not s0)) and (y0_df = (d and not s1 and not s0)) and (y0_beh = (d and not s1 and not s0)) and
            (y1_str = (d and not s1 and s0)) and (y1_df = (d and not s1 and s0)) and (y1_beh = (d and not s1 and s0)) and
            (y2_str = (d and s1 and not s0)) and (y2_df = (d and s1 and not s0)) and (y2_beh = (d and s1 and not s0)) and
            (y3_str = (d and s1 and s0)) and (y3_df = (d and s1 and s0)) and (y3_beh = (d and s1 and s0));
      write(output, "inputs " & to_string(v) & " : " & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
