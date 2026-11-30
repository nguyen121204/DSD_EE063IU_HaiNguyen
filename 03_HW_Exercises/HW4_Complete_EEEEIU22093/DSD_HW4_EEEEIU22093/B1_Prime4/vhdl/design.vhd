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

-- ================= Problem B1: 4-bit Prime-Number Detector =================
library ieee;
use ieee.std_logic_1164.all;

entity prime4 is
  port (n : in  std_logic_vector(3 downto 0);
        p : out std_logic);
end entity prime4;

architecture structural of prime4 is
  signal n3_n, n2_n, n1_n : std_logic;
  signal t0, t1, t2, t3   : std_logic;
begin
  g_inv3: entity work.inv  port map (n(3), n3_n);
  g_inv2: entity work.inv  port map (n(2), n2_n);
  g_inv1: entity work.inv  port map (n(1), n1_n);

  g_a0: entity work.and3 port map (n3_n, n2_n, n(1), t0);
  g_a1: entity work.and3 port map (n3_n, n(1), n(0), t1);
  g_a2: entity work.and3 port map (n(2), n1_n, n(0), t2);
  g_a3: entity work.and3 port map (n2_n, n(1), n(0), t3);

  g_or: entity work.or4  port map (t0, t1, t2, t3, p);
end architecture structural;

architecture dataflow of prime4 is
begin
  p <= ((not n(3)) and (not n(2)) and n(1))
    or ((not n(3)) and n(1) and n(0))
    or (n(2) and (not n(1)) and n(0))
    or ((not n(2)) and n(1) and n(0));
end architecture dataflow;

architecture behavioral of prime4 is
begin
  process (all)
  begin
    case n is
      when "0010" | "0011" | "0101" | "0111" | "1011" | "1101" => p <= '1';
      when others => p <= '0';
    end case;
  end process;
end architecture behavioral;
