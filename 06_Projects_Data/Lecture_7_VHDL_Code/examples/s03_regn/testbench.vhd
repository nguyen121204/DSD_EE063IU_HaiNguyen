library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal d : std_logic_vector(7 downto 0) := (others => '0');
  signal load : std_logic := '0';
  signal clr : std_logic := '0';
  signal q_str, q_df, q_beh, e_q : std_logic_vector(7 downto 0);
  signal eq : std_logic_vector(7 downto 0);
begin
  u1: entity work.regn(structural) generic map (N => 8)
        port map (d, load, clr, clk, rst, q_str);
  u2: entity work.regn(dataflow) generic map (N => 8)
        port map (d, load, clr, clk, rst, q_df);
  u3: entity work.regn(behavioral) generic map (N => 8)
        port map (d, load, clr, clk, rst, q_beh);
  clk <= not clk after 5 ns;                -- 10 ns clock
  ref: process (clk, rst)                  -- reference model
  begin
    if rst = '1' then
      eq <= (others => '0');
    elsif rising_edge(clk) then
      if clr = '1' then eq <= (others => '0');
      elsif load = '1' then eq <= d;
      end if;
    end if;
  end process;
  e_q <= eq;
  stim: process
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    wait for 12 ns;  rst <= '0';             -- release reset
    for n in 0 to 10 loop
      wait until falling_edge(clk);  wait for 1 ns;
      d <= std_logic_vector(to_unsigned((n * 37 + 5) mod 256, 8));
      if n = 0 or n = 3 or n = 6 or n = 9 then load <= '1';
      else load <= '0';
      end if;
      if n = 5 or n = 9 then clr <= '1'; else clr <= '0'; end if;
      wait until rising_edge(clk);   wait for 1 ns;
      ok := q_str = e_q
        and q_df = e_q
        and q_beh = e_q;
      write(output, "d = " & to_hstring(d) & "  load clr = "
          & to_string(load) & to_string(clr) & "  q = "
          & to_hstring(q_str) & " " & to_hstring(q_df) & " "
          & to_hstring(q_beh) & LF);
      if not ok then err := err + 1; write(output, "  ^ FAIL"
          & LF); end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
