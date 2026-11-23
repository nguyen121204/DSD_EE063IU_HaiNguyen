library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal duty : std_logic_vector(3 downto 0) := (others => '0');
  signal pwm_str, pwm_df, pwm_beh, e_pwm : std_logic;
  signal ec : unsigned(3 downto 0);
  signal ep : std_logic;
begin
  u1: entity work.pwm4(structural)
        port map (clk, rst, duty, pwm_str);
  u2: entity work.pwm4(dataflow)
        port map (clk, rst, duty, pwm_df);
  u3: entity work.pwm4(behavioral)
        port map (clk, rst, duty, pwm_beh);
  clk <= not clk after 5 ns;                -- 10 ns clock
  ref: process (clk, rst)                  -- reference model
  begin
    if rst = '1' then
      ec <= (others => '0');  ep <= '0';
    elsif rising_edge(clk) then
      if ec < unsigned(duty) then ep <= '1';
      else ep <= '0';
      end if;
      ec <= ec + 1;
    end if;
  end process;
  e_pwm <= ep;
  stim: process
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    wait for 12 ns;  rst <= '0';             -- release reset
    for n in 0 to 63 loop
      wait until falling_edge(clk);  wait for 1 ns;
      if n < 32 then duty <= "0100";   -- 25 %
      else           duty <= "1100";   -- 75 %
      end if;
      wait until rising_edge(clk);   wait for 1 ns;
      ok := pwm_str = e_pwm
        and pwm_df = e_pwm
        and pwm_beh = e_pwm;
      write(output, "duty = "
          & integer'image(to_integer(unsigned(duty))) & "  pwm = "
          & to_string(pwm_str) & to_string(pwm_df)
          & to_string(pwm_beh) & LF);
      if not ok then err := err + 1; write(output, "  ^ FAIL"
          & LF); end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
