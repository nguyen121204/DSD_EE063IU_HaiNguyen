library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal j : std_logic := '0';
  signal k : std_logic := '0';
  signal q_str, q_df, q_beh, e_q : std_logic;
  signal qn_str, qn_df, qn_beh, e_qn : std_logic;
  signal eq : std_logic;
begin
  u1: entity work.jkff(structural)
        port map (j, k, clk, rst, q_str, qn_str);
  u2: entity work.jkff(dataflow)
        port map (j, k, clk, rst, q_df, qn_df);
  u3: entity work.jkff(behavioral)
        port map (j, k, clk, rst, q_beh, qn_beh);
  clk <= not clk after 5 ns;                -- 10 ns clock
  ref: process (clk, rst)                  -- reference model
  begin
    if rst = '1' then
      eq <= '0';
    elsif rising_edge(clk) then
      if j = '1' and k = '1' then eq <= not eq;
      elsif j = '1' then eq <= '1';
      elsif k = '1' then eq <= '0';
      end if;
    end if;
  end process;
  e_q <= eq;  e_qn <= not eq;
  stim: process
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    wait for 12 ns;  rst <= '0';             -- release reset
    for n in 0 to 8 loop
      wait until falling_edge(clk);  wait for 1 ns;
      case n is
        when 0 | 1 => j <= '1'; k <= '0';   -- set
        when 2     => j <= '0'; k <= '0';   -- hold
        when 3     => j <= '0'; k <= '1';   -- reset
        when others => j <= '1'; k <= '1';  -- toggle
      end case;
      wait until rising_edge(clk);   wait for 1 ns;
      ok := q_str = e_q
        and q_df = e_q
        and q_beh = e_q
        and qn_str = e_qn
        and qn_df = e_qn
        and qn_beh = e_qn;
      write(output, "j k = " & to_string(j) & to_string(k)
          & "  q = " & to_string(q_str) & to_string(q_df)
          & to_string(q_beh) & "  qn = " & to_string(qn_str)
          & LF);
      if not ok then err := err + 1; write(output, "  ^ FAIL"
          & LF); end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
