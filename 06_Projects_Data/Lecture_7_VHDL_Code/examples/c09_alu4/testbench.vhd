library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal a, b : std_logic_vector(3 downto 0);
  signal op : std_logic_vector(2 downto 0);
  signal y_str, y_df, y_beh : std_logic_vector(3 downto 0);
  signal carry_str, carry_df, carry_beh : std_logic;
  signal zero_str, zero_df, zero_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.alu4(structural)
        port map (a, b, op, y_str, carry_str, zero_str);
  u2: entity work.alu4(dataflow)
        port map (a, b, op, y_df, carry_df, zero_df);
  u3: entity work.alu4(behavioral)
        port map (a, b, op, y_beh, carry_beh, zero_beh);
  stim: process
    variable v   : std_logic_vector(10 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_y : std_logic_vector(3 downto 0);
    variable e_carry : std_logic;
    variable e_zero : std_logic;
    variable t : unsigned(4 downto 0);
  begin
    for n in 0 to 2047 loop
      v := std_logic_vector(to_unsigned(n, 11));
      a <= v(10 downto 7);
      b <= v(6 downto 3);
      op <= v(2 downto 0);
      wait for 10 ns;
      e_carry := '0';
      case op is
        when "000" => t := ('0' & unsigned(a)) + unsigned(b);
                      e_y := std_logic_vector(t(3 downto 0));
                      e_carry := t(4);
        when "001" => t := ('0' & unsigned(a)) - unsigned(b);
                      e_y := std_logic_vector(t(3 downto 0));
                      e_carry := not t(4);
        when "010" => e_y := a and b;
        when "011" => e_y := a or b;
        when "100" => e_y := a xor b;
        when "101" => e_y := not a;
        when "110" => e_y := a(2 downto 0) & '0'; e_carry := a(3);
        when others => e_y := '0' & a(3 downto 1);
            e_carry := a(0);
      end case;
      if e_y = "0000" then e_zero := '1';
      else e_zero := '0'; end if;
      ok := y_str = e_y
        and y_df = e_y
        and y_beh = e_y
        and carry_str = e_carry
        and carry_df = e_carry
        and carry_beh = e_carry
        and zero_str = e_zero
        and zero_df = e_zero
        and zero_beh = e_zero;
      if n = 681 or n = 1456 or n = 1457 or n = 1458 or n = 1459
          or n = 1460 or n = 1461 or n = 1462 or n = 1463
          or not ok then
        write(output, "a = " & to_string(a) & " b = "
            & to_string(b) & " op = " & to_string(op) & "  y = "
            & to_string(y_str) & " c z = " & to_string(carry_str)
            & to_string(zero_str) & "  " & pass_fail(ok) & LF);
      end if;
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 2048 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
