library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;          -- a testbench has no ports

architecture sim of tb is
  signal a, b : std_logic;
  signal sum_str, sum_df, sum_beh       : std_logic;
  signal carry_str, carry_df, carry_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.half_adder(structural)
        port map (a, b, sum_str, carry_str);
  u2: entity work.half_adder(dataflow)
        port map (a, b, sum_df, carry_df);
  u3: entity work.half_adder(behavioral)
        port map (a, b, sum_beh, carry_beh);
  stim: process
    variable v   : std_logic_vector(1 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    for n in 0 to 3 loop
      v := std_logic_vector(to_unsigned(n, 2));
      a <= v(1);  b <= v(0);
      wait for 10 ns;
      ok := sum_str   = (a xor b) and sum_df   = (a xor b)
        and sum_beh   = (a xor b) and carry_str = (a and b)
        and carry_df  = (a and b) and carry_beh = (a and b);
      write(output, "inputs " & to_string(v) & " : "
                    & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
