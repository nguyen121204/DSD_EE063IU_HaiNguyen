library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;            -- a testbench has no ports

architecture sim of tb is
  signal cin : std_logic;
  signal a : std_logic_vector(3 downto 0);
  signal b : std_logic_vector(3 downto 0);
  signal sum_str, sum_df, sum_beh : std_logic_vector(3 downto 0);
  signal cout_str, cout_df, cout_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.rca4(structural) port map (a, b, cin, sum_str, cout_str);
  u2: entity work.rca4(dataflow) port map (a, b, cin, sum_df, cout_df);
  u3: entity work.rca4(behavioral) port map (a, b, cin, sum_beh, cout_beh);
  stim: process
    variable v   : std_logic_vector(8 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable s5  : unsigned(4 downto 0);
  begin
    for n in 0 to 511 loop
      v := std_logic_vector(to_unsigned(n, 9));
      a <= v(8 downto 5);  b <= v(4 downto 1);  cin <= v(0);
      wait for 10 ns;
      s5 := resize(unsigned(a), 5) + resize(unsigned(b), 5) + ("0000" & cin);
      ok := (sum_str = (std_logic_vector(s5(3 downto 0)))) and (sum_df = (std_logic_vector(s5(3 downto 0)))) and (sum_beh = (std_logic_vector(s5(3 downto 0)))) and
            (cout_str = (s5(4))) and (cout_df = (s5(4))) and (cout_beh = (s5(4)));
      write(output, "inputs " & to_string(v) & " : " & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
