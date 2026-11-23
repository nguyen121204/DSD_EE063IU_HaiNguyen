library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal en : std_logic := '1';
  signal load : std_logic := '0';
  signal din : std_logic_vector(3 downto 0) := (others => '0');
  signal q_str, q_df, q_beh, e_q : std_logic_vector(3 downto 0);
  signal tc_str, tc_df, tc_beh, e_tc : std_logic;
  signal ec : natural range 0 to 15;
begin
  u1: entity work.modn(structural) generic map (N => 10)
        port map (clk, rst, en, load, din, q_str, tc_str);
  u2: entity work.modn(dataflow) generic map (N => 10)
        port map (clk, rst, en, load, din, q_df, tc_df);
  u3: entity work.modn(behavioral) generic map (N => 10)
        port map (clk, rst, en, load, din, q_beh, tc_beh);
  clk <= not clk after 5 ns;                -- 10 ns clock
  ref: process (clk, rst)                  -- reference model
  begin
    if rst = '1' then
      ec <= 0;
    elsif rising_edge(clk) then
      if load = '1' then ec <= to_integer(unsigned(din));
      elsif en = '1' then
        if ec = 9 then ec <= 0; else ec <= ec + 1; end if;
      end if;
    end if;
  end process;
  e_q <= std_logic_vector(to_unsigned(ec, 4));
  e_tc <= '1' when ec = 9 and en = '1' else '0';
  stim: process
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    wait for 12 ns;  rst <= '0';             -- release reset
    for n in 0 to 21 loop
      wait until falling_edge(clk);  wait for 1 ns;
      din <= "0111";
      if n = 3 or n = 4 then en <= '0'; else en <= '1'; end if;
      if n = 15 then load <= '1'; else load <= '0'; end if;
      wait until rising_edge(clk);   wait for 1 ns;
      ok := q_str = e_q
        and q_df = e_q
        and q_beh = e_q
        and tc_str = e_tc
        and tc_df = e_tc
        and tc_beh = e_tc;
      write(output, "en load = " & to_string(en) & to_string(load)
          & "  q = " & integer'image(to_integer(unsigned(q_str)))
          & " " & integer'image(to_integer(unsigned(q_df))) & " "
          & integer'image(to_integer(unsigned(q_beh))) & "  tc = "
          & to_string(tc_str) & LF);
      if not ok then err := err + 1; write(output, "  ^ FAIL"
          & LF); end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
