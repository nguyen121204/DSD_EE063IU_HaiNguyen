library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal ns_str, ns_df, ns_beh,
      e_ns : std_logic_vector(2 downto 0);
  signal ew_str, ew_df, ew_beh,
      e_ew : std_logic_vector(2 downto 0);
  signal est : natural range 0 to 3;
  signal et : natural range 0 to 3;
begin
  u1: entity work.traffic(structural)
        port map (clk, rst, ns_str, ew_str);
  u2: entity work.traffic(dataflow)
        port map (clk, rst, ns_df, ew_df);
  u3: entity work.traffic(behavioral)
        port map (clk, rst, ns_beh, ew_beh);
  clk <= not clk after 5 ns;                -- 10 ns clock
  ref: process (clk, rst)                  -- reference model
  begin
    if rst = '1' then
      est <= 0;  et <= 0;
    elsif rising_edge(clk) then
      if (est mod 2 = 0 and et = 3)
          or (est mod 2 = 1 and et = 1) then
        est <= (est + 1) mod 4;  et <= 0;
      else
        et <= et + 1;
      end if;
    end if;
  end process;
  with est select
    e_ns <= "001" when 0, "010" when 1, "100" when others;
  with est select
    e_ew <= "001" when 2, "010" when 3, "100" when others;
  stim: process
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    wait for 12 ns;  rst <= '0';             -- release reset
    for n in 0 to 25 loop
      wait until falling_edge(clk);  wait for 1 ns;
      null;
      wait until rising_edge(clk);   wait for 1 ns;
      ok := ns_str = e_ns
        and ns_df = e_ns
        and ns_beh = e_ns
        and ew_str = e_ew
        and ew_df = e_ew
        and ew_beh = e_ew;
      write(output, "ns RYG = " & to_string(ns_str)
          & "  ew RYG = " & to_string(ew_str) & LF);
      if not ok then err := err + 1; write(output, "  ^ FAIL"
          & LF); end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
