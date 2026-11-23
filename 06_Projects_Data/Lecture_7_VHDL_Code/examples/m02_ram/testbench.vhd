library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal we : std_logic := '0';
  signal addr : std_logic_vector(2 downto 0) := (others => '0');
  signal din : std_logic_vector(3 downto 0) := (others => '0');
  signal dout_str, dout_df, dout_beh,
      e_dout : std_logic_vector(3 downto 0);
  type mem_t is array (0 to 7) of std_logic_vector(3 downto 0);
  signal emem : mem_t := (others => "0000");
begin
  u1: entity work.ram8x4(structural)
        port map (clk, we, addr, din, dout_str);
  u2: entity work.ram8x4(dataflow)
        port map (clk, we, addr, din, dout_df);
  u3: entity work.ram8x4(behavioral)
        port map (clk, we, addr, din, dout_beh);
  clk <= not clk after 5 ns;                -- 10 ns clock
  ref: process (clk, rst)                  -- reference model
  begin
    if rst = '1' then
      null;
    elsif rising_edge(clk) then
      if we = '1' then emem(to_integer(unsigned(addr))) <= din;
      end if;
    end if;
  end process;
  e_dout <= emem(to_integer(unsigned(addr)));
  stim: process
    variable err : natural := 0;
    variable ok  : boolean;
  begin
    wait for 12 ns;  rst <= '0';             -- release reset
    for n in 0 to 15 loop
      wait until falling_edge(clk);  wait for 1 ns;
      if n < 8 then                         -- write 8 words
        we <= '1'; addr <= std_logic_vector(to_unsigned(n, 3));
        din <= std_logic_vector(to_unsigned((3 * n + 2) mod 16,
            4));
      else                        -- read back, reverse order
        we <= '0';
        addr <= std_logic_vector(to_unsigned(15 - n, 3));
      end if;
      wait until rising_edge(clk);   wait for 1 ns;
      ok := dout_str = e_dout
        and dout_df = e_dout
        and dout_beh = e_dout;
      write(output, "we = " & to_string(we) & "  addr = "
          & integer'image(to_integer(unsigned(addr))) & "  din = "
          & to_string(din) & "  dout = " & to_string(dout_str)
          & " " & to_string(dout_df) & " " & to_string(dout_beh)
          & LF);
      if not ok then err := err + 1; write(output, "  ^ FAIL"
          & LF); end if;
    end loop;
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
