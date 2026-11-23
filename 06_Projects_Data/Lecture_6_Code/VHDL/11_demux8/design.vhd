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

-- ================= design: 11_demux8 =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity demux8 is
  port (d : in  std_logic;
        s : in  std_logic_vector(2 downto 0);
        y : out std_logic_vector(7 downto 0));
end entity demux8;
architecture structural of demux8 is
  signal sn : std_logic_vector(2 downto 0);
begin
  n0: entity work.inv  port map (s(0), sn(0));
  n1: entity work.inv  port map (s(1), sn(1));
  n2: entity work.inv  port map (s(2), sn(2));
  a0: entity work.and4 port map (d, sn(2), sn(1), sn(0), y(0));
  a1: entity work.and4 port map (d, sn(2), sn(1), s(0),  y(1));
  a2: entity work.and4 port map (d, sn(2), s(1),  sn(0), y(2));
  a3: entity work.and4 port map (d, sn(2), s(1),  s(0),  y(3));
  a4: entity work.and4 port map (d, s(2),  sn(1), sn(0), y(4));
  a5: entity work.and4 port map (d, s(2),  sn(1), s(0),  y(5));
  a6: entity work.and4 port map (d, s(2),  s(1),  sn(0), y(6));
  a7: entity work.and4 port map (d, s(2),  s(1),  s(0),  y(7));
end architecture structural;
architecture dataflow of demux8 is
begin
  gen: for k in 0 to 7 generate           -- 8 concurrent assignments
    y(k) <= d when to_integer(unsigned(s)) = k else '0';
  end generate gen;
end architecture dataflow;
architecture behavioral of demux8 is
begin
  process (all)
  begin
    y <= (others => '0');                 -- all outputs 0
    y(to_integer(unsigned(s))) <= d;      -- then output s = d
  end process;
end architecture behavioral;
