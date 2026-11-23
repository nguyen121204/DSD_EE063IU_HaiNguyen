-- gates.vhd : small gate library used by the structural architectures
-- (VHDL has no built-in gate primitives like Verilog's and/or/xor)
library ieee; use ieee.std_logic_1164.all;
entity inv is port (a : in std_logic; y : out std_logic); end entity;
architecture rtl of inv is begin y <= not a; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity buf1 is port (a : in std_logic; y : out std_logic); end entity;
architecture rtl of buf1 is begin y <= a; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity and2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of and2 is begin y <= a and b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity and3 is port (a, b, c : in std_logic; y : out std_logic); end entity;
architecture rtl of and3 is begin y <= a and b and c; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity and4 is port (a, b, c, d : in std_logic; y : out std_logic); end entity;
architecture rtl of and4 is begin y <= a and b and c and d; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity or2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of or2 is begin y <= a or b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity or3 is port (a, b, c : in std_logic; y : out std_logic); end entity;
architecture rtl of or3 is begin y <= a or b or c; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity or4 is port (a, b, c, d : in std_logic; y : out std_logic); end entity;
architecture rtl of or4 is begin y <= a or b or c or d; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity or8 is port (a : in std_logic_vector(7 downto 0); y : out std_logic); end entity;
architecture rtl of or8 is begin y <= or a; end architecture;   -- VHDL-2008 reduction

library ieee; use ieee.std_logic_1164.all;
entity nand2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of nand2 is begin y <= a nand b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity nor2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of nor2 is begin y <= a nor b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity xor2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of xor2 is begin y <= a xor b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity xor3 is port (a, b, c : in std_logic; y : out std_logic); end entity;
architecture rtl of xor3 is begin y <= a xor b xor c; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity xnor2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of xnor2 is begin y <= a xnor b; end architecture;

-- ================= design: 16_dec3to8 =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity dec3to8 is
  port (a  : in  std_logic_vector(2 downto 0);
        en : in  std_logic;
        y  : out std_logic_vector(7 downto 0));
end entity dec3to8;
architecture structural of dec3to8 is
  signal an : std_logic_vector(2 downto 0);
begin
  n0: entity work.inv  port map (a(0), an(0));
  n1: entity work.inv  port map (a(1), an(1));
  n2: entity work.inv  port map (a(2), an(2));
  g0: entity work.and4 port map (en, an(2), an(1), an(0), y(0));
  g1: entity work.and4 port map (en, an(2), an(1), a(0),  y(1));
  g2: entity work.and4 port map (en, an(2), a(1),  an(0), y(2));
  g3: entity work.and4 port map (en, an(2), a(1),  a(0),  y(3));
  g4: entity work.and4 port map (en, a(2),  an(1), an(0), y(4));
  g5: entity work.and4 port map (en, a(2),  an(1), a(0),  y(5));
  g6: entity work.and4 port map (en, a(2),  a(1),  an(0), y(6));
  g7: entity work.and4 port map (en, a(2),  a(1),  a(0),  y(7));
end architecture structural;
architecture dataflow of dec3to8 is
begin
  y <= std_logic_vector(shift_left(to_unsigned(1, 8),
                                   to_integer(unsigned(a))))
       when en = '1' else (others => '0');
end architecture dataflow;
architecture behavioral of dec3to8 is
begin
  process (all)
  begin
    if en = '0' then y <= "00000000";
    else
      case a is
        when "000" => y <= "00000001";  when "001" => y <= "00000010";
        when "010" => y <= "00000100";  when "011" => y <= "00001000";
        when "100" => y <= "00010000";  when "101" => y <= "00100000";
        when "110" => y <= "01000000";  when others => y <= "10000000";
      end case;
    end if;
  end process;
end architecture behavioral;
