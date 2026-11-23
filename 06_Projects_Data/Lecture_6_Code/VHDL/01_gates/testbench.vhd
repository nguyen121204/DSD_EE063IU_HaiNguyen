library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;            -- a testbench has no ports

architecture sim of tb is
  signal a, b : std_logic;
  signal y_and_str, y_and_df, y_and_beh : std_logic;
  signal y_or_str, y_or_df, y_or_beh : std_logic;
  signal y_not_str, y_not_df, y_not_beh : std_logic;
  signal y_nand_str, y_nand_df, y_nand_beh : std_logic;
  signal y_nor_str, y_nor_df, y_nor_beh : std_logic;
  signal y_xor_str, y_xor_df, y_xor_beh : std_logic;
  signal y_xnor_str, y_xnor_df, y_xnor_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.gates(structural) port map (a, b, y_and_str, y_or_str, y_not_str, y_nand_str, y_nor_str, y_xor_str, y_xnor_str);
  u2: entity work.gates(dataflow) port map (a, b, y_and_df, y_or_df, y_not_df, y_nand_df, y_nor_df, y_xor_df, y_xnor_df);
  u3: entity work.gates(behavioral) port map (a, b, y_and_beh, y_or_beh, y_not_beh, y_nand_beh, y_nor_beh, y_xor_beh, y_xnor_beh);
  stim: process
    variable v   : std_logic_vector(1 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    for n in 0 to 3 loop
      v := std_logic_vector(to_unsigned(n, 2));
      a <= v(1);  b <= v(0);
      wait for 10 ns;
      ok := (y_and_str = (a and b)) and (y_and_df = (a and b)) and (y_and_beh = (a and b)) and
            (y_or_str = (a or b)) and (y_or_df = (a or b)) and (y_or_beh = (a or b)) and
            (y_not_str = (not a)) and (y_not_df = (not a)) and (y_not_beh = (not a)) and
            (y_nand_str = (a nand b)) and (y_nand_df = (a nand b)) and (y_nand_beh = (a nand b)) and
            (y_nor_str = (a nor b)) and (y_nor_df = (a nor b)) and (y_nor_beh = (a nor b)) and
            (y_xor_str = (a xor b)) and (y_xor_df = (a xor b)) and (y_xor_beh = (a xor b)) and
            (y_xnor_str = (a xnor b)) and (y_xnor_df = (a xnor b)) and (y_xnor_beh = (a xnor b));
      write(output, "inputs " & to_string(v) & " : " & pass_fail(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
