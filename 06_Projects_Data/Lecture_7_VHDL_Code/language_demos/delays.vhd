library ieee;
use ieee.std_logic_1164.all;
entity delays is end entity;
architecture demo of delays is
  signal a, y_inertial, y_transport : std_logic := '0';
begin
  y_inertial  <= a after 5 ns;              -- pulses < 5 ns are swallowed
  y_transport <= transport a after 5 ns;    -- every pulse is delayed
  stim: process
  begin
    wait for 10 ns;  a <= '1';  wait for 3 ns;  a <= '0';   -- 3 ns pulse
    wait for 10 ns;  a <= '1';  wait for 8 ns;  a <= '0';   -- 8 ns pulse
    wait for 20 ns;  std.env.finish;
  end process;
end architecture;
