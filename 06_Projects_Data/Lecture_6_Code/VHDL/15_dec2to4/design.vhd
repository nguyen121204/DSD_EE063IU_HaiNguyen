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

-- ================= design: 15_dec2to4 =================
library ieee;
use ieee.std_logic_1164.all;
entity dec2to4 is
  port (a1, a0         : in  std_logic;
        d0, d1, d2, d3 : out std_logic);
end entity dec2to4;
architecture structural of dec2to4 is
  signal a1_n, a0_n : std_logic;
begin
  g1: entity work.inv  port map (a1, a1_n);
  g2: entity work.inv  port map (a0, a0_n);
  g3: entity work.and2 port map (a1_n, a0_n, d0);
  g4: entity work.and2 port map (a1_n, a0,   d1);
  g5: entity work.and2 port map (a1,   a0_n, d2);
  g6: entity work.and2 port map (a1,   a0,   d3);
end architecture structural;
architecture dataflow of dec2to4 is
begin
  d0 <= (not a1) and (not a0);
  d1 <= (not a1) and a0;
  d2 <= a1 and (not a0);
  d3 <= a1 and a0;
end architecture dataflow;
architecture behavioral of dec2to4 is
begin
  process (all)
    variable a : std_logic_vector(1 downto 0);
    variable d : std_logic_vector(3 downto 0);
  begin
    a := a1 & a0;
    case a is
      when "00"   => d := "0001";
      when "01"   => d := "0010";
      when "10"   => d := "0100";
      when others => d := "1000";
    end case;
    d3 <= d(3); d2 <= d(2); d1 <= d(1); d0 <= d(0);
  end process;
end architecture behavioral;
