library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal d : std_logic := '0';
  signal en : std_logic := '0';
  signal q_str, q_df, q_beh, e_q : std_logic;
  signal eq : std_logic;
begin
  u1: entity work.dffe(structural)
        port map (d, en, clk, rst, q_str);
  u2: entity work.dffe(dataflow)
        port map (d, en, clk, rst, q_df);
  u3: entity work.dffe(behavioral)
        port map (d, en, clk, rst, q_beh);
  clk <= not clk after 5 ns;                -- 10 ns clock
  ref: process (clk, rst)                  -- reference model
  begin
    if rst = '1' then
      eq <= '0';
    elsif rising_edge(clk) then
      if en = '1' then eq <= d; end if;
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
      case n mod 4 is
        when 0 => d <= '1';
            when 1 => d <= '0';
            when 2 => d <= '1';
            when others => d <= not d;
      end case;
      if n >= 4 and n < 8 then en <= '0'; else en <= '1'; end if;
      wait until rising_edge(clk);   wait for 1 ns;
      ok := q_str = e_q
        and q_df = e_q
        and q_beh = e_q;
      write(output, "d en = " & to_string(d) & to_string(en)
          & "  q = " & to_string(q_str) & to_string(q_df)
          & to_string(q_beh) & LF);
      if not ok then err := err + 1; write(output, "  ^ FAIL"
          & LF); end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
