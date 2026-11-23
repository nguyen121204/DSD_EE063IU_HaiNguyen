library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;            -- a testbench has no ports

architecture sim of tb is
  signal a, b : std_logic;
  signal diff_str, diff_df, diff_beh : std_logic;
  signal borrow_str, borrow_df, borrow_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.half_sub(structural) port map (a, b, diff_str, borrow_str);
  u2: entity work.half_sub(dataflow) port map (a, b, diff_df, borrow_df);
  u3: entity work.half_sub(behavioral) port map (a, b, diff_beh, borrow_beh);
  stim: process
    variable v   : std_logic_vector(1 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    for n in 0 to 3 loop
      v := std_logic_vector(to_unsigned(n, 2));
      a <= v(1);  b <= v(0);
      wait for 10 ns;
      ok := (diff_str = (a xor b)) and (diff_df = (a xor b)) and (diff_beh = (a xor b)) and
            (borrow_str = ((not a) and b)) and (borrow_df = ((not a) and b)) and (borrow_beh = ((not a) and b));
      write(output, "inputs " & to_string(v) & " : " & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
