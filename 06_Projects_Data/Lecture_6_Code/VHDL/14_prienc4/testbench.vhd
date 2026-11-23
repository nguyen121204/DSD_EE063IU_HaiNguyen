library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;            -- a testbench has no ports

architecture sim of tb is
  signal d0, d1, d2, d3 : std_logic;
  signal y1_str, y1_df, y1_beh : std_logic;
  signal y0_str, y0_df, y0_beh : std_logic;
  signal v_str, v_df, v_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.prienc4(structural) port map (d0, d1, d2, d3, y1_str, y0_str, v_str);
  u2: entity work.prienc4(dataflow) port map (d0, d1, d2, d3, y1_df, y0_df, v_df);
  u3: entity work.prienc4(behavioral) port map (d0, d1, d2, d3, y1_beh, y0_beh, v_beh);
  stim: process
    variable v   : std_logic_vector(3 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    for n in 0 to 15 loop
      v := std_logic_vector(to_unsigned(n, 4));
      d0 <= v(3);  d1 <= v(2);  d2 <= v(1);  d3 <= v(0);
      wait for 10 ns;
      ok := (y1_str = (d3 or d2)) and (y1_df = (d3 or d2)) and (y1_beh = (d3 or d2)) and
            (y0_str = (d3 or (d1 and not d2))) and (y0_df = (d3 or (d1 and not d2))) and (y0_beh = (d3 or (d1 and not d2))) and
            (v_str = (d0 or d1 or d2 or d3)) and (v_df = (d0 or d1 or d2 or d3)) and (v_beh = (d0 or d1 or d2 or d3));
      write(output, "inputs " & to_string(v) & " : " & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
