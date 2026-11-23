library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal clk, start : std_logic := '0';
  signal rst        : std_logic := '1';
  signal a_in,
      b_in : std_logic_vector(7 downto 0) := (others => '0');
  signal r_str, r_df, r_beh : std_logic_vector(7 downto 0);
  signal d_str, d_df, d_beh : std_logic;
  type pair_t is array (0 to 5, 0 to 1) of natural;
  constant TESTS : pair_t := ((48, 18), (17, 5), (100, 75), (255,
      85), (7, 7), (144, 60));
  function gcd_ref(a,
      b : natural) return natural is     -- software model
    variable x, y : natural;
  begin
    x := a;  y := b;
    while x /= y loop
      if x > y then x := x - y; else y := y - x; end if;
    end loop;
    return x;
  end function;
begin
  u1: entity work.gcd(structural) port map (clk, rst, start, a_in,
      b_in, r_str, d_str);
  u2: entity work.gcd(dataflow)   port map (clk, rst, start, a_in,
      b_in, r_df,  d_df);
  u3: entity work.gcd(behavioral) port map (clk, rst, start, a_in,
      b_in, r_beh, d_beh);
  clk <= not clk after 5 ns;
  stim: process
    variable err, cycles : natural := 0;
  begin
    wait for 12 ns;  rst <= '0';
    for k in TESTS'range(1) loop
      wait until falling_edge(clk);
      a_in  <= std_logic_vector(to_unsigned(TESTS(k, 0), 8));
      b_in  <= std_logic_vector(to_unsigned(TESTS(k, 1), 8));
      start <= '1';
      wait until falling_edge(clk);  start <= '0';  cycles := 0;
      loop                          -- each cycle: models agree?
        wait until falling_edge(clk);
        cycles := cycles + 1;
        if r_str /= r_df or r_str /= r_beh or d_str /= d_df
            or d_str /= d_beh then
          err := err + 1;  write(output, "  models differ!" & LF);
        end if;
        exit when d_str = '1' or cycles = 300;
      end loop;
      write(output, "gcd(" & integer'image(TESTS(k, 0)) & ", "
          & integer'image(TESTS(k, 1))
            & ") = " & integer'image(to_integer(unsigned(r_str)))
                & "  after "
            & integer'image(cycles) & " clocks");
      if to_integer(unsigned(r_str)) /= gcd_ref(TESTS(k, 0),
          TESTS(k, 1)) then
        err := err + 1;  write(output, "  FAIL" & LF);
      else
        write(output, "  PASS" & LF);
      end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
