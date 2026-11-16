-- Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal clk  : std_logic := '0';
  signal rst  : std_logic := '0';
  signal load : std_logic := '0';
  signal en   : std_logic := '0';
  signal d    : std_logic_vector(3 downto 0) := "0000";
  signal q_str, q_df, q_beh : std_logic_vector(3 downto 0);
  signal done : boolean := false;
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.lfsr4(structural) port map (clk, rst, load, en, d, q_str);
  u2: entity work.lfsr4(dataflow)   port map (clk, rst, load, en, d, q_df);
  u3: entity work.lfsr4(behavioral) port map (clk, rst, load, en, d, q_beh);

  clk_gen: process
  begin
    while not done loop
      clk <= '0'; wait for 5 ns;
      clk <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  stim: process
    variable exp_q : std_logic_vector(3 downto 0) := "0001";
    variable err   : natural := 0;
    procedure chk(tag : in string) is
      variable ok : boolean;
    begin
      ok := (q_str = exp_q) and (q_df = exp_q) and (q_beh = exp_q);
      write(output, tag & " | exp=" & to_hstring(exp_q)
            & " | str=" & to_hstring(q_str) & " df=" & to_hstring(q_df)
            & " beh=" & to_hstring(q_beh) & " | " & pf(ok) & LF);
      if not ok then err := err + 1; end if;
    end procedure;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P5_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);

    -- 1. Reset
    rst <= '1'; exp_q := "0001"; wait for 2 ns;
    chk("async_rst     ");
    wait until falling_edge(clk); rst <= '0';

    -- 2. 15 shifts
    en <= '1'; load <= '0';
    for cyc in 1 to 15 loop
      wait until rising_edge(clk);
      exp_q := exp_q(2 downto 0) & (exp_q(3) xor exp_q(2));
      wait until falling_edge(clk);
      chk("shift         ");
    end loop;

    -- 3. Hold
    en <= '0';
    wait until rising_edge(clk); wait until falling_edge(clk); chk("hold_1        ");
    wait until rising_edge(clk); wait until falling_edge(clk); chk("hold_2        ");

    -- 4. Load 1010 and shift
    load <= '1'; d <= "1010";
    wait until rising_edge(clk); exp_q := "1010"; wait until falling_edge(clk); chk("load_A        ");
    load <= '0'; en <= '1';
    wait until rising_edge(clk); exp_q := exp_q(2 downto 0) & (exp_q(3) xor exp_q(2)); wait until falling_edge(clk); chk("shift_after_A ");

    -- 5. Load 0000 (lock-up)
    load <= '1'; d <= "0000";
    wait until rising_edge(clk); exp_q := "0000"; wait until falling_edge(clk); chk("load_0_lockup ");
    load <= '0'; en <= '1';
    wait until rising_edge(clk); exp_q := "0000"; wait until falling_edge(clk); chk("lockup_stay_0 ");

    -- 6. Async reset between clock edges
    wait for 2 ns; rst <= '1'; exp_q := "0001"; wait for 1 ns;
    chk("midcycle_rst  ");
    wait for 2 ns; rst <= '0';

    write(output, "Errors = " & integer'image(err) & LF);
    done <= true;
    std.env.finish;
  end process;
end architecture sim;
