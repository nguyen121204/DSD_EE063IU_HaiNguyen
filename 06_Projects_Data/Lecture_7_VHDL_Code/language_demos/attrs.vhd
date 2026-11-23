library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;
entity attrs is end entity;
architecture demo of attrs is
  signal v : std_logic_vector(7 downto 2) := "101100";
  type color_t is (RED, GREEN, BLUE);
begin
  process
  begin
    write(output, "v'left = " & integer'image(v'left) & "  v'right = " & integer'image(v'right)
      & "  v'length = " & integer'image(v'length) & LF);
    write(output, "v'high = " & integer'image(v'high) & "  v'low = " & integer'image(v'low)
      & "  v'ascending = " & boolean'image(v'ascending) & LF);
    write(output, "color_t'high = " & color_t'image(color_t'high)
      & "  color_t'val(1) = " & color_t'image(color_t'val(1)) & LF);
    wait;
  end process;
end architecture;
