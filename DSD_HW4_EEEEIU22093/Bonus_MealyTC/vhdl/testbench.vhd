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
  u1: entity work.tc(structural) port map (clk, rst, x, z_str);
  u2: entity work.tc(dataflow)   port map (clk, rst, x, z_df);
  u3: entity work.tc(behavioral) port map (clk, rst, x, z_beh);

  clk_gen: process
  begin
    while not done loop
      clk <= '0'; wait for 5 ns;
      clk <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  stim: process
    type arr_t is array (0 to 7) of integer;
    constant tests : arr_t := (16#01#, 16#05#, 16#14#, 16#80#, 16#00#, 16#FF#, 16#6C#, 16#37#);
    variable din, exp_v, r_str, r_df, r_beh : std_logic_vector(7 downto 0);
    variable exp_int : integer;
    variable ok  : boolean;
    variable err : natural := 0;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P7_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);
    write(output, "in(hex) | exp | str df beh | status" & LF);
    for k in 0 to 7 loop
      din     := std_logic_vector(to_unsigned(tests(k), 8));
      exp_int := (256 - tests(k)) mod 256;
      exp_v   := std_logic_vector(to_unsigned(exp_int, 8));
      rst <= '1'; x <= '0'; wait for 2 ns;
      wait until falling_edge(clk); rst <= '0';
      for b in 0 to 7 loop
        x <= din(b);
        wait for 1 ns;
        r_str(b) := z_str;
        r_df(b)  := z_df;
        r_beh(b) := z_beh;
        wait until rising_edge(clk);
        wait until falling_edge(clk);
      end loop;
      ok := (r_str = exp_v) and (r_df = exp_v) and (r_beh = exp_v);
      write(output, to_hstring(din) & "      | " & to_hstring(exp_v) & "  | "
            & to_hstring(r_str) & "  " & to_hstring(r_df) & "  " & to_hstring(r_beh)
            & "  | " & pf(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 8 numbers" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    done <= true;
    std.env.finish;
  end process;
end architecture sim;
