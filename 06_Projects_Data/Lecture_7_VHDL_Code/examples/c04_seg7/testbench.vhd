library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal bcd : std_logic_vector(3 downto 0);
  signal seg_str, seg_df, seg_beh : std_logic_vector(6 downto 0);
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.seg7(structural)
        port map (bcd, seg_str);
  u2: entity work.seg7(dataflow)
        port map (bcd, seg_df);
  u3: entity work.seg7(behavioral)
        port map (bcd, seg_beh);
  stim: process
    variable v   : std_logic_vector(3 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_seg : std_logic_vector(6 downto 0);
  begin
    for n in 0 to 15 loop
      v := std_logic_vector(to_unsigned(n, 4));
      bcd <= v(3 downto 0);
      wait for 10 ns;
      case to_integer(unsigned(bcd)) is
        when 0 => e_seg := "1111110";
        when 1 => e_seg := "0110000";
        when 2 => e_seg := "1101101";
        when 3 => e_seg := "1111001";
        when 4 => e_seg := "0110011";
        when 5 => e_seg := "1011011";
        when 6 => e_seg := "1011111";
        when 7 => e_seg := "1110000";
        when 8 => e_seg := "1111111";
        when 9 => e_seg := "1111011";
        when others => e_seg := "0000000";
      end case;
      ok := seg_str = e_seg
        and seg_df = e_seg
        and seg_beh = e_seg;
      write(output, "bcd = " & to_string(bcd) & "  abcdefg = "
          & to_string(seg_str) & "  " & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 16 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
