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

-- ================= design: 05_full_sub =================
library ieee;
use ieee.std_logic_1164.all;
entity full_sub is
  port (a, b, bin  : in  std_logic;
        diff, bout : out std_logic);
end entity full_sub;
architecture structural of full_sub is
  signal x1, a_n, x1_n, w1, w2 : std_logic;
begin
  g1: entity work.xor2 port map (a, b, x1);       -- 1st half sub
  g2: entity work.inv  port map (a, a_n);
  g3: entity work.and2 port map (a_n, b, w1);
  g4: entity work.xor2 port map (x1, bin, diff);  -- 2nd half sub
  g5: entity work.inv  port map (x1, x1_n);
  g6: entity work.and2 port map (x1_n, bin, w2);
  g7: entity work.or2  port map (w1, w2, bout);
end architecture structural;
architecture dataflow of full_sub is
begin
  diff <= a xor b xor bin;
  bout <= ((not a) and b) or ((not (a xor b)) and bin);
end architecture dataflow;
architecture behavioral of full_sub is
begin
  process (all)
    variable abc : std_logic_vector(2 downto 0);
    variable bd  : std_logic_vector(1 downto 0);  -- bout & diff
  begin
    abc := a & b & bin;
    case abc is
      when "000"  => bd := "00";   when "001"  => bd := "11";
      when "010"  => bd := "11";   when "011"  => bd := "10";
      when "100"  => bd := "01";   when "101"  => bd := "00";
      when "110"  => bd := "00";   when "111"  => bd := "11";
      when others => bd := "XX";
    end case;
    bout <= bd(1);
    diff <= bd(0);
  end process;
end architecture behavioral;
