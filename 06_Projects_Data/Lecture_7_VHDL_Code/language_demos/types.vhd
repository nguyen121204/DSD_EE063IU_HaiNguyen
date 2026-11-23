library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity types is end entity;
architecture demo of types is
  type state_t is (IDLE, RUN, STOP);                 -- enumerated
  subtype byte_t is std_logic_vector(7 downto 0);    -- subtype
  type regfile_t is array (0 to 3) of byte_t;        -- array of vectors
  type pixel_t is record                             -- record
    r, g, b : natural range 0 to 255;
  end record;
  constant WIDTH : positive := 8;
begin
  process
    variable st  : state_t := RUN;
    variable rf  : regfile_t := (others => x"00");
    variable px  : pixel_t := (r => 255, g => 128, b => 0);
    variable u   : unsigned(7 downto 0);
    variable s   : signed(7 downto 0);
    variable i   : integer;
    variable t   : time := 2 us;
  begin
    rf(1) := x"A5";                                  -- hex literal
    u := unsigned(rf(1));                            -- slv -> unsigned
    s := signed(rf(1));                              -- slv -> signed
    i := to_integer(u);                              -- unsigned -> integer
    write(output, "state'pos(RUN) = " & integer'image(state_t'pos(st)) & LF);
    write(output, "rf(1) = " & to_hstring(rf(1)) & "  as unsigned = "
                  & integer'image(i) & "  as signed = "
                  & integer'image(to_integer(s)) & LF);
    write(output, "px.g = " & integer'image(px.g) & "  t = " & to_string(t, us) & LF);
    write(output, "to_unsigned(13, 4) = " & to_string(to_unsigned(13, 4))
                  & "  byte_t'length = " & integer'image(byte_t'length) & LF);
    wait;
  end process;
end architecture;
