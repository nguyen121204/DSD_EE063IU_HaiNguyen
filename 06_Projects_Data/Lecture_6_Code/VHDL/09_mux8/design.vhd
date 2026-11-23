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

-- ================= design: 09_mux8 =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mux8 is
  port (i : in  std_logic_vector(7 downto 0);
        s : in  std_logic_vector(2 downto 0);
        y : out std_logic);
end entity mux8;
architecture structural of mux8 is
  signal sn : std_logic_vector(2 downto 0);
  signal w  : std_logic_vector(7 downto 0);
begin
  n0: entity work.inv  port map (s(0), sn(0));
  n1: entity work.inv  port map (s(1), sn(1));
  n2: entity work.inv  port map (s(2), sn(2));
  a0: entity work.and4 port map (i(0), sn(2), sn(1), sn(0), w(0));
  a1: entity work.and4 port map (i(1), sn(2), sn(1), s(0),  w(1));
  a2: entity work.and4 port map (i(2), sn(2), s(1),  sn(0), w(2));
  a3: entity work.and4 port map (i(3), sn(2), s(1),  s(0),  w(3));
  a4: entity work.and4 port map (i(4), s(2),  sn(1), sn(0), w(4));
  a5: entity work.and4 port map (i(5), s(2),  sn(1), s(0),  w(5));
  a6: entity work.and4 port map (i(6), s(2),  s(1),  sn(0), w(6));
  a7: entity work.and4 port map (i(7), s(2),  s(1),  s(0),  w(7));
  o1: entity work.or8  port map (w, y);
end architecture structural;
architecture dataflow of mux8 is
begin
  y <= i(to_integer(unsigned(s)));      -- vector indexing
end architecture dataflow;
architecture behavioral of mux8 is
begin
  process (all)
  begin
    case s is
      when "000" => y <= i(0);   when "001" => y <= i(1);
      when "010" => y <= i(2);   when "011" => y <= i(3);
      when "100" => y <= i(4);   when "101" => y <= i(5);
      when "110" => y <= i(6);   when others => y <= i(7);
    end case;
  end process;
end architecture behavioral;
