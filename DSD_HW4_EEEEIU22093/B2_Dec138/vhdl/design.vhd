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

-- ================= Problem B2: 74HC138 3-to-8 Decoder =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dec138 is
  port (a            : in  std_logic_vector(2 downto 0);
        g1, g2a_n, g2b_n : in  std_logic;
        y_n          : out std_logic_vector(7 downto 0));
end entity dec138;

architecture structural of dec138 is
  signal g2a, g2b, en      : std_logic;
  signal a2_n, a1_n, a0_n  : std_logic;
begin
  g_inv_2a: entity work.inv   port map (g2a_n, g2a);
  g_inv_2b: entity work.inv   port map (g2b_n, g2b);
  g_en:     entity work.and3  port map (g1, g2a, g2b, en);

  g_inv_a2: entity work.inv   port map (a(2), a2_n);
  g_inv_a1: entity work.inv   port map (a(1), a1_n);
  g_inv_a0: entity work.inv   port map (a(0), a0_n);

  g_y0: entity work.nand4 port map (en, a2_n, a1_n, a0_n, y_n(0));
  g_y1: entity work.nand4 port map (en, a2_n, a1_n, a(0), y_n(1));
  g_y2: entity work.nand4 port map (en, a2_n, a(1), a0_n, y_n(2));
  g_y3: entity work.nand4 port map (en, a2_n, a(1), a(0), y_n(3));
  g_y4: entity work.nand4 port map (en, a(2), a1_n, a0_n, y_n(4));
  g_y5: entity work.nand4 port map (en, a(2), a1_n, a(0), y_n(5));
  g_y6: entity work.nand4 port map (en, a(2), a(1), a0_n, y_n(6));
  g_y7: entity work.nand4 port map (en, a(2), a(1), a(0), y_n(7));
end architecture structural;

architecture dataflow of dec138 is
  signal en : std_logic;
begin
  en  <= g1 and (not g2a_n) and (not g2b_n);
  y_n <= not std_logic_vector(shift_left(to_unsigned(1, 8), to_integer(unsigned(a))))
         when en = '1' else (others => '1');
end architecture dataflow;

architecture behavioral of dec138 is
begin
  process (all)
  begin
    y_n <= (others => '1');
    if g1 = '1' and g2a_n = '0' and g2b_n = '0' then
      y_n(to_integer(unsigned(a))) <= '0';
    end if;
  end process;
end architecture behavioral;
