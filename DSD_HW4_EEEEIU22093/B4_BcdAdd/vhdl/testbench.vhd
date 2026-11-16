-- Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal a, b : std_logic_vector(3 downto 0) := "0000";
  signal cin  : std_logic := '0';
  signal s_str, s_df, s_beh : std_logic_vector(3 downto 0);
  signal co_str, co_df, co_beh : std_logic;
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.bcdadd(structural) port map (a, b, cin, s_str, co_str);
  u2: entity work.bcdadd(dataflow)   port map (a, b, cin, s_df,  co_df);
  u3: entity work.bcdadd(behavioral) port map (a, b, cin, s_beh, co_beh);

  stim: process
    variable total  : integer;
    variable exp_s  : std_logic_vector(3 downto 0);
    variable exp_co : std_logic;
    variable ok     : boolean;
    variable err    : natural := 0;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P4_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);
    write(output, "a b cin | exp(c s) | str     df      beh     | status" & LF);
    for ia in 0 to 9 loop
      for ib in 0 to 9 loop
        for ic in 0 to 1 loop
          a <= std_logic_vector(to_unsigned(ia, 4));
          b <= std_logic_vector(to_unsigned(ib, 4));
          if ic = 1 then cin <= '1'; else cin <= '0'; end if;
          wait for 10 ns;
          total := ia + ib + ic;
          if (total / 10) = 1 then exp_co := '1'; else exp_co := '0'; end if;
          exp_s := std_logic_vector(to_unsigned(total mod 10, 4));
          ok := (co_str = exp_co) and (s_str = exp_s) and
                (co_df  = exp_co) and (s_df  = exp_s) and
                (co_beh = exp_co) and (s_beh = exp_s);
          if (not ok) or (ia = ib) then
            write(output, integer'image(ia) & " " & integer'image(ib) & " " & integer'image(ic)
                  & "   | " & to_string(exp_co) & " " & to_string(exp_s) & " | "
                  & to_string(co_str) & " " & to_string(s_str) & "   "
                  & to_string(co_df)  & " " & to_string(s_df)  & "   "
                  & to_string(co_beh) & " " & to_string(s_beh) & " | " & pf(ok) & LF);
          end if;
          if not ok then err := err + 1; end if;
        end loop;
      end loop;
    end loop;
    write(output, "checked 200 valid BCD input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
