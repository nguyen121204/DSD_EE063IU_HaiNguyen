library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal ring_str, ring_df, ring_beh,
      e_ring : std_logic_vector(3 downto 0);
  signal john_str, john_df, john_beh,
      e_john : std_logic_vector(3 downto 0);
  signal er, ej : std_logic_vector(3 downto 0);
begin
  u1: entity work.ringjohn(structural)
        port map (clk, rst, ring_str, john_str);
  u2: entity work.ringjohn(dataflow)
        port map (clk, rst, ring_df, john_df);
  u3: entity work.ringjohn(behavioral)
        port map (clk, rst, ring_beh, john_beh);
  clk <= not clk after 5 ns;                -- 10 ns clock
  ref: process (clk, rst)                  -- reference model
  begin
    if rst = '1' then
      er <= "0001";  ej <= "0000";
    elsif rising_edge(clk) then
      er <= er(2 downto 0) & er(3);
      ej <= ej(2 downto 0) & not ej(3);
    end if;
  end process;
  e_ring <= er;  e_john <= ej;
  stim: process
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    wait for 12 ns;  rst <= '0';             -- release reset
    for n in 0 to 9 loop
      wait until falling_edge(clk);  wait for 1 ns;
      null;
      wait until rising_edge(clk);   wait for 1 ns;
      ok := ring_str = e_ring
        and ring_df = e_ring
        and ring_beh = e_ring
        and john_str = e_john
        and john_df = e_john
        and john_beh = e_john;
      write(output, "ring = " & to_string(ring_str) & "  john = "
          & to_string(john_str) & LF);
      if not ok then err := err + 1; write(output, "  ^ FAIL"
          & LF); end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
