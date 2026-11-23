library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;            -- a testbench has no ports

architecture sim of tb is
  signal d : std_logic_vector(7 downto 0);
  signal y_str, y_df, y_beh : std_logic_vector(2 downto 0);
  function find_one(v : std_logic_vector) return natural is
  begin
    for k in v'range loop
      if v(k) = '1' then return k; end if;
    end loop;
    return 0;
  end function;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.enc8(structural) port map (d, y_str);
  u2: entity work.enc8(dataflow) port map (d, y_df);
  u3: entity work.enc8(behavioral) port map (d, y_beh);
  stim: process
    variable v   : std_logic_vector(7 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    for n in 0 to 7 loop
      case n is
        when 0 => v := "00000001";
        when 1 => v := "00000010";
        when 2 => v := "00000100";
        when 3 => v := "00001000";
        when 4 => v := "00010000";
        when 5 => v := "00100000";
        when 6 => v := "01000000";
        when others => v := "10000000";
      end case;
      d <= v(7 downto 0);
      wait for 10 ns;
      ok := (y_str = (std_logic_vector(to_unsigned(find_one(d), 3)))) and (y_df = (std_logic_vector(to_unsigned(find_one(d), 3)))) and (y_beh = (std_logic_vector(to_unsigned(find_one(d), 3))));
      write(output, "inputs " & to_string(v) & " : " & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
