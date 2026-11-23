library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;            -- a testbench has no ports

architecture sim of tb is
  signal a, b, cin : std_logic;
  signal sum_str, sum_df, sum_beh : std_logic;
  signal cout_str, cout_df, cout_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.full_adder(structural) port map (a, b, cin, sum_str, cout_str);
  u2: entity work.full_adder(dataflow) port map (a, b, cin, sum_df, cout_df);
  u3: entity work.full_adder(behavioral) port map (a, b, cin, sum_beh, cout_beh);
  stim: process
    variable v   : std_logic_vector(2 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    for n in 0 to 7 loop
      v := std_logic_vector(to_unsigned(n, 3));
      a <= v(2);  b <= v(1);  cin <= v(0);
      wait for 10 ns;
      ok := (sum_str = (a xor b xor cin)) and (sum_df = (a xor b xor cin)) and (sum_beh = (a xor b xor cin)) and
            (cout_str = ((a and b) or (b and cin) or (cin and a))) and (cout_df = ((a and b) or (b and cin) or (cin and a))) and (cout_beh = ((a and b) or (b and cin) or (cin and a)));
      write(output, "inputs " & to_string(v) & " : " & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
