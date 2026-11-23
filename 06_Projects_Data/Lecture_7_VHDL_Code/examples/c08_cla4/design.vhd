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

library ieee; use ieee.std_logic_1164.all;
entity and5 is port (a, b, c, d, e : in std_logic; y : out std_logic); end entity;
architecture rtl of and5 is begin y <= a and b and c and d and e; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity or5 is port (a, b, c, d, e : in std_logic; y : out std_logic); end entity;
architecture rtl of or5 is begin y <= a or b or c or d or e; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity orn is                                -- N-input OR (generic width)
  generic (N : positive := 2);
  port (a : in std_logic_vector(N-1 downto 0); y : out std_logic); end entity;
architecture rtl of orn is begin y <= or a; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity mux21 is port (a, b, s : in std_logic; y : out std_logic); end entity;  -- s=0 -> a
architecture rtl of mux21 is begin y <= b when s = '1' else a; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity tbuf is port (a, en : in std_logic; y : out std_logic); end entity;      -- tri-state
architecture rtl of tbuf is begin y <= a when en = '1' else 'Z'; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity dffr is                               -- D flip-flop, async reset to 0
  port (d, clk, rst : in std_logic; q : out std_logic); end entity;
architecture rtl of dffr is
begin
  process (clk, rst) begin
    if rst = '1' then q <= '0'; elsif rising_edge(clk) then q <= d; end if;
  end process;
end architecture;

library ieee; use ieee.std_logic_1164.all;
entity dffs is                               -- D flip-flop, async set to 1
  port (d, clk, rst : in std_logic; q : out std_logic); end entity;
architecture rtl of dffs is
begin
  process (clk, rst) begin
    if rst = '1' then q <= '1'; elsif rising_edge(clk) then q <= d; end if;
  end process;
end architecture;

-- ================= design: c08_cla4 =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity cla4 is  -- 4-bit carry-lookahead adder
  port (a, b : in  std_logic_vector(3 downto 0);
        cin  : in  std_logic;
        s    : out std_logic_vector(3 downto 0);
        cout : out std_logic);
end entity cla4;
architecture structural of cla4 is
  -- generate, propagate
  signal g, p : std_logic_vector(3 downto 0);
  signal c    : std_logic_vector(4 downto 1);
  signal t    : std_logic_vector(9 downto 0);   -- product terms
begin
  gp: for i in 0 to 3 generate
    ga: entity work.and2 port map (a(i), b(i), g(i));
    xa: entity work.xor2 port map (a(i), b(i), p(i));
  end generate;
  -- c1 = g0 + p0 cin
  a0: entity work.and2 port map (p(0), cin, t(0));
  o1: entity work.or2  port map (g(0), t(0), c(1));
  -- c2 = g1 + p1 g0 + p1 p0 cin
  a1: entity work.and2 port map (p(1), g(0), t(1));
  a2: entity work.and3 port map (p(1), p(0), cin, t(2));
  o2: entity work.or3  port map (g(1), t(1), t(2), c(2));
  -- c3 = g2 + p2 g1 + p2 p1 g0 + p2 p1 p0 cin
  a3: entity work.and2 port map (p(2), g(1), t(3));
  a4: entity work.and3 port map (p(2), p(1), g(0), t(4));
  a5: entity work.and4 port map (p(2), p(1), p(0), cin, t(5));
  o3: entity work.or4  port map (g(2), t(3), t(4), t(5), c(3));
  -- c4 = g3 + p3 g2 + p3 p2 g1 + p3 p2 p1 g0 + p3 p2 p1 p0 cin
  a6: entity work.and2 port map (p(3), g(2), t(6));
  a7: entity work.and3 port map (p(3), p(2), g(1), t(7));
  a8: entity work.and4 port map (p(3), p(2), p(1), g(0), t(8));
  a9: entity work.and5 port map (p(3), p(2), p(1), p(0), cin, t(9));
  o4: entity work.or5  port map (g(3), t(6), t(7), t(8), t(9), c(4));
  -- sums
  s0: entity work.xor2 port map (p(0), cin,  s(0));
  sx: for i in 1 to 3 generate
    xs: entity work.xor2 port map (p(i), c(i), s(i));
  end generate;
  cout <= c(4);
end architecture structural;
architecture dataflow of cla4 is
  signal g, p : std_logic_vector(3 downto 0);
  signal c    : std_logic_vector(4 downto 0);
begin
  g <= a and b;                         -- vector operators
  p <= a xor b;
  c(0) <= cin;
  c(1) <= g(0) or (p(0) and c(0));
  c(2) <= g(1) or (p(1) and g(0)) or (p(1) and p(0) and c(0));
  c(3) <= g(2) or (p(2) and g(1)) or (p(2) and p(1) and g(0))
               or (p(2) and p(1) and p(0) and c(0));
  c(4) <= g(3) or (p(3) and g(2)) or (p(3) and p(2) and g(1))
               or (p(3) and p(2) and p(1) and g(0))
               or (p(3) and p(2) and p(1) and p(0) and c(0));
  s    <= p xor c(3 downto 0);
  cout <= c(4);
end architecture dataflow;
architecture behavioral of cla4 is
begin
  process (all)
    variable g, p : std_logic_vector(3 downto 0);
    variable c    : std_logic_vector(4 downto 0);
  begin
    g := a and b;
    p := a xor b;
    c(0) := cin;
    for i in 0 to 3 loop  -- c(i+1) = g(i) + p(i) c(i)
      c(i+1) := g(i) or (p(i) and c(i));
    end loop;  -- (tool flattens the recursion)
    s    <= p xor c(3 downto 0);
    cout <= c(4);
  end process;
end architecture behavioral;
