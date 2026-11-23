library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;
architecture sim of tb is
  signal s, r : std_logic := '0';
  signal o1, o2, o3 : std_logic_vector(1 downto 0);      -- q & qn
  type seq_t is array (0 to 7) of std_logic_vector(1 downto 0);
  -- s r : reset, hold, set, hold, reset, hold, invalid, reset
  constant seq : seq_t := ("01", "00", "10", "00", "01", "00", "11", "01");
begin
  u1: entity work.sr_latch(structural) port map (s, r, o1(1), o1(0));
  u2: entity work.sr_latch(dataflow)   port map (s, r, o2(1), o2(0));
  u3: entity work.sr_latch(behavioral) port map (s, r, o3(1), o3(0));
  stim: process
    variable expd : std_logic_vector(1 downto 0) := "01";
    variable err  : natural := 0;
  begin
    for k in 0 to 7 loop
      s <= seq(k)(1);  r <= seq(k)(0);
      wait for 10 ns;
      case seq(k) is
        when "01" => expd := "01";
        when "10" => expd := "10";
        when "11" => expd := "00";
        when others => null;                              -- hold
      end case;
      write(output, "s r = " & to_string(seq(k)) & "  q qn = " & to_string(o1) & " "
                    & to_string(o2) & " " & to_string(o3) & "  expected " & to_string(expd) & LF);
      if o1 /= expd or o2 /= expd or o3 /= expd then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
