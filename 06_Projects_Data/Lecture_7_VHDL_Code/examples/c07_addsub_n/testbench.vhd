library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal a, b : std_logic_vector(3 downto 0);
  signal m : std_logic;
  signal s_str, s_df, s_beh : std_logic_vector(3 downto 0);
  signal cout_str, cout_df, cout_beh : std_logic;
  signal ovf_str, ovf_df, ovf_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.addsub(structural) generic map (N => 4)
        port map (a, b, m, s_str, cout_str, ovf_str);
  u2: entity work.addsub(dataflow) generic map (N => 4)
        port map (a, b, m, s_df, cout_df, ovf_df);
  u3: entity work.addsub(behavioral) generic map (N => 4)
        port map (a, b, m, s_beh, cout_beh, ovf_beh);
  stim: process
    variable v   : std_logic_vector(8 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_s : std_logic_vector(3 downto 0);
    variable e_cout : std_logic;
    variable e_ovf : std_logic;
    variable bx : unsigned(3 downto 0);
    variable t  : unsigned(4 downto 0);
    variable ri : integer;
  begin
    for n in 0 to 511 loop
      v := std_logic_vector(to_unsigned(n, 9));
      a <= v(8 downto 5);  b <= v(4 downto 1);  m <= v(0);
      wait for 10 ns;
      bx := unsigned(b) xor (3 downto 0 => m);
      t := ('0' & unsigned(a)) + ('0' & bx) + m;
      e_s := std_logic_vector(t(3 downto 0));  e_cout := t(4);
      if m = '0' then ri := to_integer(signed(a)) + to_integer(signed(b));
      else            ri := to_integer(signed(a)) - to_integer(signed(b));
      end if;
      if ri > 7 or ri < -8 then e_ovf := '1';
      else e_ovf := '0';
      end if;
      ok := s_str = e_s
        and s_df = e_s
        and s_beh = e_s
        and cout_str = e_cout
        and cout_df = e_cout
        and cout_beh = e_cout
        and ovf_str = e_ovf
        and ovf_df = e_ovf
        and ovf_beh = e_ovf;
      if n = 71 or n = 100 or n = 101 or n = 172 or n = 226
          or n = 227 or n = 259 or n = 307 or n = 510
          or not ok then
        write(output, "a = " & to_string(a) & "  b = "
            & to_string(b) & "  m = " & to_string(m) & "  s = "
            & to_string(s_str) & "  cout ovf = "
            & to_string(cout_str) & to_string(ovf_str) & "  "
            & pass_fail(ok) & LF);
      end if;
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 512 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
