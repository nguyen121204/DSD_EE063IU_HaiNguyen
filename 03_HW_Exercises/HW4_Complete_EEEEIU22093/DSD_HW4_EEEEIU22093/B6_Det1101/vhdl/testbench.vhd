-- Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '0';
  signal x   : std_logic := '0';
  signal z_str, z_df, z_beh : std_logic;
  signal done : boolean := false;
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.det1101(structural) port map (clk, rst, x, z_str);
  u2: entity work.det1101(dataflow)   port map (clk, rst, x, z_df);
  u3: entity work.det1101(behavioral) port map (clk, rst, x, z_beh);

  clk_gen: process
  begin
    while not done loop
      clk <= '0'; wait for 5 ns;
      clk <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  stim: process
    constant stream : std_logic_vector(23 downto 0) := "110110110101110111001101";
    variable hist   : std_logic_vector(3 downto 0) := "0000";
    variable exp_z  : std_logic;
    variable det_cnt: natural := 0;
    variable ok     : boolean;
    variable err    : natural := 0;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P6_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);
    write(output, "bit | x | hist | exp | str df beh | status" & LF);
    rst <= '1'; wait for 2 ns;
    wait until falling_edge(clk); rst <= '0';

    for i in 23 downto 0 loop
      x <= stream(i);
      wait until rising_edge(clk);
      hist := hist(2 downto 0) & stream(i);
      if hist = "1101" then
        exp_z := '1';
        det_cnt := det_cnt + 1;
      else
        exp_z := '0';
      end if;
      wait until falling_edge(clk);
      ok := (z_str = exp_z) and (z_df = exp_z) and (z_beh = exp_z);
      write(output, integer'image(23 - i) & " | " & to_string(stream(i)) & " | "
            & to_string(hist) & " | " & to_string(exp_z) & " | "
            & to_string(z_str) & " " & to_string(z_df) & " " & to_string(z_beh)
            & " | " & pf(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;

    write(output, "Total detections = " & integer'image(det_cnt) & " (expected 5)" & LF);
    if det_cnt /= 5 then err := err + 1; end if;
    write(output, "Errors = " & integer'image(err) & LF);
    done <= true;
    std.env.finish;
  end process;
end architecture sim;
