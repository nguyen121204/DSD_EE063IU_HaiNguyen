library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;
architecture sim of tb is
  signal clk  : std_logic := '0';
  signal rst  : std_logic := '1';
  signal t    : std_logic := '0';
  signal q1, q2, q3, qn1, qn2, qn3 : std_logic;
  signal expd : std_logic := '0';
begin
  u1: entity work.tff(structural) port map (t, clk, rst, q1, qn1);
  u2: entity work.tff(dataflow)   port map (t, clk, rst, q2, qn2);
  u3: entity work.tff(behavioral) port map (t, clk, rst, q3, qn3);
  clk <= not clk after 5 ns;
  ref: process (clk, rst)
  begin
    if rst = '1' then expd <= '0';
    elsif rising_edge(clk) then expd <= expd xor t;
    end if;
  end process;
  stim: process
    variable err : natural := 0;
  begin
    wait for 12 ns;  rst <= '0';
    for n in 0 to 11 loop
      wait until falling_edge(clk);  wait for 2 ns;
      if n < 2 or n mod 5 = 4 then t <= '0'; else t <= '1'; end if;
      wait until rising_edge(clk);   wait for 1 ns;
      write(output, "t = " & to_string(t) & "  q = " & to_string(q1) & to_string(q2)
                    & to_string(q3) & "  expected " & to_string(expd) & LF);
      if q1 /= expd or q2 /= expd or q3 /= expd or qn1 /= not expd
         or qn2 /= not expd or qn3 /= not expd then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
