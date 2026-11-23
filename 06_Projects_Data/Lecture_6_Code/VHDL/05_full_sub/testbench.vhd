library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;            -- a testbench has no ports

architecture sim of tb is
  signal a, b, bin : std_logic;
  signal diff_str, diff_df, diff_beh : std_logic;
  signal bout_str, bout_df, bout_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.full_sub(structural) port map (a, b, bin, diff_str, bout_str);
  u2: entity work.full_sub(dataflow) port map (a, b, bin, diff_df, bout_df);
  u3: entity work.full_sub(behavioral) port map (a, b, bin, diff_beh, bout_beh);
  stim: process
    variable v   : std_logic_vector(2 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    for n in 0 to 7 loop
      v := std_logic_vector(to_unsigned(n, 3));
      a <= v(2);  b <= v(1);  bin <= v(0);
      wait for 10 ns;
      ok := (diff_str = (a xor b xor bin)) and (diff_df = (a xor b xor bin)) and (diff_beh = (a xor b xor bin)) and
            (bout_str = (((not a) and b) or ((not (a xor b)) and bin))) and (bout_df = (((not a) and b) or ((not (a xor b)) and bin))) and (bout_beh = (((not a) and b) or ((not (a xor b)) and bin)));
      write(output, "inputs " & to_string(v) & " : " & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
