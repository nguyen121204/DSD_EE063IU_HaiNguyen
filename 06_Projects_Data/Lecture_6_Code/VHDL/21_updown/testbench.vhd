library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;
architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal en  : std_logic := '0';
  signal up  : std_logic := '1';
  signal q1, q2, q3 : std_logic_vector(3 downto 0);
  signal expd : unsigned(3 downto 0) := "0000";  -- reference
  function img(v : std_logic_vector) return string is
  begin
    return integer'image(to_integer(unsigned(v)));
  end function;
begin
  u1: entity work.updown(structural) port map (clk, rst, en, up, q1);
  u2: entity work.updown(dataflow)   port map (clk, rst, en, up, q2);
  u3: entity work.updown(behavioral) port map (clk, rst, en, up, q3);
  clk <= not clk after 5 ns;
  ref: process (clk, rst)
  begin
    if rst = '1' then expd <= "0000";
    elsif rising_edge(clk) and en = '1' then
      if up = '1' then expd <= expd + 1;
      else             expd <= expd - 1;
      end if;
    end if;
  end process;
  stim: process
    variable err : natural := 0;
  begin
    wait for 12 ns;  rst <= '0';
    for n in 0 to 29 loop
      wait until falling_edge(clk);  wait for 2 ns;
      en <= '0' when n = 6 or n = 7 else '1';   -- pause twice
      up <= '1' when n < 20 else '0';           -- up, then down
      wait until rising_edge(clk);   wait for 1 ns;
      write(output, "en up = " & to_string(en) & to_string(up)
            & "  q = " & img(q1) & " " & img(q2) & " " & img(q3) & LF);
      if unsigned(q1) /= expd or unsigned(q2) /= expd
         or unsigned(q3) /= expd then
        err := err + 1;
      end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
