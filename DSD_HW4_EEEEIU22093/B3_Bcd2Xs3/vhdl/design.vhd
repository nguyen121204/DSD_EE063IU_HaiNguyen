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

-- ================= Problem B3: BCD to Excess-3 Converter =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bcd2xs3 is
  port (b : in  std_logic_vector(3 downto 0);
        x : out std_logic_vector(3 downto 0));
end entity bcd2xs3;

architecture structural of bcd2xs3 is
  signal b2_n, b1_n, b0_n : std_logic;
  signal t3a, t3b, t2a, t2b, t2c, t1a, t1b : std_logic;
begin
  g_inv2: entity work.inv port map (b(2), b2_n);
  g_inv1: entity work.inv port map (b(1), b1_n);
  g_inv0: entity work.inv port map (b(0), b0_n);

  g_3a: entity work.and2 port map (b(2), b(1), t3a);
  g_3b: entity work.and2 port map (b(2), b(0), t3b);
  g_x3: entity work.or3  port map (b(3), t3a, t3b, x(3));

  g_2a: entity work.and2 port map (b2_n, b(1), t2a);
  g_2b: entity work.and2 port map (b2_n, b(0), t2b);
  g_2c: entity work.and3 port map (b(2), b1_n, b0_n, t2c);
  g_x2: entity work.or3  port map (t2a, t2b, t2c, x(2));

  g_1a: entity work.and2 port map (b(1), b(0), t1a);
  g_1b: entity work.and2 port map (b1_n, b0_n, t1b);
  g_x1: entity work.or2  port map (t1a, t1b, x(1));

  x(0) <= b0_n;
end architecture structural;

architecture dataflow of bcd2xs3 is
begin
  x(3) <= b(3) or (b(2) and b(1)) or (b(2) and b(0));
  x(2) <= ((not b(2)) and b(1)) or ((not b(2)) and b(0)) or (b(2) and (not b(1)) and (not b(0)));
  x(1) <= (b(1) and b(0)) or ((not b(1)) and (not b(0)));
  x(0) <= not b(0);
end architecture dataflow;

architecture behavioral of bcd2xs3 is
begin
  process (all)
  begin
    if is_x(b) then
      x <= (others => '-');
    elsif unsigned(b) <= 9 then
      x <= std_logic_vector(unsigned(b) + 3);
    else
      x <= (others => '-');
    end if;
  end process;
end architecture behavioral;
