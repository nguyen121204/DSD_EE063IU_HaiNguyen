library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal d : std_logic_vector(7 downto 0);
  signal pin : std_logic;
  signal par_str, par_df, par_beh : std_logic;
  signal err_str, err_df, err_beh : std_logic;
  function pass_fail(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.parity(structural) generic map (N => 8)
        port map (d, pin, par_str, err_str);
  u2: entity work.parity(dataflow) generic map (N => 8)
        port map (d, pin, par_df, err_df);
  u3: entity work.parity(behavioral) generic map (N => 8)
        port map (d, pin, par_beh, err_beh);
  stim: process
    variable v   : std_logic_vector(8 downto 0);
    variable err : natural := 0;
    variable ok  : boolean;
    variable e_par : std_logic;
    variable e_err : std_logic;
    variable pp : std_logic;
  begin
    for n in 0 to 511 loop
      v := std_logic_vector(to_unsigned(n, 9));
      d <= v(8 downto 1);  pin <= v(0);
      wait for 10 ns;
      pp := '0';
      for i in 0 to 7 loop pp := pp xor d(i); end loop;
      e_par := pp;  e_err := pp xor pin;
      ok := par_str = e_par
        and par_df = e_par
        and par_beh = e_par
        and err_str = e_err
        and err_df = e_err
        and err_beh = e_err;
      if n = 0 or n = 1 or n = 2 or n = 3 or n = 210 or n = 211
          or n = 258 or n = 510 or n = 511 or not ok then
        write(output, "d = " & to_string(d) & "  pin = "
            & to_string(pin) & "  par = " & to_string(par_str)
            & "  err = " & to_string(err_str) & "  "
            & pass_fail(ok) & LF);
      end if;
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 512 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
