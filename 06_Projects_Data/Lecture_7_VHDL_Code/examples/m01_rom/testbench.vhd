library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal addr : std_logic_vector(2 downto 0);
  signal data_str, data_df,
      data_beh : std_logic_vector(3 downto 0);
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.rom8x4(structural)
        port map (addr, data_str);
  u2: entity work.rom8x4(dataflow)
        port map (addr, data_df);
  u3: entity work.rom8x4(behavioral)
        port map (addr, data_beh);
  stim: process
    variable v   : std_logic_vector(2 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_data : std_logic_vector(3 downto 0);
    type rom_t is array (0 to 7) of std_logic_vector(3 downto 0);
    constant FIB : rom_t := ("0000", "0001", "0001", "0010",
                             "0011", "0101", "1000", "1101");
  begin
    for n in 0 to 7 loop
      v := std_logic_vector(to_unsigned(n, 3));
      addr <= v(2 downto 0);
      wait for 10 ns;
      e_data := FIB(to_integer(unsigned(addr)));
      ok := data_str = e_data
        and data_df = e_data
        and data_beh = e_data;
      write(output, "addr = "
          & integer'image(to_integer(unsigned(addr)))
          & "  data = "
          & integer'image(to_integer(unsigned(data_str))) & " ("
          & to_string(data_str) & ")" & "  " & pass_fail(ok)
          & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 8 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
