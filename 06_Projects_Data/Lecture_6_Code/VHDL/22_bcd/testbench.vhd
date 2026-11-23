library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;
architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal q1, q2, q3 : std_logic_vector(3 downto 0);
  signal tc1, tc2, tc3 : std_logic;
  signal expd : unsigned(3 downto 0) := "0000";
begin
  u1: entity work.bcd(structural) port map (clk, rst, q1, tc1);
  u2: entity work.bcd(dataflow)   port map (clk, rst, q2, tc2);
  u3: entity work.bcd(behavioral) port map (clk, rst, q3, tc3);
  clk <= not clk after 5 ns;
  ref: process (clk, rst)
  begin
    if rst = '1' then expd <= "0000";
    elsif rising_edge(clk) then
      if expd = 9 then expd <= "0000"; else expd <= expd + 1; end if;
    end if;
  end process;
  stim: process
    variable err : natural := 0;
    variable tce : std_logic;
  begin
    wait for 12 ns;  rst <= '0';
    for n in 0 to 21 loop
      wait until rising_edge(clk);  wait for 1 ns;
      if expd = 9 then tce := '1'; else tce := '0'; end if;
      write(output, "q = " & integer'image(to_integer(unsigned(q1))) & " "
                    & integer'image(to_integer(unsigned(q2))) & " "
                    & integer'image(to_integer(unsigned(q3))) & "  tc = "
                    & to_string(tc1) & to_string(tc2) & to_string(tc3) & LF);
      if unsigned(q1) /= expd or unsigned(q2) /= expd or unsigned(q3) /= expd
         or tc1 /= tce or tc2 /= tce or tc3 /= tce then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
