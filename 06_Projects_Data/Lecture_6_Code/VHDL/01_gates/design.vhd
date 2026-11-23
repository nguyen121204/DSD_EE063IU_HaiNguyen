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

-- ================= design: 01_gates =================
library ieee;
use ieee.std_logic_1164.all;
entity gates is
  port (a, b : in  std_logic;
        y_and, y_or, y_not, y_nand, y_nor, y_xor, y_xnor : out std_logic);
end entity gates;
architecture structural of gates is      -- gate library
begin
  g1: entity work.and2  port map (a, b, y_and);
  g2: entity work.or2   port map (a, b, y_or);
  g3: entity work.inv   port map (a,    y_not);
  g4: entity work.nand2 port map (a, b, y_nand);
  g5: entity work.nor2  port map (a, b, y_nor);
  g6: entity work.xor2  port map (a, b, y_xor);
  g7: entity work.xnor2 port map (a, b, y_xnor);
end architecture structural;
architecture dataflow of gates is
begin
  y_and  <= a and b;
  y_or   <= a or b;
  y_not  <= not a;
  y_nand <= a nand b;
  y_nor  <= a nor b;
  y_xor  <= a xor b;
  y_xnor <= a xnor b;
end architecture dataflow;
architecture behavioral of gates is
begin
  process (all)
  begin
    y_and  <= a and b;
    y_or   <= a or b;
    y_not  <= not a;
    y_nand <= a nand b;
    y_nor  <= a nor b;
    y_xor  <= a xor b;
    y_xnor <= a xnor b;
  end process;
end architecture behavioral;
