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

-- ================= design: 13_enc8 =================
library ieee;
use ieee.std_logic_1164.all;
entity enc8 is
  port (d : in  std_logic_vector(7 downto 0);
        y : out std_logic_vector(2 downto 0));
end entity enc8;
architecture structural of enc8 is
begin
  g0: entity work.or4 port map (d(1), d(3), d(5), d(7), y(0));
  g1: entity work.or4 port map (d(2), d(3), d(6), d(7), y(1));
  g2: entity work.or4 port map (d(4), d(5), d(6), d(7), y(2));
end architecture structural;
architecture dataflow of enc8 is
begin
  y(0) <= d(1) or d(3) or d(5) or d(7);
  y(1) <= d(2) or d(3) or d(6) or d(7);
  y(2) <= d(4) or d(5) or d(6) or d(7);
end architecture dataflow;
architecture behavioral of enc8 is
begin
  process (all)
  begin
    case d is
      when "00000001" => y <= "000";
      when "00000010" => y <= "001";
      when "00000100" => y <= "010";
      when "00001000" => y <= "011";
      when "00010000" => y <= "100";
      when "00100000" => y <= "101";
      when "01000000" => y <= "110";
      when "10000000" => y <= "111";
      when others     => y <= "000";   -- invalid input
    end case;
  end process;
end architecture behavioral;
