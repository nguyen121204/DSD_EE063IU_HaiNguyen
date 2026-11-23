library ieee;
use ieee.std_logic_1164.all;
package my_pkg is                                   -- declarations
  constant BUS_W : positive := 8;
  subtype word_t is std_logic_vector(BUS_W-1 downto 0);
  function parity (v : std_logic_vector) return std_logic;
  procedure swap (signal a, b : inout word_t);
end package my_pkg;

package body my_pkg is                              -- implementations
  function parity (v : std_logic_vector) return std_logic is
    variable p : std_logic := '0';
  begin
    for i in v'range loop p := p xor v(i); end loop;
    return p;
  end function;
  procedure swap (signal a, b : inout word_t) is
    variable t : word_t;
  begin
    t := a;  a <= b;  b <= t;
  end procedure;
end package body my_pkg;

library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;
use work.my_pkg.all;                                -- use the package
entity pkg_demo is end entity;
architecture demo of pkg_demo is
  signal x : word_t := x"0F";
  signal y : word_t := x"07";
begin
  process
  begin
    write(output, "parity(x""0F"") = " & to_string(parity(x)) &
                  "   parity(x""07"") = " & to_string(parity(y)) & LF);
    swap(x, y);  wait for 1 ns;
    write(output, "after swap: x = " & to_hstring(x) & "  y = " & to_hstring(y) & LF);
    wait;
  end process;
end architecture;
