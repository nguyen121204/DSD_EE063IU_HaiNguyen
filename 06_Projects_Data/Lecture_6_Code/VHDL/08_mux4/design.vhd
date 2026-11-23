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

-- ================= design: 08_mux4 =================
library ieee;
use ieee.std_logic_1164.all;
entity mux4 is
  port (i0, i1, i2, i3, s1, s0 : in  std_logic;
        y                      : out std_logic);
end entity mux4;
architecture structural of mux4 is
  signal s1_n, s0_n, w0, w1, w2, w3 : std_logic;
begin
  g1: entity work.inv  port map (s1, s1_n);
  g2: entity work.inv  port map (s0, s0_n);
  g3: entity work.and3 port map (i0, s1_n, s0_n, w0);
  g4: entity work.and3 port map (i1, s1_n, s0,   w1);
  g5: entity work.and3 port map (i2, s1,   s0_n, w2);
  g6: entity work.and3 port map (i3, s1,   s0,   w3);
  g7: entity work.or4  port map (w0, w1, w2, w3, y);
end architecture structural;
architecture dataflow of mux4 is
  signal sel : std_logic_vector(1 downto 0);
begin
  sel <= s1 & s0;
  with sel select                     -- selected assignment
    y <= i0 when "00",
         i1 when "01",
         i2 when "10",
         i3 when others;
end architecture dataflow;
architecture behavioral of mux4 is
begin
  process (all)
    variable sel : std_logic_vector(1 downto 0);
  begin
    sel := s1 & s0;
    case sel is
      when "00"   => y <= i0;
      when "01"   => y <= i1;
      when "10"   => y <= i2;
      when others => y <= i3;
    end case;
  end process;
end architecture behavioral;
