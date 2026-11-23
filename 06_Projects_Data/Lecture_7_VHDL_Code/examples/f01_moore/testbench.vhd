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
  type st_t is (S0, S1, S10, S101, S1011);
  signal es : st_t;
  constant PAT : std_logic_vector := "01011011010110111011";
begin
  u1: entity work.moore1011(structural)
        port map (clk, rst, x, z_str);
  u2: entity work.moore1011(dataflow)
        port map (clk, rst, x, z_df);
  u3: entity work.moore1011(behavioral)
        port map (clk, rst, x, z_beh);
  clk <= not clk after 5 ns;                -- 10 ns clock
  ref: process (clk, rst)                  -- reference model
  begin
    if rst = '1' then
      es <= S0;
    elsif rising_edge(clk) then
      case es is
        when S0    => if x = '1' then es <= S1;    end if;
        when S1    => if x = '0' then es <= S10;   end if;
        when S10   => if x = '1' then es <= S101;
            else es <= S0;
            end if;
        when S101  => if x = '1' then es <= S1011;
            else es <= S10;
            end if;
        when S1011 => if x = '1' then es <= S1;
            else es <= S10;
            end if;
      end case;
    end if;
  end process;
  e_z <= '1' when es = S1011 else '0';
  stim: process
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    wait for 12 ns;  rst <= '0';             -- release reset
    for n in 0 to 19 loop
      wait until falling_edge(clk);  wait for 1 ns;
      x <= PAT(PAT'high - n);
      wait until rising_edge(clk);   wait for 1 ns;
      ok := z_str = e_z
        and z_df = e_z
        and z_beh = e_z;
      write(output, "x = " & to_string(x) & "  z = "
          & to_string(z_str) & to_string(z_df) & to_string(z_beh)
          & LF);
      if not ok then err := err + 1; write(output, "  ^ FAIL"
          & LF); end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
