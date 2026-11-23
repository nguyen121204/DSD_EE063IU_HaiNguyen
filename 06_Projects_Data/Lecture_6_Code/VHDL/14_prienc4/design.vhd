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

-- ================= design: 14_prienc4 =================
library ieee;
use ieee.std_logic_1164.all;
entity prienc4 is
  port (d0, d1, d2, d3 : in  std_logic;
        y1, y0, v      : out std_logic);
end entity prienc4;
architecture structural of prienc4 is
  signal d2_n, w : std_logic;
begin
  g1: entity work.or2  port map (d2, d3, y1);         -- y1 = d3 + d2
  g2: entity work.inv  port map (d2, d2_n);
  g3: entity work.and2 port map (d1, d2_n, w);
  g4: entity work.or2  port map (d3, w, y0);          -- y0 = d3 + d1.d2'
  g5: entity work.or4  port map (d0, d1, d2, d3, v);  -- valid
end architecture structural;
architecture dataflow of prienc4 is
begin
  y1 <= d3 or d2;
  y0 <= d3 or (d1 and not d2);
  v  <= d0 or d1 or d2 or d3;
end architecture dataflow;
architecture behavioral of prienc4 is
begin
  process (all)
  begin
    v <= '1';
    if    d3 = '1' then y1 <= '1'; y0 <= '1';
    elsif d2 = '1' then y1 <= '1'; y0 <= '0';
    elsif d1 = '1' then y1 <= '0'; y0 <= '1';
    elsif d0 = '1' then y1 <= '0'; y0 <= '0';
    else                y1 <= '0'; y0 <= '0'; v <= '0';
    end if;
  end process;
end architecture behavioral;
