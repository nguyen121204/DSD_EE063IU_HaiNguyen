library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal x : std_logic := '0';
  signal z_str, z_df, z_beh, e_z : std_logic;
  type st_t is (A, B, C, D);
  signal es : st_t;
  constant PAT : std_logic_vector := "01011011010110111011";
begin
  u1: entity work.mealy1011(structural)
        port map (clk, rst, x, z_str);
  u2: entity work.mealy1011(dataflow)
        port map (clk, rst, x, z_df);
  u3: entity work.mealy1011(behavioral)
        port map (clk, rst, x, z_beh);
  clk <= not clk after 5 ns;                -- 10 ns clock
  ref: process (clk, rst)                  -- reference model
  begin
    if rst = '1' then
      es <= A;
    elsif rising_edge(clk) then
      case es is
        when A => if x = '1' then es <= B; end if;
        when B => if x = '0' then es <= C; end if;
        when C => if x = '1' then es <= D; else es <= A; end if;
        when D => if x = '1' then es <= B; else es <= C; end if;
      end case;
    end if;
  end process;
  e_z <= '1' when es = D and x = '1' else '0';
  stim: process
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    wait for 12 ns;  rst <= '0';             -- release reset
    for n in 0 to 19 loop
      wait until falling_edge(clk);  wait for 1 ns;
      x <= PAT(PAT'high - n);
      wait for 2 ns;                 -- Mealy: before the edge
      ok := z_str = e_z
        and z_df = e_z
        and z_beh = e_z;
      write(output, "x = " & to_string(x) & "  z = "
          & to_string(z_str) & to_string(z_df) & to_string(z_beh)
          & LF);
      wait until rising_edge(clk);
      if not ok then err := err + 1; write(output, "  ^ FAIL"
          & LF); end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
