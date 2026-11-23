library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal a, b : std_logic_vector(3 downto 0);
  signal gt_str, gt_df, gt_beh : std_logic;
  signal eq_str, eq_df, eq_beh : std_logic;
  signal lt_str, lt_df, lt_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.comp4(structural)
        port map (a, b, gt_str, eq_str, lt_str);
  u2: entity work.comp4(dataflow)
        port map (a, b, gt_df, eq_df, lt_df);
  u3: entity work.comp4(behavioral)
        port map (a, b, gt_beh, eq_beh, lt_beh);
  stim: process
    variable v   : std_logic_vector(7 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_gt : std_logic;
    variable e_eq : std_logic;
    variable e_lt : std_logic;
  begin
    for n in 0 to 255 loop
      v := std_logic_vector(to_unsigned(n, 8));
      a <= v(7 downto 4);  b <= v(3 downto 0);
      wait for 10 ns;
      e_gt := '0'; e_eq := '0'; e_lt := '0';
      if unsigned(a) > unsigned(b) then e_gt := '1';
      elsif unsigned(a) = unsigned(b) then e_eq := '1';
      else e_lt := '1'; end if;
      ok := gt_str = e_gt
        and gt_df = e_gt
        and gt_beh = e_gt
        and eq_str = e_eq
        and eq_df = e_eq
        and eq_beh = e_eq
        and lt_str = e_lt
        and lt_df = e_lt
        and lt_beh = e_lt;
      if n = 0 or n = 15 or n = 53 or n = 83 or n = 119 or n = 154
          or n = 169 or n = 240 or n = 255 or not ok then
        write(output, "a = "
            & integer'image(to_integer(unsigned(a))) & "  b = "
            & integer'image(to_integer(unsigned(b)))
            & "  gt eq lt = " & to_string(gt_str)
            & to_string(eq_str) & to_string(lt_str) & "  "
            & pass_fail(ok) & LF);
      end if;
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 256 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
