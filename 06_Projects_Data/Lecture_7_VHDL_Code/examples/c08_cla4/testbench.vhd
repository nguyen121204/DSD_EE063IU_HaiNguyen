library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal a, b : std_logic_vector(3 downto 0);
  signal cin : std_logic;
  signal s_str, s_df, s_beh : std_logic_vector(3 downto 0);
  signal cout_str, cout_df, cout_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.cla4(structural)
        port map (a, b, cin, s_str, cout_str);
  u2: entity work.cla4(dataflow)
        port map (a, b, cin, s_df, cout_df);
  u3: entity work.cla4(behavioral)
        port map (a, b, cin, s_beh, cout_beh);
  stim: process
    variable v   : std_logic_vector(8 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_s : std_logic_vector(3 downto 0);
    variable e_cout : std_logic;
    variable t : unsigned(4 downto 0);
  begin
    for n in 0 to 511 loop
      v := std_logic_vector(to_unsigned(n, 9));
      a <= v(8 downto 5);  b <= v(4 downto 1);  cin <= v(0);
      wait for 10 ns;
      t := ('0' & unsigned(a)) + unsigned(b) + cin;
      e_s := std_logic_vector(t(3 downto 0));  e_cout := t(4);
      ok := s_str = e_s
        and s_df = e_s
        and s_beh = e_s
        and cout_str = e_cout
        and cout_df = e_cout
        and cout_beh = e_cout;
      if n = 0 or n = 1 or n = 104 or n = 181 or n = 242
          or n = 330 or n = 409 or n = 482 or n = 511
          or not ok then
        write(output, "a = " & to_string(a) & "  b = "
            & to_string(b) & "  cin = " & to_string(cin)
            & "  cout s = " & to_string(cout_str) & " "
            & to_string(s_str) & "  " & pass_fail(ok) & LF);
      end if;
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 512 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
