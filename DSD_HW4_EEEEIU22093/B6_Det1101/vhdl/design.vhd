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

-- ================= Problem B6: Moore "1101" Sequence Detector =================
library ieee;
use ieee.std_logic_1164.all;

entity det1101 is
  port (clk, rst, x : in  std_logic;
        z           : out std_logic);
end entity det1101;

architecture structural of det1101 is
  signal x_n : std_logic;
  signal s0, s1, s2, s3, s4 : std_logic;
  signal any0, any2 : std_logic;
  signal n0, n1, n2, n3, n4 : std_logic;
begin
  g_inv: entity work.inv  port map (x, x_n);

  g_or0: entity work.or4  port map (s0, s1, s3, s4, any0);
  g_n0:  entity work.and2 port map (x_n, any0, n0);
  g_n1:  entity work.and2 port map (x, s0, n1);
  g_or2: entity work.or3  port map (s1, s2, s4, any2);
  g_n2:  entity work.and2 port map (x, any2, n2);
  g_n3:  entity work.and2 port map (x_n, s2, n3);
  g_n4:  entity work.and2 port map (x, s3, n4);

  ff0: entity work.dffs port map (n0, clk, rst, s0);
  ff1: entity work.dffr port map (n1, clk, rst, s1);
  ff2: entity work.dffr port map (n2, clk, rst, s2);
  ff3: entity work.dffr port map (n3, clk, rst, s3);
  ff4: entity work.dffr port map (n4, clk, rst, s4);

  z <= s4;
end architecture structural;

architecture dataflow of det1101 is
  signal st, st_next : std_logic_vector(2 downto 0);
begin
  st_next <= "001" when (st = "000" and x = '1') else
             "000" when (st = "000" and x = '0') else
             "010" when (st = "001" and x = '1') else
             "000" when (st = "001" and x = '0') else
             "010" when (st = "010" and x = '1') else
             "011" when (st = "010" and x = '0') else
             "100" when (st = "011" and x = '1') else
             "000" when (st = "011" and x = '0') else
             "010" when (st = "100" and x = '1') else
             "000";

  process (clk, rst)
  begin
    if rst = '1' then
      st <= "000";
    elsif rising_edge(clk) then
      st <= st_next;
    end if;
  end process;

  z <= '1' when st = "100" else '0';
end architecture dataflow;

architecture behavioral of det1101 is
  type state_t is (S0, S1, S2, S3, S4);
  signal st, st_next : state_t;
begin
  process (clk, rst)
  begin
    if rst = '1' then
      st <= S0;
    elsif rising_edge(clk) then
      st <= st_next;
    end if;
  end process;

  process (all)
  begin
    case st is
      when S0 => if x = '1' then st_next <= S1; else st_next <= S0; end if;
      when S1 => if x = '1' then st_next <= S2; else st_next <= S0; end if;
      when S2 => if x = '1' then st_next <= S2; else st_next <= S3; end if;
      when S3 => if x = '1' then st_next <= S4; else st_next <= S0; end if;
      when S4 => if x = '1' then st_next <= S2; else st_next <= S0; end if;
    end case;
    if st = S4 then z <= '1'; else z <= '0'; end if;
  end process;
end architecture behavioral;
