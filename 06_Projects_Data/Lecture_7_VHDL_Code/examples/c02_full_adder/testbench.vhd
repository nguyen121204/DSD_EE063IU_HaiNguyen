library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal a, b, cin : std_logic;
  signal s_str, s_df, s_beh : std_logic;
  signal cout_str, cout_df, cout_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.full_adder(structural)
        port map (a, b, cin, s_str, cout_str);
  u2: entity work.full_adder(dataflow)
        port map (a, b, cin, s_df, cout_df);
  u3: entity work.full_adder(behavioral)
        port map (a, b, cin, s_beh, cout_beh);
  stim: process
    variable v   : std_logic_vector(2 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_s : std_logic;
    variable e_cout : std_logic;
  begin
    for n in 0 to 7 loop
      v := std_logic_vector(to_unsigned(n, 3));
      a <= v(2);  b <= v(1);  cin <= v(0);
      wait for 10 ns;
      e_s := a xor b xor cin;
      e_cout := (a and b) or (a and cin) or (b and cin);
      ok := s_str = e_s
        and s_df = e_s
        and s_beh = e_s
        and cout_str = e_cout
        and cout_df = e_cout
        and cout_beh = e_cout;
      write(output, "a b cin = " & to_string(v) & "  cout s = "
          & to_string(cout_str) & to_string(s_str) & "  "
          & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 8 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
