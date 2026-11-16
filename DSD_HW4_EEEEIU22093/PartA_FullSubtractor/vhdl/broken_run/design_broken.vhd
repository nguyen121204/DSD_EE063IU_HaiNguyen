-- Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
-- gates_hw4.vhd : gate and flip-flop library for structural architectures
library ieee; use ieee.std_logic_1164.all;
entity inv is port (a : in std_logic; y : out std_logic); end entity;
architecture rtl of inv is begin y <= not a; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity and2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of and2 is begin y <= a and b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity and3 is port (a, b, c : in std_logic; y : out std_logic); end entity;
architecture rtl of and3 is begin y <= a and b and c; end architecture;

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
entity nand4 is port (a, b, c, d : in std_logic; y : out std_logic); end entity;
architecture rtl of nand4 is begin y <= not (a and b and c and d); end architecture;

library ieee; use ieee.std_logic_1164.all;
entity xor2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of xor2 is begin y <= a xor b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity xnor2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of xnor2 is begin y <= a xnor b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity mux21 is port (a, b, s : in std_logic; y : out std_logic); end entity;
architecture rtl of mux21 is begin y <= b when s = '1' else a; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity dffr is
  port (d, clk, rst : in std_logic; q : out std_logic);
end entity;
architecture rtl of dffr is
begin
  process (clk, rst) begin
    if rst = '1' then q <= '0'; elsif rising_edge(clk) then q <= d; end if;
  end process;
end architecture;

library ieee; use ieee.std_logic_1164.all;
entity dffs is
  port (d, clk, rst : in std_logic; q : out std_logic);
end entity;
architecture rtl of dffs is
begin
  process (clk, rst) begin
    if rst = '1' then q <= '1'; elsif rising_edge(clk) then q <= d; end if;
  end process;
end architecture;

-- ================= W0: 1-bit full subtractor (BROKEN: or2 -> and2) =================
library ieee;
use ieee.std_logic_1164.all;

entity full_sub is
  port (a, b, bin  : in  std_logic;
        diff, bout : out std_logic);
end entity full_sub;

architecture structural of full_sub is
  signal d1, na, nd1, b1, b2 : std_logic;
begin
  g1: entity work.xor2 port map (a, b, d1);
  g2: entity work.inv  port map (a, na);
  g3: entity work.and2 port map (na, b, b1);
  g4: entity work.xor2 port map (d1, bin, diff);
  g5: entity work.inv  port map (d1, nd1);
  g6: entity work.and2 port map (nd1, bin, b2);
  g7: entity work.and2 port map (b1, b2, bout); -- INTENTIONAL BUG: or2 -> and2
end architecture structural;

architecture dataflow of full_sub is
begin
  diff <= a xor b xor bin;
  bout <= ((not a) and b) or ((not (a xor b)) and bin);
end architecture dataflow;

architecture behavioral of full_sub is
begin
  process (all)
    variable v : std_logic_vector(2 downto 0);
  begin
    v := a & b & bin;
    case v is
      when "000"  => bout <= '0'; diff <= '0';
      when "001"  => bout <= '1'; diff <= '1';
      when "010"  => bout <= '1'; diff <= '1';
      when "011"  => bout <= '1'; diff <= '0';
      when "100"  => bout <= '0'; diff <= '1';
      when "101"  => bout <= '0'; diff <= '0';
      when "110"  => bout <= '0'; diff <= '0';
      when others => bout <= '1'; diff <= '1';
    end case;
  end process;
end architecture behavioral;
