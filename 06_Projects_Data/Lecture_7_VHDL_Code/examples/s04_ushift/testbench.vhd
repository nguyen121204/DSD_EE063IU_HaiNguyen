library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal d : std_logic_vector(3 downto 0) := (others => '0');
  signal mode : std_logic_vector(1 downto 0) := (others => '0');
  signal sr_in : std_logic := '0';
  signal sl_in : std_logic := '0';
  signal q_str, q_df, q_beh, e_q : std_logic_vector(3 downto 0);
  signal eq : std_logic_vector(3 downto 0);
begin
  u1: entity work.ushift4(structural)
        port map (d, mode, sr_in, sl_in, clk, rst, q_str);
  u2: entity work.ushift4(dataflow)
        port map (d, mode, sr_in, sl_in, clk, rst, q_df);
  u3: entity work.ushift4(behavioral)
        port map (d, mode, sr_in, sl_in, clk, rst, q_beh);
  clk <= not clk after 5 ns;                -- 10 ns clock
  ref: process (clk, rst)                  -- reference model
  begin
    if rst = '1' then
      eq <= "0000";
    elsif rising_edge(clk) then
      case mode is
        when "01" => eq <= sr_in & eq(3 downto 1);
        when "10" => eq <= eq(2 downto 0) & sl_in;
        when "11" => eq <= d;
        when others => null;
      end case;
    end if;
  end process;
  e_q <= eq;
  stim: process
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    wait for 12 ns;  rst <= '0';             -- release reset
    for n in 0 to 11 loop
      wait until falling_edge(clk);  wait for 1 ns;
      d <= "1011";
      case n is
        when 0      => mode <= "11";                  -- load 1011
        when 1 to 4 => mode <= "01"; sr_in <= '0';    -- shift right
        when 5      => mode <= "11";                  -- load again
        when 6 to 9 => mode <= "10"; sl_in <= '1';  -- shift left
        when others => mode <= "00";                  -- hold
      end case;
      wait until rising_edge(clk);   wait for 1 ns;
      ok := q_str = e_q
        and q_df = e_q
        and q_beh = e_q;
      write(output, "mode = " & to_string(mode) & "  q = "
          & to_string(q_str) & " " & to_string(q_df) & " "
          & to_string(q_beh) & LF);
      if not ok then err := err + 1; write(output, "  ^ FAIL"
          & LF); end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
