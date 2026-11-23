library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal bin, gin : std_logic_vector(3 downto 0);
  signal gray_str, gray_df,
      gray_beh : std_logic_vector(3 downto 0);
  signal bout_str, bout_df,
      bout_beh : std_logic_vector(3 downto 0);
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.gray4(structural)
        port map (bin, gray_str, gin, bout_str);
  u2: entity work.gray4(dataflow)
        port map (bin, gray_df, gin, bout_df);
  u3: entity work.gray4(behavioral)
        port map (bin, gray_beh, gin, bout_beh);
  stim: process
    variable v   : std_logic_vector(7 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_gray : std_logic_vector(3 downto 0);
    variable e_bout : std_logic_vector(3 downto 0);
    variable bb : std_logic_vector(3 downto 0);
  begin
    for n in 0 to 255 loop
      v := std_logic_vector(to_unsigned(n, 8));
      bin <= v(7 downto 4);  gin <= v(3 downto 0);
      wait for 10 ns;
      e_gray := bin xor ('0' & bin(3 downto 1));
      bb(3) := gin(3);
      for i in 2 downto 0 loop bb(i) := bb(i+1) xor gin(i);
      end loop;
      e_bout := bb;
      ok := gray_str = e_gray
        and gray_df = e_gray
        and gray_beh = e_gray
        and bout_str = e_bout
        and bout_df = e_bout
        and bout_beh = e_bout;
      if n = 0 or n = 17 or n = 35 or n = 50 or n = 70 or n = 87
          or n = 101 or n = 116 or n = 140 or n = 157 or n = 175
          or n = 190 or n = 202 or n = 219 or n = 233 or n = 248
          or not ok then
        write(output, "bin = " & to_string(bin) & "  gray = "
            & to_string(gray_str) & "  |  gin = " & to_string(gin)
            & "  bout = " & to_string(bout_str) & "  "
            & pass_fail(ok) & LF);
      end if;
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 256 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
